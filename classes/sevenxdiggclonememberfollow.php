<?php
/**
 * File containing the sevenxDiggCloneMemberFollow class.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * A member follows another member (owner request 2026-12-10): one row of sevenx_digg_member_follow per follower and
 * followed member (schema: sql/mysql/member_follow.sql). Written by diggcat/followmember (the form without
 * JavaScript) and the ezjscore function diggcat::memberfollow (the same with JavaScript); read by /users/members
 * (follower counts, through sevenxDiggCloneStats), the profiles and diggcat/people ("People I follow").
 *
 * Only signed-in members follow; only members of the member directory can be followed (enabled users below
 * diggstats.ini [Members] RootNodeID), never oneself. A change raises the expiry timestamp 'digg-follow-version', so
 * the figures with the follower counts are rebuilt.
 */
class sevenxDiggCloneMemberFollow extends eZPersistentObject
{
    public static function definition()
    {
        return array( 'fields' => array( 'id' => array( 'name' => 'ID', 'datatype' => 'integer', 'default' => 0, 'required' => true ),
                                         'follower_id' => array( 'name' => 'FollowerID', 'datatype' => 'integer', 'default' => 0, 'required' => true,
                                                                 'foreign_class' => 'eZUser', 'foreign_attribute' => 'contentobject_id', 'multiplicity' => '1..*' ),
                                         'member_id' => array( 'name' => 'MemberID', 'datatype' => 'integer', 'default' => 0, 'required' => true,
                                                               'foreign_class' => 'eZUser', 'foreign_attribute' => 'contentobject_id', 'multiplicity' => '1..*' ),
                                         'created' => array( 'name' => 'Created', 'datatype' => 'integer', 'default' => 0, 'required' => true ) ),
                      'keys' => array( 'id' ),
                      'increment_key' => 'id',
                      'class_name' => 'sevenxDiggCloneMemberFollow',
                      'sort' => array( 'created' => 'desc' ),
                      'name' => 'sevenx_digg_member_follow' );
    }

    /** @return int[] the members the follower follows, newest first */
    public static function memberIDs( $followerID )
    {
        $ids = array();
        $rows = eZPersistentObject::fetchObjectList( self::definition(), array( 'member_id' ), array( 'follower_id' => (int)$followerID ),
                                                     array( 'created' => 'desc' ), null, false );
        foreach ( (array)$rows as $row )
            $ids[] = (int)$row['member_id'];
        return $ids;
    }

    /** @return array member id => number of followers (one grouped query) */
    public static function countsByMember()
    {
        $counts = array();
        $rows = eZPersistentObject::fetchObjectList( self::definition(), array( 'member_id' ), null, array( 'member_id' => 'asc' ), null, false, array( 'member_id' ),
                                                     array( array( 'operation' => 'COUNT( * )', 'name' => 'n' ) ) );
        foreach ( (array)$rows as $row )
            $counts[(int)$row['member_id']] = (int)$row['n'];
        return $counts;
    }

    /** @return bool whether the member is in the member directory */
    public static function isFollowable( $memberID )
    {
        $data = sevenxDiggCloneStats::data();
        return isset( $data['directory'][(int)$memberID] );
    }

    /**
     * The follow state of some members for the current user (one query), for the buttons of a cached page.
     *
     * @return array( signed_in => bool, following => int[], followers => member id => count )
     */
    public static function state( array $memberIDs )
    {
        $memberIDs = array_slice( array_values( array_unique( array_filter( array_map( 'intval', $memberIDs ) ) ) ), 0, 60 );
        $user = eZUser::currentUser();
        $result = array( 'signed_in' => $user->isRegistered(), 'self' => 0, 'following' => array(), 'followers' => array() );
        if ( !$memberIDs )
            return $result;
        $counts = self::countsByMember();
        foreach ( $memberIDs as $id )
            $result['followers'][$id] = isset( $counts[$id] ) ? $counts[$id] : 0;
        if ( $result['signed_in'] )
        {
            $result['self'] = (int)$user->attribute( 'contentobject_id' );
            $rows = eZPersistentObject::fetchObjectList( self::definition(), array( 'member_id' ),
                                                         array( 'follower_id' => $result['self'], 'member_id' => array( $memberIDs ) ),
                                                         null, null, false );
            foreach ( (array)$rows as $row )
                $result['following'][] = (int)$row['member_id'];
        }
        return $result;
    }

    /**
     * Follow or unfollow a member for the current user.
     *
     * @param string $action follow | unfollow
     * @return array( ok => bool, status => followed|unfollowed|unchanged|login|invalid, following => bool,
     *                member_id => int, followers => int, message => string, name => string )
     */
    public static function change( $memberID, $action )
    {
        $memberID = (int)$memberID;
        $user = eZUser::currentUser();
        $result = array( 'ok' => false, 'status' => 'invalid', 'following' => false, 'member_id' => $memberID, 'followers' => 0,
                         'message' => '', 'name' => '' );
        if ( !$user->isRegistered() )
        {
            $result['status'] = 'login';
            $result['message'] = 'Sign in to follow members.';
            return $result;
        }
        $userID = (int)$user->attribute( 'contentobject_id' );
        if ( !in_array( $action, array( 'follow', 'unfollow' ), true ) || $memberID === $userID || !self::isFollowable( $memberID ) )
        {
            $result['message'] = 'This is not a member you can follow.';
            return $result;
        }
        $data = sevenxDiggCloneStats::data();
        $result['name'] = (string)$data['directory'][$memberID]['name'];
        $existing = eZPersistentObject::fetchObject( self::definition(), null, array( 'follower_id' => $userID, 'member_id' => $memberID ) );
        $db = eZDB::instance();
        $changed = false;
        if ( $action === 'follow' && !$existing )
        {
            $row = new self( array( 'follower_id' => $userID, 'member_id' => $memberID, 'created' => time() ) );
            $db->begin();
            $row->store();
            $db->commit();
            $changed = true;
        }
        elseif ( $action === 'unfollow' && $existing )
        {
            $db->begin();
            $existing->remove();
            $db->commit();
            $changed = true;
        }
        if ( $changed )
        {
            $expiry = eZExpiryHandler::instance();
            $expiry->setTimestamp( 'digg-follow-version', max( time(), (int)$expiry->getTimestamp( 'digg-follow-version', 0 ) + 1 ) );
            $expiry->store();
            if ( function_exists( 'opcache_invalidate' ) )
                opcache_invalidate( eZExpiryHandler::filePath(), true );
            sevenxDiggCloneStats::expire();
        }
        $following = $action === 'follow';
        $counts = self::countsByMember();
        $result['ok'] = true;
        $result['status'] = $changed ? ( $following ? 'followed' : 'unfollowed' ) : 'unchanged';
        $result['following'] = $following;
        $result['followers'] = isset( $counts[$memberID] ) ? $counts[$memberID] : 0;
        $result['message'] = $following ? 'You follow ' . $result['name'] . '.' : 'You no longer follow ' . $result['name'] . '.';
        return $result;
    }
}

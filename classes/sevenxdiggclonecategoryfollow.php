<?php
/**
 * File containing the sevenxDiggCloneCategoryFollow class.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * A member follows a category of /c (owner request 2026-12-09): one row of sevenx_digg_category_follow per member
 * and category node (schema: sql/mysql/category_follow.sql). Written by the module diggcat (diggcat/follow, the form
 * without JavaScript) and the ezjscore function diggcat::follow (the same with JavaScript); read by /c, the category
 * cards (followers) and diggcat/my.
 *
 * Only signed-in members follow; only category children of the cards' root node (diggstats.ini [CategoryCards]
 * RootNodeID) can be followed. A change raises the expiry timestamp 'digg-follow-version', so the figures with the
 * followers are rebuilt (sevenxDiggCloneStats).
 */
class sevenxDiggCloneCategoryFollow extends eZPersistentObject
{
    public static function definition()
    {
        return array( 'fields' => array( 'id' => array( 'name' => 'ID', 'datatype' => 'integer', 'default' => 0, 'required' => true ),
                                         'user_id' => array( 'name' => 'UserID', 'datatype' => 'integer', 'default' => 0, 'required' => true,
                                                             'foreign_class' => 'eZUser', 'foreign_attribute' => 'contentobject_id', 'multiplicity' => '1..*' ),
                                         'node_id' => array( 'name' => 'NodeID', 'datatype' => 'integer', 'default' => 0, 'required' => true,
                                                             'foreign_class' => 'eZContentObjectTreeNode', 'foreign_attribute' => 'node_id', 'multiplicity' => '1..*' ),
                                         'created' => array( 'name' => 'Created', 'datatype' => 'integer', 'default' => 0, 'required' => true ) ),
                      'keys' => array( 'id' ),
                      'increment_key' => 'id',
                      'class_name' => 'sevenxDiggCloneCategoryFollow',
                      'sort' => array( 'created' => 'desc' ),
                      'name' => 'sevenx_digg_category_follow' );
    }

    /** @return int[] the category node ids the member follows, newest first */
    public static function nodeIDs( $userID )
    {
        $ids = array();
        $rows = eZPersistentObject::fetchObjectList( self::definition(), array( 'node_id' ), array( 'user_id' => (int)$userID ),
                                                     array( 'created' => 'desc' ), null, false );
        foreach ( (array)$rows as $row )
            $ids[] = (int)$row['node_id'];
        return $ids;
    }

    /** @return array node id => number of followers (one grouped query) */
    public static function countsByNode()
    {
        $counts = array();
        $rows = eZPersistentObject::fetchObjectList( self::definition(), array( 'node_id' ), null, array( 'node_id' => 'asc' ), null, false, array( 'node_id' ),
                                                     array( array( 'operation' => 'COUNT( * )', 'name' => 'n' ) ) );
        foreach ( (array)$rows as $row )
            $counts[(int)$row['node_id']] = (int)$row['n'];
        return $counts;
    }

    /** @return bool whether the node is a category the cards list (a category child of the root node) */
    public static function isFollowable( $nodeID )
    {
        $node = eZContentObjectTreeNode::fetch( (int)$nodeID );
        if ( !$node instanceof eZContentObjectTreeNode || $node->attribute( 'class_identifier' ) !== 'category' )
            return false;
        $ini = eZINI::instance( 'diggstats.ini' );
        $rootID = $ini->hasVariable( 'CategoryCards', 'RootNodeID' ) ? (int)$ini->variable( 'CategoryCards', 'RootNodeID' ) : 687;
        return (int)$node->attribute( 'parent_node_id' ) === $rootID && $node->canRead();
    }

    /**
     * Follow or unfollow for the current user.
     *
     * @param string $action follow | unfollow
     * @return array( ok => bool, status => followed|unfollowed|unchanged|login|invalid, following => bool,
     *                node_id => int, followers => int, message => string, name => string )
     */
    public static function change( $nodeID, $action )
    {
        $nodeID = (int)$nodeID;
        $user = eZUser::currentUser();
        $result = array( 'ok' => false, 'status' => 'invalid', 'following' => false, 'node_id' => $nodeID, 'followers' => 0,
                         'message' => '', 'name' => '' );
        if ( !$user->isRegistered() )
        {
            $result['status'] = 'login';
            $result['message'] = 'Sign in to follow categories.';
            return $result;
        }
        if ( !in_array( $action, array( 'follow', 'unfollow' ), true ) || !self::isFollowable( $nodeID ) )
        {
            $result['message'] = 'This is not a category you can follow.';
            return $result;
        }
        $node = eZContentObjectTreeNode::fetch( $nodeID );
        $result['name'] = (string)$node->attribute( 'name' );
        $userID = (int)$user->attribute( 'contentobject_id' );
        $existing = eZPersistentObject::fetchObject( self::definition(), null, array( 'user_id' => $userID, 'node_id' => $nodeID ) );
        $db = eZDB::instance();
        $changed = false;
        if ( $action === 'follow' && !$existing )
        {
            $row = new self( array( 'user_id' => $userID, 'node_id' => $nodeID, 'created' => time() ) );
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
        $counts = self::countsByNode();
        $result['ok'] = true;
        $result['status'] = $changed ? ( $following ? 'followed' : 'unfollowed' ) : 'unchanged';
        $result['following'] = $following;
        $result['followers'] = isset( $counts[$nodeID] ) ? $counts[$nodeID] : 0;
        $result['message'] = $following ? 'You follow ' . $result['name'] . '.' : 'You no longer follow ' . $result['name'] . '.';
        return $result;
    }
}

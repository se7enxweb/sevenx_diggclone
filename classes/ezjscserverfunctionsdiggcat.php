<?php
/**
 * File containing the ezjscServerFunctionsDiggCat class.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * ezjscore functions of /c (owner request 2026-12-09), settings/ezjscore.ini.append.php [ezjscServer_diggcat]:
 *   POST ezjscore/call with ezjscServer_function_arguments=diggcat::follow, NodeID, FollowAction (follow|unfollow)
 *   POST ezjscore/call with ezjscServer_function_arguments=diggcat::memberfollow, MemberID, FollowAction (follow|unfollow)
 *   POST ezjscore/call with ezjscServer_function_arguments=diggcat::memberstate, MemberIDs (comma list, at most 60)
 * Answers sevenxDiggCloneCategoryFollow::change() (following, followers, message); the member functions answer
 * sevenxDiggCloneMemberFollow::change() and ::state() (2026-12-10, the Follow buttons of members). javascript/digg_category_cards.js
 * sends it from the follow forms; without JavaScript the same forms post to diggcat/follow.
 */
class ezjscServerFunctionsDiggCat extends ezjscServerFunctions
{
    public static function follow( $args )
    {
        if ( !isset( $_SERVER['REQUEST_METHOD'] ) || strtoupper( $_SERVER['REQUEST_METHOD'] ) !== 'POST' )
            return array( 'ok' => false, 'status' => 'invalid', 'following' => false, 'message' => '' );
        $nodeID = isset( $_POST['NodeID'] ) && is_scalar( $_POST['NodeID'] ) ? (string)$_POST['NodeID'] : '';
        $action = isset( $_POST['FollowAction'] ) && is_scalar( $_POST['FollowAction'] ) ? (string)$_POST['FollowAction'] : '';
        if ( !ctype_digit( $nodeID ) )
            return array( 'ok' => false, 'status' => 'invalid', 'following' => false, 'message' => '' );
        return sevenxDiggCloneCategoryFollow::change( (int)$nodeID, $action );
    }

    public static function memberfollow( $args )
    {
        if ( !isset( $_SERVER['REQUEST_METHOD'] ) || strtoupper( $_SERVER['REQUEST_METHOD'] ) !== 'POST' )
            return array( 'ok' => false, 'status' => 'invalid', 'following' => false, 'message' => '' );
        $memberID = isset( $_POST['MemberID'] ) && is_scalar( $_POST['MemberID'] ) ? (string)$_POST['MemberID'] : '';
        $action = isset( $_POST['FollowAction'] ) && is_scalar( $_POST['FollowAction'] ) ? (string)$_POST['FollowAction'] : '';
        if ( !ctype_digit( $memberID ) )
            return array( 'ok' => false, 'status' => 'invalid', 'following' => false, 'message' => '' );
        return sevenxDiggCloneMemberFollow::change( (int)$memberID, $action );
    }

    public static function memberstate( $args )
    {
        if ( !isset( $_SERVER['REQUEST_METHOD'] ) || strtoupper( $_SERVER['REQUEST_METHOD'] ) !== 'POST' )
            return array( 'signed_in' => false, 'following' => array(), 'followers' => array() );
        $list = isset( $_POST['MemberIDs'] ) && is_scalar( $_POST['MemberIDs'] ) ? (string)$_POST['MemberIDs'] : '';
        $ids = preg_match( '/^[0-9]+(,[0-9]+){0,59}$/', $list ) ? explode( ',', $list ) : array();
        return sevenxDiggCloneMemberFollow::state( $ids );
    }

    public static function getCacheTime( $functionName )
    {
        return -1;
    }
}

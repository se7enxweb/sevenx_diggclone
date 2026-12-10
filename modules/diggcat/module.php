<?php
/**
 * Module diggcat (sevenx_diggclone; owner request 2026-12-09): members follow categories of /c.
 *   diggcat/follow   POST NodeID, FollowAction (follow|unfollow), RedirectURI: the form without JavaScript
 *                    (with JavaScript the same goes through ezjscore, diggcat::follow)
 *   diggcat/my       the categories the member follows with their newest stories
 *   diggcat/opml     an OPML list of the Atom feeds of all categories
 *   diggcat/followmember  POST MemberID, FollowAction (follow|unfollow), RedirectURI: follow a member without
 *                    JavaScript (with JavaScript: ezjscore diggcat::memberfollow)
 *   diggcat/people   the members the signed-in member follows ("People I follow")
 *   diggcat/members  POST MemberFilter, MemberSort: the filter form of /users/members without JavaScript; answers with
 *                    a redirect to the page's view parameters (/(sort)/<sort>/(filter)/<words>), never a query string
 * Access: function read (policy diggcat/read of the Anonymous role); following needs a signed-in member.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$Module = array( 'name' => 'Digg categories' );

$ViewList = array();
$ViewList['follow'] = array( 'script' => 'follow.php',
                             'functions' => array( 'read' ),
                             'ui_context' => 'edit',
                             'params' => array() );
$ViewList['my'] = array( 'script' => 'my.php',
                         'functions' => array( 'read' ),
                         'ui_context' => 'view',
                         'params' => array() );
$ViewList['opml'] = array( 'script' => 'opml.php',
                           'functions' => array( 'read' ),
                           'ui_context' => 'view',
                           'params' => array() );
$ViewList['followmember'] = array( 'script' => 'followmember.php',
                                   'functions' => array( 'read' ),
                                   'ui_context' => 'edit',
                                   'params' => array() );
$ViewList['people'] = array( 'script' => 'people.php',
                             'functions' => array( 'read' ),
                             'ui_context' => 'view',
                             'params' => array() );
$ViewList['members'] = array( 'script' => 'members.php',
                              'functions' => array( 'read' ),
                              'ui_context' => 'view',
                              'params' => array() );

$FunctionList = array();
$FunctionList['read'] = array();

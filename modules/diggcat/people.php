<?php
/**
 * diggcat/people (owner request 2026-12-10): "People I follow", the members the signed-in member follows as the
 * member cards of /users/members (template diggcat/people.tpl). Visitors go to the sign-in page. Not view-cached: it
 * belongs to the member.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$Module = $Params['Module'];
$user = eZUser::currentUser();
if ( !$user->isRegistered() )
    return $Module->redirectTo( '/user/login' );
$result = sevenxDiggCloneStatsFunctionCollection::fetchFollowedMembers( (int)$user->attribute( 'contentobject_id' ) );
$tpl = eZTemplate::factory();
$tpl->setVariable( 'members', $result['result'] );
$Result = array();
$Result['content'] = $tpl->fetch( 'design:diggcat/people.tpl' );
$Result['path'] = array( array( 'url' => '/users/members', 'text' => 'Members' ), array( 'url' => false, 'text' => 'People I follow' ) );
$Result['title'] = 'People I follow';

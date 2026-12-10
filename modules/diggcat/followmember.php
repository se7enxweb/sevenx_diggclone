<?php
/**
 * diggcat/followmember (owner request 2026-12-10): follow or unfollow a member without JavaScript, then back to the
 * page the form was on (a local address only), at the member's card. Signed-out visitors go to the sign-in page.
 * The form token (ezformtoken) is checked for every POST before this view runs.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$Module = $Params['Module'];
$http = eZHTTPTool::instance();
$back = $http->hasPostVariable( 'RedirectURI' ) ? (string)$http->postVariable( 'RedirectURI' ) : '/users/members';
if ( $back === '' || $back[0] !== '/' || strpos( $back, '//' ) === 0 || preg_match( '/[\r\n\\\\]/', $back ) )
    $back = '/users/members';
if ( !eZUser::currentUser()->isRegistered() )
    return $Module->redirectTo( '/user/login' );
if ( $_SERVER['REQUEST_METHOD'] !== 'POST' || !$http->hasPostVariable( 'MemberID' ) )
    return $Module->redirectTo( $back );
$memberID = (int)$http->postVariable( 'MemberID' );
$result = sevenxDiggCloneMemberFollow::change( $memberID, (string)$http->postVariable( 'FollowAction' ) );
return $Module->redirectTo( preg_replace( '/#.*$/', '', $back ) . ( $result['ok'] ? '#member-' . $memberID : '' ) );

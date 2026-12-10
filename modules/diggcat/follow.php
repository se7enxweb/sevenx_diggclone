<?php
/**
 * diggcat/follow (owner request 2026-12-09): follow or unfollow a category without JavaScript, then back to the page
 * the form was on (a local address only), at the category's card. Signed-out visitors go to the sign-in page.
 * The form token (ezformtoken) is checked for every POST before this view runs.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$Module = $Params['Module'];
$http = eZHTTPTool::instance();
$back = $http->hasPostVariable( 'RedirectURI' ) ? (string)$http->postVariable( 'RedirectURI' ) : '/c';
if ( $back === '' || $back[0] !== '/' || strpos( $back, '//' ) === 0 || preg_match( '/[\r\n\\\\]/', $back ) )
    $back = '/c';
if ( !eZUser::currentUser()->isRegistered() )
    return $Module->redirectTo( '/user/login' );
if ( $_SERVER['REQUEST_METHOD'] !== 'POST' || !$http->hasPostVariable( 'NodeID' ) )
    return $Module->redirectTo( $back );
$result = sevenxDiggCloneCategoryFollow::change( (int)$http->postVariable( 'NodeID' ),
                                                 (string)$http->postVariable( 'FollowAction' ) );
$anchor = '';
if ( $result['ok'] )
{
    $node = eZContentObjectTreeNode::fetch( (int)$result['node_id'] );
    if ( $node )
        $anchor = '#cat-' . basename( trim( (string)$node->attribute( 'path_identification_string' ), '/' ) );
}
return $Module->redirectTo( preg_replace( '/#.*$/', '', $back ) . $anchor );

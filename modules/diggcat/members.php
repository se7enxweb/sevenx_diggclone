<?php
/**
 * diggcat/members (owner request 2026-12-10): the filter form of /users/members without JavaScript. Reads the posted
 * MemberFilter and MemberSort and redirects to the member directory with them as view parameters
 * (/users/members/(sort)/newest/(filter)/ann-lee); a query string is never used. With JavaScript the page filters its
 * cards in place and this view is not called. The form token (ezformtoken) is checked for every POST before this view
 * runs. Anything but a POST goes back to the directory.
 *
 * Settings: diggstats.ini [Members] PageURL (default /users/members).
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$Module = $Params['Module'];
$http = eZHTTPTool::instance();
$ini = eZINI::instance( 'diggstats.ini' );
$page = $ini->hasVariable( 'Members', 'PageURL' ) ? '/' . trim( (string)$ini->variable( 'Members', 'PageURL' ), '/' ) : '/users/members';
if ( $_SERVER['REQUEST_METHOD'] !== 'POST' )
    return $Module->redirectTo( $page );
$sort = $http->hasPostVariable( 'MemberSort' ) ? (string)$http->postVariable( 'MemberSort' ) : '';
$sorts = sevenxDiggCloneStatsFunctionCollection::memberSorts();
$uri = $page;
if ( in_array( $sort, $sorts, true ) && $sort !== $sorts[0] )
    $uri .= '/(sort)/' . $sort;
$words = $http->hasPostVariable( 'ClearFilter' ) ? array()
       : sevenxDiggCloneStatsFunctionCollection::memberFilterWords( $http->hasPostVariable( 'MemberFilter' ) ? $http->postVariable( 'MemberFilter' ) : '' );
if ( $words )
    $uri .= '/(filter)/' . rawurlencode( implode( '-', $words ) );
return $Module->redirectTo( $uri );

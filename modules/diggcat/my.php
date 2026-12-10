<?php
/**
 * diggcat/my (owner request 2026-12-09): the categories the signed-in member follows, as cards, and their newest
 * stories (template diggcat/my.tpl). Visitors go to the sign-in page. Not view-cached: it belongs to the member.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$Module = $Params['Module'];
$user = eZUser::currentUser();
if ( !$user->isRegistered() )
    return $Module->redirectTo( '/user/login' );
$followed = sevenxDiggCloneCategoryFollow::nodeIDs( $user->attribute( 'contentobject_id' ) );
$data = sevenxDiggCloneStats::data();
$categories = array();
$stories = array();
foreach ( $followed as $nodeID )
{
    if ( !isset( $data['categories'][$nodeID] ) )
        continue;
    $category = $data['categories'][$nodeID];
    $categories[] = $category;
    foreach ( $category['previews'] as $story )
    {
        $story['category'] = array( 'name' => $category['name'], 'url' => $category['url'], 'accent' => $category['accent'] );
        $stories[$story['object_id']] = $story;
    }
}
usort( $stories, function ( $a, $b ) { return $b['published'] <=> $a['published']; } );
$tpl = eZTemplate::factory();
$tpl->setVariable( 'categories', $categories );
$tpl->setVariable( 'stories', array_values( $stories ) );
$tpl->setVariable( 'followed', $followed );
$Result = array();
$Result['content'] = $tpl->fetch( 'design:diggcat/my.tpl' );
$Result['path'] = array( array( 'url' => '/c', 'text' => 'Categories' ), array( 'url' => false, 'text' => 'My categories' ) );
$Result['title'] = 'My categories';

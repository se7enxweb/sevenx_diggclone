<?php
/**
 * @copyright Copyright (C) eZ Systems AS. All rights reserved.
 * @license For full copyright and license information view LICENSE file distributed with this source code.
 * @version //autogentag//
 * @package kernel
 */

$http = eZHTTPTool::instance();
$module = $Params['Module'];
$objectID = $Params['ObjectID'];
$offset = $Params['Offset'];

if( !is_numeric( $offset ) )
{
    $offset = 0;
}

/*
if( $module->isCurrentAction( 'RemoveCollections' ) && $http->hasPostVariable( 'CollectionIDArray' ) )
{
    $collectionIDArray = $http->postVariable( 'CollectionIDArray' );
    $http->setSessionVariable( 'CollectionIDArray', $collectionIDArray );
    $http->setSessionVariable( 'ObjectID', $objectID );

    $collections = count( $collectionIDArray );

    $tpl = eZTemplate::factory();
    $tpl->setVariable( 'module', $module );
    $tpl->setVariable( 'collections', $collections );
    $tpl->setVariable( 'object_id', $objectID );
    $tpl->setVariable( 'remove_type', 'collections' );

    $Result = array();
    $Result['content'] = $tpl->fetch( 'design:infocollector/confirmremoval.tpl' );
    $Result['path'] = array( array( 'url' => false,
                                    'text' => ezpI18n::tr( 'kernel/infocollector', 'Collected information' ) ) );
    return;
}
*/

/*
if( $module->isCurrentAction( 'ConfirmRemoval' ) )
{
    $collectionIDArray = $http->sessionVariable( 'CollectionIDArray' );

    if( is_array( $collectionIDArray ) )
    {
        foreach( $collectionIDArray as $collectionID )
        {
            DiggInfoCollection::removeCollection( $collectionID );
        }
    }

    $objectID = $http->sessionVariable( 'ObjectID' );
    $module->redirectTo( '/infocollector/collectionlist/' . $objectID );
}
*/

if( eZPreferences::value( 'admin_infocollector_list_limit' ) )
{
    switch( eZPreferences::value( 'admin_infocollector_list_limit' ) )
    {
        case '2': { $limit = 25; } break;
        case '3': { $limit = 50; } break;
        default:  { $limit = 10; } break;
    }
}
else
{
    $limit = 10;
}

$object = false;

if( is_numeric( $objectID ) )
{
    $object = eZContentObject::fetch( $objectID );
}

if( !$object )
{
    return $module->handleError( eZError::KERNEL_NOT_AVAILABLE, 'kernel' );
}

$collections = DiggInfoCollection::fetchCollectionsList( $objectID, /* object id */
                                                              false, /* creator id */
                                                              false, /* user identifier */
                                                              array( 'limit' => $limit,'offset' => $offset ) /* limit array */ );
$numberOfCollections = DiggInfoCollection::fetchCollectionsCount( $objectID );

$viewParameters = array( 'offset' => $offset );
$objectName = $object->attribute( 'name' );

// siteaccess digg (owner request 2026-12-09): who dugg one story, in the layout of /tools/top-stories like digg spy:
// a story header widget with links back to the story, then the voter cards (parts/digg_spy_card.tpl without the
// story part), paged by the (offset) view parameter. Siteaccesses on another design keep the table below.
$spyAccess = eZSiteAccess::current();
if ( ( is_array( $spyAccess ) && isset( $spyAccess['name'] ) && $spyAccess['name'] === 'digg' )
    || eZINI::instance()->variable( 'DesignSettings', 'SiteDesign' ) === 'digg' )
{
    require_once __DIR__ . '/spyfeed.php';
    $storyNode = $object->attribute( 'main_node' );
    $diggTotal = sevenxDiggCloneSpyFeed::total( (int)$object->attribute( 'id' ) );
    $tpl = eZTemplate::factory();
    $tpl->setVariable( 'limit', $limit );
    $tpl->setVariable( 'view_parameters', $viewParameters );
    $tpl->setVariable( 'object', $object );
    $tpl->setVariable( 'story_node', $storyNode ? $storyNode : false );
    $tpl->setVariable( 'category_node', $storyNode ? $storyNode->attribute( 'parent' ) : false );
    $tpl->setVariable( 'digg_total', $diggTotal );
    $tpl->setVariable( 'voters', sevenxDiggCloneSpyFeed::entries( $limit, $offset, true, (int)$object->attribute( 'id' ) ) );
    $Result = array();
    $Result['content'] = $tpl->fetch( 'design:digg/spy_collectionlist.tpl' );
    $Result['path'] = array( array( 'url' => false, 'text' => 'Who dugg: ' . $objectName ) );
    return;
}

$tpl = eZTemplate::factory();
$tpl->setVariable( 'module', $module );
$tpl->setVariable( 'limit', $limit );
$tpl->setVariable( 'view_parameters', $viewParameters );
$tpl->setVariable( 'object', $object );
$tpl->setVariable( 'collection_array', $collections );
$tpl->setVariable( 'collection_count', $numberOfCollections );

$Result = array();
$Result['content'] = $tpl->fetch( 'design:infocollector/collectionlist.tpl' );
$Result['path'] = array( array( 'url' => '/infocollector/overview',
                                'text' => ezpI18n::tr( 'kernel/infocollector', 'Collected information' ) ),
                         array( 'url' => false,
                                'text' => $objectName ) );

?>
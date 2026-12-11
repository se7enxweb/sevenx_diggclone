<?php
/**
 * @copyright Copyright (C) eZ Systems AS. All rights reserved.
 * @license For full copyright and license information view LICENSE file distributed with this source code.
 * @version //autogentag//
 * @package kernel
 */

$http = eZHTTPTool::instance();
$module = $Params['Module'];
$offset = $Params['Offset'];

if( !is_numeric( $offset ) )
{
    $offset = 0;
}

/*
if( $module->isCurrentAction( 'RemoveObjectCollection' ) && $http->hasPostVariable( 'ObjectIDArray' ) )
{
    $objectIDArray = $http->postVariable( 'ObjectIDArray' );
    $http->setSessionVariable( 'ObjectIDArray', $objectIDArray );

    $collections = 0;

    foreach( $objectIDArray as $objectID )
    {
        $collections += DiggInfoCollection::fetchCollectionCountForObject( $objectID );
    }

    $tpl = eZTemplate::factory();
    $tpl->setVariable( 'module', $module );
    $tpl->setVariable( 'collections', $collections );
    $tpl->setVariable( 'remove_type', 'objects' );

    $Result = array();
    $Result['content'] = $tpl->fetch( 'design:infocollector/confirmremoval.tpl' );
    $Result['path'] = array( array( 'url' => false,
                                    'text' => ezpI18n::tr( 'kernel/infocollector', 'Collected information' ) ) );
    return;
}


if( $module->isCurrentAction( 'ConfirmRemoval' ) )
{

    $objectIDArray = $http->sessionVariable( 'ObjectIDArray' );

    if( is_array( $objectIDArray) )
    {
        foreach( $objectIDArray as $objectID )
        {
            DiggInfoCollection::removeContentObject( $objectID );
        }
    }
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


// digg spy (owner request 2026-12-09): siteaccess digg shows one list of votes, the most recently cast first, each
// card with its voter and its story (sevenxDiggCloneSpyFeed, modules/spy/spyfeed.php, shared with spy/feed for the
// live updates). Siteaccesses on another design keep the list of dugg objects below unchanged.
require_once __DIR__ . '/spyfeed.php';
$spyAccess = eZSiteAccess::current();
// the new layout follows the design "digg" (1.1.18): the siteaccess named digg, or any whose SiteDesign is digg
$spyActivityList = ( is_array( $spyAccess ) && isset( $spyAccess['name'] ) && $spyAccess['name'] === 'digg' )
    || eZINI::instance()->variable( 'DesignSettings', 'SiteDesign' ) === 'digg';
$objects = array();
$numberOfInfoCollectorObjects = 0;
$voteVersion = '';
$activity = array();
$activityTotal = 0;
$activityVersion = 0;
if ( $spyActivityList )
{
    $activityNewest = sevenxDiggCloneSpyFeed::newest();
    $activity = sevenxDiggCloneSpyFeed::page( $limit, $offset );
    $activityTotal = (int)$activityNewest['total'];
    $activityVersion = (int)$activityNewest['version'];
}
else
{
$db = eZDB::instance();
$objects = $db->arrayQuery( 'SELECT DISTINCT ezcontentobject.id AS contentobject_id,
                                             ezcontentobject.name,
                                             ezcontentobject_tree.main_node_id,
                                             ezcontentclass.serialized_name_list,
                                             ezcontentclass.identifier AS class_identifier
                             FROM ezcontentobject,
                                  ezcontentobject_tree,
                                  ezcontentclass
                             WHERE ezcontentobject_tree.contentobject_id = ezcontentobject.id
                                   AND ezcontentobject.contentclass_id = ezcontentclass.id
                                   AND ezcontentclass.version = ' . eZContentClass::VERSION_STATUS_DEFINED . '
                                   AND ezcontentobject.id IN
                                   ( SELECT DISTINCT digginfocollection.contentobject_id FROM digginfocollection )
                             ORDER BY ezcontentobject.name ASC',
                             array( 'limit'  => (int)$limit,
                                    'offset' => (int)$offset ) );

$infoCollectorObjectsQuery = $db->arrayQuery( 'SELECT COUNT( DISTINCT digginfocollection.contentobject_id ) as count
                                               FROM digginfocollection,
                                                    ezcontentobject,
                                                    ezcontentobject_tree
                                               WHERE
                                                    digginfocollection.contentobject_id=ezcontentobject.id
                                                    AND digginfocollection.contentobject_id=ezcontentobject_tree.contentobject_id' );
$numberOfInfoCollectorObjects = 0;

if ( $infoCollectorObjectsQuery )
{
    $numberOfInfoCollectorObjects = $infoCollectorObjectsQuery[0]['count'];
}

// First and last vote and the vote count of every listed object in one grouped query
// (was three queries per object).
$collectionStats = array();
$objectIDs = array();
foreach ( $objects as $object )
{
    $objectIDs[] = (int)$object['contentobject_id'];
}
if ( $objectIDs )
{
    $rows = $db->arrayQuery( 'SELECT contentobject_id, MIN( created ) AS first_collection, MAX( created ) AS last_collection,
                                     COUNT(*) AS collections
                              FROM digginfocollection
                              WHERE contentobject_id IN ( ' . implode( ', ', $objectIDs ) . ' )
                              GROUP BY contentobject_id' );
    foreach ( $rows as $row )
    {
        $collectionStats[(int)$row['contentobject_id']] = $row;
    }
}

foreach ( array_keys( $objects ) as $i )
{
    $stats = $collectionStats[(int)$objects[$i]['contentobject_id']] ?? array( 'first_collection' => false, 'last_collection' => false, 'collections' => 0 );
    $objects[$i]['first_collection'] = $stats['first_collection'];
    $objects[$i]['last_collection'] = $stats['last_collection'];
    $objects[$i]['class_name'] = eZContentClassNameList::nameFromSerializedString( $objects[$i]['serialized_name_list'] );
    $objects[$i]['collections'] = (int)$stats['collections'];
}

// Changes whenever a vote is added or removed: the template keys its list cache on it.
$voteVersion = $db->arrayQuery( 'SELECT COALESCE( MAX( id ), 0 ) AS max_id, COUNT(*) AS total FROM digginfocollection' );
$voteVersion = ( $voteVersion ? $voteVersion[0]['max_id'] . '-' . $voteVersion[0]['total'] : (string)time() )
             . '-' . (int)eZExpiryHandler::getTimestamp( 'digg-vote-version', 0 );   // an undigg keeps id and total
}

$viewParameters = array( 'offset' => $offset );

$tpl = eZTemplate::factory();
$tpl->setVariable( 'module', $module );
$tpl->setVariable( 'limit', $limit );
$tpl->setVariable( 'view_parameters', $viewParameters );
$tpl->setVariable( 'object_array', $objects );
$tpl->setVariable( 'object_count', $numberOfInfoCollectorObjects );
$tpl->setVariable( 'vote_version', $voteVersion );

$tpl->setVariable( 'activity', $activity );
$tpl->setVariable( 'activity_total', $activityTotal );
$tpl->setVariable( 'activity_version', $activityVersion );
$Result = array();
$Result['content'] = $tpl->fetch( 'design:digg/overview.tpl' );
// siteaccess digg (owner request 2026-12-09): the page and browser title; the pagelayout appends the site name.
$spyTitle = $spyActivityList ? "Digg Spy : See what's happening on Digg Today!" : ezpI18n::tr( 'kernel/infocollector', 'Collected information' );
$Result['path'] = array( array( 'url' => false,
                                'text' => $spyTitle ) );

?>
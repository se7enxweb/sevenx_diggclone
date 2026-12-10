<?php
/**
 * Fetch functions of the module diggstats (sevenx_diggclone), used by /tools/top-users (full/topusers.tpl):
 *   fetch( 'diggstats', 'top_owners', hash( 'class_identifier', 'story', 'limit', 50, 'offset', 0 ) )
 *   fetch( 'diggstats', 'top_owners_summary', hash( 'class_identifier', 'story' ) )
 * See classes/sevenxdiggclonetopownersfunctioncollection.php.
 *
 * Activity figures (owner request 2026-12-09; classes/sevenxdiggclonestats.php, sevenxdiggclonestatsfunctioncollection.php):
 *   fetch( 'diggstats', 'version' ), fetch( 'diggstats', 'category_cards' ), fetch( 'diggstats', 'category', hash( 'node_id', 698 ) ),
 *   fetch( 'diggstats', 'site' ), fetch( 'diggstats', 'member', hash( 'user_id', 14 ) ),
 *   fetch( 'diggstats', 'story', hash( 'object_id', 1, 'owner_id', 14 ) ),
 *   fetch( 'diggstats', 'members', hash( 'sort', 'active', 'filter', '', 'offset', 0, 'limit', 30 ) )   (/users/members)
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$FunctionList = array();
$FunctionList['top_owners'] = array( 'name' => 'top_owners',
                                     'operation_types' => array( 'read' ),
                                     'call_method' => array( 'class' => 'sevenxDiggCloneTopOwnersFunctionCollection',
                                                             'method' => 'fetchTopOwners' ),
                                     'parameter_type' => 'standard',
                                     'parameters' => array( array( 'name' => 'class_identifier',
                                                                   'type' => 'string',
                                                                   'required' => true ),
                                                            array( 'name' => 'limit',
                                                                   'type' => 'integer',
                                                                   'required' => false,
                                                                   'default' => 50 ),
                                                            array( 'name' => 'offset',
                                                                   'type' => 'integer',
                                                                   'required' => false,
                                                                   'default' => 0 ) ) );
$FunctionList['top_owners_summary'] = array( 'name' => 'top_owners_summary',
                                             'operation_types' => array( 'read' ),
                                             'call_method' => array( 'class' => 'sevenxDiggCloneTopOwnersFunctionCollection',
                                                                     'method' => 'fetchTopOwnersSummary' ),
                                             'parameter_type' => 'standard',
                                             'parameters' => array( array( 'name' => 'class_identifier',
                                                                           'type' => 'string',
                                                                           'required' => true ) ) );

$FunctionList['version'] = array( 'name' => 'version',
                                  'operation_types' => array( 'read' ),
                                  'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                          'method' => 'fetchVersion' ),
                                  'parameter_type' => 'standard',
                                  'parameters' => array() );
$FunctionList['category_cards'] = array( 'name' => 'category_cards',
                                         'operation_types' => array( 'read' ),
                                         'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                                 'method' => 'fetchCategoryCards' ),
                                         'parameter_type' => 'standard',
                                         'parameters' => array() );
$FunctionList['category'] = array( 'name' => 'category',
                                   'operation_types' => array( 'read' ),
                                   'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                           'method' => 'fetchCategory' ),
                                   'parameter_type' => 'standard',
                                   'parameters' => array( array( 'name' => 'node_id',
                                                                 'type' => 'integer',
                                                                 'required' => true ) ) );
$FunctionList['site'] = array( 'name' => 'site',
                               'operation_types' => array( 'read' ),
                               'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                       'method' => 'fetchSite' ),
                               'parameter_type' => 'standard',
                               'parameters' => array() );
$FunctionList['member'] = array( 'name' => 'member',
                                 'operation_types' => array( 'read' ),
                                 'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                         'method' => 'fetchMember' ),
                                 'parameter_type' => 'standard',
                                 'parameters' => array( array( 'name' => 'user_id',
                                                               'type' => 'integer',
                                                               'required' => true ) ) );
$FunctionList['story'] = array( 'name' => 'story',
                                'operation_types' => array( 'read' ),
                                'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                        'method' => 'fetchStory' ),
                                'parameter_type' => 'standard',
                                'parameters' => array( array( 'name' => 'object_id',
                                                              'type' => 'integer',
                                                              'required' => true ),
                                                       array( 'name' => 'owner_id',
                                                              'type' => 'integer',
                                                              'required' => false,
                                                              'default' => 0 ) ) );
$FunctionList['followed'] = array( 'name' => 'followed',
                                   'operation_types' => array( 'read' ),
                                   'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                           'method' => 'fetchFollowed' ),
                                   'parameter_type' => 'standard',
                                   'parameters' => array( array( 'name' => 'user_id',
                                                                 'type' => 'integer',
                                                                 'required' => true ) ) );
$FunctionList['members'] = array( 'name' => 'members',
                                  'operation_types' => array( 'read' ),
                                  'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                          'method' => 'fetchMembers' ),
                                  'parameter_type' => 'standard',
                                  'parameters' => array( array( 'name' => 'sort',
                                                                'type' => 'string',
                                                                'required' => false,
                                                                'default' => 'active' ),
                                                         array( 'name' => 'filter',
                                                                'type' => 'string',
                                                                'required' => false,
                                                                'default' => '' ),
                                                         array( 'name' => 'offset',
                                                                'type' => 'integer',
                                                                'required' => false,
                                                                'default' => 0 ),
                                                         array( 'name' => 'limit',
                                                                'type' => 'integer',
                                                                'required' => false,
                                                                'default' => 30 ) ) );
$FunctionList['followed_members'] = array( 'name' => 'followed_members',
                                           'operation_types' => array( 'read' ),
                                           'call_method' => array( 'class' => 'sevenxDiggCloneStatsFunctionCollection',
                                                                   'method' => 'fetchFollowedMembers' ),
                                           'parameter_type' => 'standard',
                                           'parameters' => array( array( 'name' => 'user_id',
                                                                         'type' => 'integer',
                                                                         'required' => true ) ) );

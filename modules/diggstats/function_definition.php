<?php
/**
 * Fetch functions of the module diggstats (sevenx_diggclone), used by /tools/top-users (full/topusers.tpl):
 *   fetch( 'diggstats', 'top_owners', hash( 'class_identifier', 'story', 'limit', 50, 'offset', 0 ) )
 *   fetch( 'diggstats', 'top_owners_summary', hash( 'class_identifier', 'story' ) )
 * See classes/sevenxdiggclonetopownersfunctioncollection.php.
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

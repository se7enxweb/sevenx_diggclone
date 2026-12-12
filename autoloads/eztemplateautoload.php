<?php
/**
 * Template operators of sevenx_diggclone.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license https://www.gnu.org/licenses/gpl-2.0.txt GNU General Public License v2 (or any later version)
 * @package sevenx_diggclone
 */

$eZTemplateOperatorArray = array();
$eZTemplateOperatorArray[] = array( 'script' => 'extension/sevenx_diggclone/autoloads/diggclonetemplateoperators.php',
                                    'class' => 'DiggCloneTemplateOperators',
                                    'operator_names' => array( 'diggclone_vote_counts', 'diggclone_page_state' ) );

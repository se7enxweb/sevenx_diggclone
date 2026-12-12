<?php
/**
 * File containing the DiggCloneTemplateOperators class.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license https://www.gnu.org/licenses/gpl-2.0.txt GNU General Public License v2 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * diggclone_vote_counts: $nodes|diggclone_vote_counts() gives object id => digg count for a whole story list in one
 *                        query.
 * diggclone_page_state:  $html|diggclone_page_state() keeps the vote form that fits the current reader and fills in
 *                        the member's own header links (see DiggClonePageState). Used by the pagelayout, outside
 *                        every cache-block.
 */
if ( !class_exists( 'DiggClonePageState' ) )
    require_once __DIR__ . '/../classes/diggclonepagestate.php';

class DiggCloneTemplateOperators
{
    public function operatorList()
    {
        return array( 'diggclone_vote_counts', 'diggclone_page_state' );
    }

    public function namedParameterPerOperator()
    {
        return true;
    }

    public function namedParameterList()
    {
        return array( 'diggclone_vote_counts' => array(), 'diggclone_page_state' => array() );
    }

    public function modify( $tpl, $operatorName, $operatorParameters, $rootNamespace, $currentNamespace, &$operatorValue, $namedParameters )
    {
        switch ( $operatorName )
        {
            case 'diggclone_vote_counts':
                $operatorValue = DiggClonePageState::diggCounts( is_array( $operatorValue ) ? $operatorValue : array() );
                break;
            case 'diggclone_page_state':
                $operatorValue = DiggClonePageState::applyForCurrentUser( $operatorValue );
                break;
        }
    }
}

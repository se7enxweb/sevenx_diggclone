<?php
/**
 * Extended attribute filter for content/tree and content/tree_count: keeps the content objects one
 * member has dugg. A digg is a sevenx_digg information collection by the member (creator_id) whose
 * option is 0; an undigg overwrites the same collection with option 1, so it drops out again.
 * This is the same rule the dugg() template operator applies to one story.
 *
 * Template use:
 *   'extended_attribute_filter', hash( 'id', 'DiggCloneDuggByMember',
 *                                      'params', hash( 'member_id', $user_object_id ) )
 *
 * EXISTS rather than a join, so a member with more than one collection for a story still lists it once.
 *
 * @license GNU General Public License v2.0 (or any later version)
 */
class sevenxDiggCloneDuggListFilter
{
    /**
     * @param array $params member_id: the member's user content object id
     * @return array tables, joins and columns for eZContentObjectTreeNode
     */
    public function duggByMember( $params )
    {
        $memberID = ( is_array( $params ) && isset( $params['member_id'] ) ) ? (int)$params['member_id'] : 0;
        if ( $memberID <= 0 )
        {
            // No member: nothing is dugg
            return array( 'tables' => '', 'joins' => '1 = 0 AND ', 'columns' => '' );
        }

        $joins = "EXISTS ( SELECT 1 FROM digginfocollection dcdbm_c, digginfocollection_attribute dcdbm_a
                           WHERE dcdbm_c.contentobject_id = ezcontentobject.id
                             AND dcdbm_c.creator_id = $memberID
                             AND dcdbm_a.informationcollection_id = dcdbm_c.id
                             AND dcdbm_a.data_int = 0 ) AND ";

        return array( 'tables' => '', 'joins' => $joins, 'columns' => '' );
    }
}

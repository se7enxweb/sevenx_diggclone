<?php
/**
 * File containing the sevenxDiggCloneTopOwnersFunctionCollection class.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * Template fetch functions of the module diggstats: the members with the most published objects of a content class
 * (stories, comments), counted per owner in one grouped query.
 *
 *   fetch( 'diggstats', 'top_owners', hash( 'class_identifier', 'story', 'limit', 50 ) )
 *   fetch( 'diggstats', 'top_owners_summary', hash( 'class_identifier', 'comment' ) )
 *
 * Counted: objects of the class with status published, owned by anyone but the excluded accounts (the anonymous
 * user and diggstats.ini [Rankings]: admin and the Administrator users group by default), with at least one
 * location that is neither hidden nor invisible, whose owner is a published object. Order: count, then the newest
 * object, then the owner id, so the ranking is stable.
 */
class sevenxDiggCloneTopOwnersFunctionCollection
{
    /**
     * @return array( 'result' => array of hash( rank, owner_id, count, last_published, node, name ) )
     */
    static public function fetchTopOwners( $classIdentifier, $limit = 50, $offset = 0 )
    {
        $db = eZDB::instance();
        $rows = $db->arrayQuery( 'SELECT o.owner_id, COUNT(*) AS n, MAX(o.published) AS last_published '
                                 . self::fromWhere( $classIdentifier )
                                 . ' GROUP BY o.owner_id ORDER BY n DESC, last_published DESC, o.owner_id ASC',
                                 array( 'limit' => max( 1, min( 500, (int)$limit ) ), 'offset' => max( 0, (int)$offset ) ) );
        if ( !is_array( $rows ) || !$rows )
        {
            return array( 'result' => array() );
        }

        $ownerIDs = array();
        foreach ( $rows as $row )
        {
            $ownerIDs[] = (int)$row['owner_id'];
        }
        $nodes = array();
        foreach ( (array)eZContentObjectTreeNode::findMainNodeArray( $ownerIDs, true ) as $node )
        {
            $nodes[(int)$node->attribute( 'contentobject_id' )] = $node;
        }

        $result = array();
        $rank = max( 0, (int)$offset );
        foreach ( $rows as $row )
        {
            $ownerID = (int)$row['owner_id'];
            $node = isset( $nodes[$ownerID] ) ? $nodes[$ownerID] : false;
            $result[] = array( 'rank' => ++$rank,
                               'owner_id' => $ownerID,
                               'count' => (int)$row['n'],
                               'last_published' => (int)$row['last_published'],
                               'node' => $node,
                               'name' => $node ? $node->attribute( 'name' ) : '' );
        }
        return array( 'result' => $result );
    }

    /**
     * @return array( 'result' => hash( owners, objects ) )
     */
    static public function fetchTopOwnersSummary( $classIdentifier )
    {
        $db = eZDB::instance();
        $rows = $db->arrayQuery( 'SELECT COUNT(DISTINCT o.owner_id) AS owners, COUNT(*) AS objects ' . self::fromWhere( $classIdentifier ) );
        $row = is_array( $rows ) && $rows ? $rows[0] : array( 'owners' => 0, 'objects' => 0 );
        return array( 'result' => array( 'owners' => (int)$row['owners'], 'objects' => (int)$row['objects'] ) );
    }

    /**
     * FROM and WHERE shared by both fetches.
     */
    static protected function fromWhere( $classIdentifier )
    {
        $db = eZDB::instance();
        $class = $db->escapeString( (string)$classIdentifier );
        $excluded = implode( ', ', array_map( 'intval', array_keys( sevenxDiggCloneStats::excludedUserIDs() ) ) );
        return "FROM ezcontentobject o
                JOIN ezcontentclass c ON c.id = o.contentclass_id AND c.version = 0
                JOIN ezcontentobject u ON u.id = o.owner_id AND u.status = 1
                WHERE c.identifier = '$class'
                  AND o.status = 1
                  AND o.owner_id NOT IN ( $excluded )
                  AND EXISTS ( SELECT 1 FROM ezcontentobject_tree t WHERE t.contentobject_id = o.id AND t.is_hidden = 0 AND t.is_invisible = 0 )";
    }
}

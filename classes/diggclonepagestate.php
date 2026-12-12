<?php
/**
 * File containing the DiggClonePageState class.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license https://www.gnu.org/licenses/gpl-2.0.txt GNU General Public License v2 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * Vote counts of a whole story list in one query, and what differs per member put into pages after they were built.
 *
 * Why: a story list asked the database twice per story for its vote count and once more whether the reader had
 * voted, and the lists, the story pages and the header were kept in cache-blocks per member (keyed on the user id),
 * so every member built every page alone. Now the pages are the same for every member with the same roles:
 *
 * - diggCounts() returns the digg count of every story of a list with one query (the same numbers as
 *   fetch( 'contextual', 'collected_digg_info_count_list' )[0], option 0 of the vote attribute);
 * - the vote widget (content/datatype/collect/ezdiggboxoption.tpl) writes both of its forms, each between markers
 *       <!--dcv:<object id>:up--> ... <!--/dcv-->   (the reader has not dugg the story: digg it)
 *       <!--dcv:<object id>:dn--> ... <!--/dcv-->   (the reader dugg it: undigg)
 * - the header writes the member's own links as markers (<!--dcm:profile_url--> and the like, see MEMBER_FIELDS);
 * - the pagelayout passes the header and the module result through apply() (operator diggclone_page_state), which
 *   keeps the vote form that fits the reader (one query for the stories on the page) and fills in the member's links.
 *
 * Anonymous readers always get the digg-it form, as before (their votes are told apart by session).
 */
class DiggClonePageState
{
    /** Option 0 of the vote attribute is a digg; an undigg overwrites the member's vote with option 1. */
    const OPTION_DIGG = 0;

    /** The class attribute identifier of the vote (ezdiggboxoption) in the story classes. */
    const ATTRIBUTE_IDENTIFIER = 'diggs';

    const VOTE_PATTERN = '#<!--dcv:(\d+):(up|dn)-->(.*?)<!--/dcv-->#s';

    const MEMBER_PATTERN = '#<!--dcm:([a-z_]+)-->#';

    /** The member markers the header may use. */
    const MEMBER_FIELDS = array( 'object_id', 'main_node_id', 'profile_url', 'diggs_url', 'submitted_url' );

    /**
     * The digg count of each object, 0 for objects without votes.
     *
     * @param array $items content nodes, content objects, object ids, or lists of them (array( count, node ) pairs)
     * @return int[] object id => count
     */
    public static function diggCounts( array $items )
    {
        $ids = self::objectIDs( $items );
        if ( !$ids )
            return array();
        $counts = array_fill_keys( $ids, 0 );
        $db = eZDB::instance();
        $in = implode( ',', $ids );
        $identifier = $db->escapeString( self::ATTRIBUTE_IDENTIFIER );
        $rows = $db->arrayQuery(
            "SELECT c.contentobject_id AS object_id, COUNT( a.id ) AS count
               FROM digginfocollection c, digginfocollection_attribute a
              WHERE a.informationcollection_id = c.id
                AND c.contentobject_id IN ( $in )
                AND a.data_int = " . self::OPTION_DIGG . "
                AND a.contentobject_attribute_id IN (
                      SELECT oa.id FROM ezcontentobject_attribute oa
                       WHERE oa.contentobject_id IN ( $in )
                         AND oa.contentclassattribute_id IN (
                               SELECT ca.id FROM ezcontentclass_attribute ca
                                WHERE ca.identifier = '$identifier' AND ca.version = 0 ) )
              GROUP BY c.contentobject_id" );
        foreach ( (array)$rows as $row )
            $counts[(int)$row['object_id']] = (int)$row['count'];
        return $counts;
    }

    /**
     * The objects among $objectIDs whose vote by this member is a digg (the dugg operator's question, for a list).
     *
     * @param int $userID the member's content object id
     * @param int[] $objectIDs
     * @return int[] object ids
     */
    public static function userDuggIDs( $userID, array $objectIDs )
    {
        $ids = self::objectIDs( $objectIDs );
        $userID = (int)$userID;
        if ( !$ids || $userID <= 0 )
            return array();
        $rows = eZDB::instance()->arrayQuery(
            'SELECT DISTINCT c.contentobject_id AS object_id
               FROM digginfocollection c, digginfocollection_attribute a
              WHERE a.informationcollection_id = c.id
                AND c.creator_id = ' . $userID . '
                AND c.contentobject_id IN ( ' . implode( ',', $ids ) . ' )
                AND a.data_int = ' . self::OPTION_DIGG );
        $dugg = array();
        foreach ( (array)$rows as $row )
            $dugg[] = (int)$row['object_id'];
        return $dugg;
    }

    /**
     * The object ids of the vote widgets in a piece of markup.
     *
     * @param string $html
     * @return int[]
     */
    public static function markedObjectIDs( $html )
    {
        if ( !is_string( $html ) || strpos( $html, '<!--dcv:' ) === false )
            return array();
        preg_match_all( '#<!--dcv:(\d+):(?:up|dn)-->#', $html, $m );
        return array_values( array_unique( array_map( 'intval', $m[1] ) ) );
    }

    /**
     * Keeps, for each vote widget, the form that fits a reader who dugg the objects in $duggIDs, puts the member's
     * values in place of the member markers ('' for a field not given), and drops every marker.
     * Pure: no database, no session.
     *
     * @param string $html
     * @param int[] $duggIDs
     * @param array $member field => value (already escaped for HTML), see MEMBER_FIELDS
     * @return string
     */
    public static function apply( $html, array $duggIDs, array $member = array() )
    {
        if ( !is_string( $html ) )
            return $html;
        if ( strpos( $html, '<!--dcv:' ) !== false )
        {
            $dugg = array_flip( array_map( 'intval', $duggIDs ) );
            $result = preg_replace_callback( self::VOTE_PATTERN, function ( $m ) use ( $dugg )
            {
                $isDugg = isset( $dugg[(int)$m[1]] );
                return ( $m[2] === 'dn' ) === $isDugg ? $m[3] : '';
            }, $html );
            // a failed match (backtrack limit on a huge page) keeps the page rather than losing it
            if ( $result !== null )
                $html = $result;
        }
        if ( strpos( $html, '<!--dcm:' ) !== false )
        {
            $result = preg_replace_callback( self::MEMBER_PATTERN, function ( $m ) use ( $member )
            {
                return isset( $member[$m[1]] ) ? (string)$member[$m[1]] : '';
            }, $html );
            if ( $result !== null )
                $html = $result;
        }
        return $html;
    }

    /**
     * apply() for the current reader: a signed-in member's own votes and links, anonymous readers none.
     *
     * @param string $html
     * @return string
     */
    public static function applyForCurrentUser( $html )
    {
        if ( !is_string( $html ) || ( strpos( $html, '<!--dcv:' ) === false && strpos( $html, '<!--dcm:' ) === false ) )
            return $html;
        $user = eZUser::currentUser();
        $registered = $user && $user->isRegistered();
        $dugg = array();
        $ids = self::markedObjectIDs( $html );
        if ( $ids && $registered )
            $dugg = self::userDuggIDs( $user->attribute( 'contentobject_id' ), $ids );
        $member = strpos( $html, '<!--dcm:' ) !== false && $registered ? self::memberFields( $user ) : array();
        return self::apply( $html, $dugg, $member );
    }

    /**
     * The member's own values for the header markers, worked out once per request.
     *
     * @param eZUser $user
     * @return array field => value, escaped for HTML
     */
    public static function memberFields( $user )
    {
        static $cache = array();
        $userID = (int)$user->attribute( 'contentobject_id' );
        if ( isset( $cache[$userID] ) )
            return $cache[$userID];
        $fields = array( 'object_id' => $userID );
        $object = $user->attribute( 'contentobject' );
        $node = $object instanceof eZContentObject ? $object->attribute( 'main_node' ) : null;
        if ( $node instanceof eZContentObjectTreeNode )
        {
            $fields['main_node_id'] = (int)$node->attribute( 'node_id' );
            $alias = (string)$node->attribute( 'url_alias' );
            foreach ( array( 'profile_url' => '', 'diggs_url' => '/diggs', 'submitted_url' => '/submitted' ) as $field => $suffix )
            {
                $url = $alias . $suffix;
                eZURI::transformURI( $url );
                $fields[$field] = htmlspecialchars( $url, ENT_QUOTES, 'UTF-8' );
            }
        }
        return $cache[$userID] = $fields;
    }

    /**
     * @param array $items content nodes, content objects, ids, or lists of them
     * @return int[] unique positive object ids
     */
    public static function objectIDs( array $items )
    {
        $ids = array();
        foreach ( $items as $item )
        {
            if ( is_array( $item ) )
            {
                // story lists keep array( count, node ) or array( count, node id, node ) entries
                foreach ( $item as $part )
                    if ( is_object( $part ) )
                        $item = $part;
                if ( is_array( $item ) )
                    continue;
            }
            if ( $item instanceof eZContentObjectTreeNode )
                $id = $item->attribute( 'contentobject_id' );
            else if ( $item instanceof eZContentObject )
                $id = $item->attribute( 'id' );
            else
                $id = is_scalar( $item ) ? $item : 0;
            $id = (int)$id;
            if ( $id > 0 )
                $ids[$id] = $id;
        }
        return array_values( $ids );
    }
}

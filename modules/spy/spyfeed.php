<?php
/**
 * digg spy activity (owner request 2026-12-09): one list of votes, the most recently cast first, each with its voter
 * and its story. Shared by spy/overview (the server-rendered list) and spy/feed (the live updates).
 *
 * Load, low first:
 * - The version is the expiry timestamp 'digg-vote-version' that every vote and undigg raises (DiggVoteService::
 *   afterVote, DiggModerationService): reading it costs no query.
 * - The newest FEED_SIZE entries, with their rendered cards, are kept in one shared file per installation
 *   (cache/diggspy/feed.php), rebuilt only when the version changed: one query for the votes and one batch each for
 *   stories, categories, members and digg counts, whoever asks and however many ask.
 * - Nothing in an entry belongs to the reader; no session is touched.
 *
 * Privacy: a member is shown by the public name and profile of the user's main node. The anonymous user
 * (AnonymousUserID) is "Anonymous Coward #nnnn", the number taken from a salted hash of the vote's user identifier,
 * the same everywhere and for everyone; the identifier itself, session ids, IPs and e-mails never leave this file.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

if ( !class_exists( 'sevenxDiggCloneSpyFeed', false ) )
{
class sevenxDiggCloneSpyFeed
{
    const FEED_SIZE = 50;
    const CARD_TEMPLATE = 'design:parts/digg_spy_card.tpl';

    /** @return int the vote version, raised by every vote and undigg */
    public static function version()
    {
        return (int)eZExpiryHandler::getTimestamp( 'digg-vote-version', 0 );
    }

    /**
     * The newest FEED_SIZE entries with their cards, from the shared file while the version holds.
     *
     * @return array( 'version' => int, 'total' => int, 'built' => int, 'entries' => array of hash )
     */
    public static function newest()
    {
        $version = self::version();
        $file = self::cacheFile();
        if ( is_file( $file ) )
        {
            $cached = include $file;
            if ( is_array( $cached ) && isset( $cached['version'] ) && (int)$cached['version'] === $version && $version > 0 )
                return $cached;
        }
        $data = array( 'version' => $version, 'total' => self::total(), 'built' => time(),
                       'entries' => self::entries( self::FEED_SIZE, 0, true ) );
        eZFile::create( basename( $file ), dirname( $file ), '<?php return ' . var_export( $data, true ) . ";\n", true );
        if ( function_exists( 'opcache_invalidate' ) )
            opcache_invalidate( $file, true );
        return $data;
    }

    /** @return int the number of votes that are diggs now (on one object when $objectID is given) */
    public static function total( $objectID = 0 )
    {
        $rows = eZDB::instance()->arrayQuery( 'SELECT COUNT( DISTINCT c.id ) AS n FROM digginfocollection c, digginfocollection_attribute a
                                               WHERE a.informationcollection_id = c.id AND a.data_int = 0'
                                              . ( $objectID ? ' AND c.contentobject_id = ' . (int)$objectID : '' ) );
        return $rows ? (int)$rows[0]['n'] : 0;
    }

    /**
     * Entries for a page of the list. Page one comes from the shared file; later pages are built for the request.
     *
     * @return array of hash( key, id, time, card ) (and the data fields when $withData)
     */
    public static function page( $limit, $offset )
    {
        $limit = max( 1, (int)$limit );
        $offset = max( 0, (int)$offset );
        if ( $offset + $limit <= self::FEED_SIZE )
        {
            $newest = self::newest();
            return array_slice( $newest['entries'], $offset, $limit );
        }
        return self::entries( $limit, $offset, true );
    }

    /**
     * Builds entries from the database: votes that are diggs now, most recently cast first.
     *
     * @param bool $render add the rendered card (parts/digg_spy_card.tpl)
     * @param int $objectID only the votes on this object (spy/collectionlist); its cards leave the story out
     * @return array of hash( key, id, time, card )
     */
    public static function entries( $limit, $offset = 0, $render = true, $objectID = 0 )
    {
        $filterObjectID = (int)$objectID;   // $objectID is reused for each row below
        $db = eZDB::instance();
        $anonymousUserID = (int)eZINI::instance()->variable( 'UserSettings', 'AnonymousUserID' );
        $rows = $db->arrayQuery( 'SELECT c.id, c.contentobject_id, c.creator_id, c.user_identifier, c.created, c.modified
                                  FROM digginfocollection c
                                  WHERE EXISTS ( SELECT 1 FROM digginfocollection_attribute a
                                                 WHERE a.informationcollection_id = c.id AND a.data_int = 0 )'
                                 . ( $objectID ? ' AND c.contentobject_id = ' . (int)$objectID : '' ) . '
                                  ORDER BY c.modified DESC, c.id DESC',
                                 array( 'limit' => max( 1, (int)$limit ), 'offset' => max( 0, (int)$offset ) ) );
        if ( !is_array( $rows ) || !$rows )
            return array();

        $storyIDs = array();
        $memberIDs = array();
        foreach ( $rows as $row )
        {
            $storyIDs[(int)$row['contentobject_id']] = true;
            $creatorID = (int)$row['creator_id'];
            if ( $creatorID > 0 && $creatorID !== $anonymousUserID )
                $memberIDs[$creatorID] = true;
        }
        $storyNodes = self::mainNodes( array_keys( $storyIDs ) );
        $parentIDs = array();
        foreach ( $storyNodes as $node )
            $parentIDs[(int)$node->attribute( 'parent_node_id' )] = true;
        $parentNodes = array();
        if ( $parentIDs )
        {
            $fetched = eZContentObjectTreeNode::fetch( array_keys( $parentIDs ) );
            if ( $fetched instanceof eZContentObjectTreeNode )
                $fetched = array( $fetched );
            foreach ( (array)$fetched as $node )
                $parentNodes[(int)$node->attribute( 'node_id' )] = $node;
        }
        $memberNodes = $memberIDs ? self::mainNodes( array_keys( $memberIDs ) ) : array();
        $diggCounts = array();
        foreach ( (array)$db->arrayQuery( 'SELECT c.contentobject_id, COUNT( DISTINCT c.id ) AS n
                                           FROM digginfocollection c, digginfocollection_attribute a
                                           WHERE a.informationcollection_id = c.id AND a.data_int = 0
                                                 AND c.contentobject_id IN ( ' . implode( ', ', array_map( 'intval', array_keys( $storyIDs ) ) ) . ' )
                                           GROUP BY c.contentobject_id' ) as $row )
            $diggCounts[(int)$row['contentobject_id']] = (int)$row['n'];

        $salt = self::salt();
        $teasers = array();
        $commentCounts = array();
        $tpl = $render ? eZTemplate::factory() : null;
        $entries = array();
        foreach ( $rows as $row )
        {
            $objectID = (int)$row['contentobject_id'];
            if ( !isset( $storyNodes[$objectID] ) )
                continue;
            $storyNode = $storyNodes[$objectID];
            if ( !isset( $teasers[$objectID] ) )
            {
                $teasers[$objectID] = self::teaser( $storyNode );
                $commentCounts[$objectID] = (int)$storyNode->attribute( 'children_count' );
            }
            $creatorID = (int)$row['creator_id'];
            $memberNode = ( $creatorID !== $anonymousUserID && isset( $memberNodes[$creatorID] ) ) ? $memberNodes[$creatorID] : false;
            $memberName = $memberNode ? trim( (string)$memberNode->attribute( 'name' ) ) : '';
            $anonymousSource = $creatorID === $anonymousUserID ? 'v' . (string)$row['user_identifier'] : 'u' . $creatorID;
            $time = max( (int)$row['created'], (int)$row['modified'] );
            $parentID = (int)$storyNode->attribute( 'parent_node_id' );
            $vote = array( 'id' => (int)$row['id'],
                           'key' => (int)$row['id'] . '-' . $time,
                           'is_member' => (bool)$memberNode,
                           'member_node' => $memberNode,
                           'member_name' => $memberName,
                           'initial' => $memberName !== '' ? mb_strtoupper( mb_substr( $memberName, 0, 1 ) ) : '?',
                           'anonymous_number' => $memberNode ? 0 : 1000 + hexdec( substr( sha1( $salt . '|' . $anonymousSource ), 0, 6 ) ) % 9000,
                           'story_node' => $storyNode,
                           'category_node' => isset( $parentNodes[$parentID] ) ? $parentNodes[$parentID] : false,
                           'time' => $time,
                           'ago' => self::ago( $time ),
                           'diggs' => isset( $diggCounts[$objectID] ) ? $diggCounts[$objectID] : 0,
                           'intro' => $teasers[$objectID],
                           'comments' => $commentCounts[$objectID] );
            $entry = array( 'key' => $vote['key'], 'id' => $vote['id'], 'time' => $time, 'card' => '' );
            if ( $tpl )
            {
                $tpl->setVariable( 'vote', $vote );
                $tpl->setVariable( 'card_mode', $filterObjectID ? 'voter' : 'full' );
                $entry['card'] = trim( $tpl->fetch( self::CARD_TEMPLATE ) );
            }
            $entries[] = $entry;
        }
        return $entries;
    }

    /** The story's intro as plain text, at most 180 characters: the card's teaser. */
    protected static function teaser( eZContentObjectTreeNode $node )
    {
        $dataMap = $node->attribute( 'data_map' );
        if ( !isset( $dataMap['intro'] ) || !$dataMap['intro']->attribute( 'has_content' ) )
            return '';
        $content = $dataMap['intro']->attribute( 'content' );
        $html = is_object( $content ) && $content->hasAttribute( 'output' ) ? $content->attribute( 'output' )->attribute( 'output_text' ) : (string)$dataMap['intro']->attribute( 'data_text' );
        $text = trim( preg_replace( '/\s+/u', ' ', html_entity_decode( strip_tags( (string)$html ), ENT_QUOTES | ENT_HTML5, 'UTF-8' ) ) );
        return mb_strlen( $text ) > 180 ? rtrim( mb_substr( $text, 0, 177 ) ) . '...' : $text;
    }

    /** @return eZContentObjectTreeNode[] by object id */
    protected static function mainNodes( array $objectIDs )
    {
        $nodes = array();
        if ( !$objectIDs )
            return $nodes;
        foreach ( (array)eZContentObjectTreeNode::findMainNodeArray( $objectIDs, true ) as $node )
            $nodes[(int)$node->attribute( 'contentobject_id' )] = $node;
        return $nodes;
    }

    /** "5 minutes ago"; the page's script keeps it current from the card's <time datetime> */
    public static function ago( $time, $now = null )
    {
        $s = max( 0, ( $now === null ? time() : (int)$now ) - (int)$time );
        $units = array( array( 31536000, 'year' ), array( 2592000, 'month' ), array( 86400, 'day' ),
                        array( 3600, 'hour' ), array( 60, 'minute' ) );
        foreach ( $units as $unit )
        {
            if ( $s >= $unit[0] )
            {
                $n = (int)floor( $s / $unit[0] );
                return $n . ' ' . $unit[1] . ( $n === 1 ? '' : 's' ) . ' ago';
            }
        }
        return 'just now';
    }

    /** The shared file of the newest entries, in the installation's cache directory. */
    protected static function cacheFile()
    {
        return eZSys::cacheDirectory() . '/diggspy/feed.php';
    }

    /** A random salt kept in the storage directory, made once: the anonymous numbers cannot be traced back. */
    protected static function salt()
    {
        $file = eZSys::storageDirectory() . '/diggspy/salt.php';
        if ( is_file( $file ) )
        {
            $salt = include $file;
            if ( is_string( $salt ) && strlen( $salt ) >= 32 )
                return $salt;
        }
        $salt = bin2hex( random_bytes( 32 ) );
        eZFile::create( basename( $file ), dirname( $file ), '<?php return ' . var_export( $salt, true ) . ";\n", true );
        return $salt;
    }
}
}

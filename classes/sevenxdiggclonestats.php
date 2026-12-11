<?php
/**
 * File containing the sevenxDiggCloneStats class.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * digg.one's activity figures (owner request 2026-12-09): the category cards of /c, the header of a category page,
 * the site figures of the front page, the figures of a member profile and the extra line of a story card.
 *
 * Load, low first:
 * - Everything is built at once by build(): one query each for the stories with their locations, the diggs, the
 *   comments and the RSS exports, then the categories, story and member nodes in batches. Nothing is asked per card
 *   or per story while a page is drawn.
 * - The result is kept in one shared PHP file per installation (<cache>/diggstats/aggregates.php). It is rebuilt when
 *   something happened since it was built (a vote raises the expiry timestamp 'digg-vote-version'; a new story or
 *   comment is a newer ezcontentobject.published) but not more often than every MIN_AGE seconds, and in any case after
 *   MAX_AGE seconds (moves, removals and edits are caught then). Checking costs one indexed MAX() per request.
 * - One request rebuilds at a time (a non-blocking lock); the others keep reading the previous file meanwhile.
 *
 * Settings: diggstats.ini [CategoryCards] (root node, story classes, icons).
 */
class sevenxDiggCloneStats
{
    const MIN_AGE = 120;
    const MAX_AGE = 1800;
    const DAY = 86400;
    const SPARK_DAYS = 30;
    const FORMAT = 7;   // 4: members carry last_active; the member directory; 5: followers of members (2026-12-10);
                        // 6: the excluded accounts (diggstats.ini [Rankings]) left out of ranks, active members and the directory;
                        // 7: every item of a category (items, item_count) for /c

    /** @var array|null the data of this request */
    protected static $data = null;

    /**
     * All figures, from the shared file while it is fresh enough, else rebuilt.
     *
     * @return array( generated, version, categories => node id => hash, order => node ids, site => hash,
     *                members => user id => hash, stories => object id => hash )
     */
    public static function data()
    {
        if ( self::$data !== null )
            return self::$data;
        $file = self::cacheFile();
        $cached = null;
        if ( is_file( $file ) )
        {
            $cached = include $file;
            if ( !is_array( $cached ) || !isset( $cached['format'] ) || (int)$cached['format'] !== self::FORMAT )
                $cached = null;
        }
        $now = time();
        if ( $cached !== null )
        {
            $age = $now - (int)$cached['generated'];
            $stale = $age >= self::MAX_AGE || ( $age >= self::MIN_AGE && self::activityStamp() > (int)$cached['stamp'] );
            if ( !$stale )
                return self::$data = $cached;
        }
        if ( !is_dir( dirname( $file ) ) )
            eZDir::mkdir( dirname( $file ), false, true );
        $lock = @fopen( $file . '.lock', 'c' );
        $locked = $lock && flock( $lock, LOCK_EX | LOCK_NB );
        if ( !$locked && $cached !== null )
        {
            if ( $lock )
                fclose( $lock );
            return self::$data = $cached;   // another request is rebuilding it
        }
        try
        {
            $data = self::build();
            eZFile::create( basename( $file ), dirname( $file ), '<?php return ' . var_export( $data, true ) . ";\n", true );
            if ( function_exists( 'opcache_invalidate' ) )
                opcache_invalidate( $file, true );
        }
        catch ( Throwable $e )
        {
            eZDebug::writeError( 'digg stats: ' . $e->getMessage(), __METHOD__ );
            $data = $cached !== null ? $cached : self::emptyData();
        }
        if ( $lock )
        {
            if ( $locked )
                flock( $lock, LOCK_UN );
            fclose( $lock );
        }
        return self::$data = $data;
    }

    /** @return int when the figures were built: the cache-block key of every place that shows them */
    public static function version()
    {
        $data = self::data();
        return (int)$data['generated'];
    }

    /** Forget the shared file, so the next request rebuilds it (after a follow change or by hand). */
    public static function expire()
    {
        self::$data = null;
        $file = self::cacheFile();
        if ( is_file( $file ) )
        {
            $cached = include $file;
            if ( is_array( $cached ) )
            {
                $cached['generated'] = 0;
                eZFile::create( basename( $file ), dirname( $file ), '<?php return ' . var_export( $cached, true ) . ";\n", true );
                if ( function_exists( 'opcache_invalidate' ) )
                    opcache_invalidate( $file, true );
            }
        }
    }

    /** @return int the newest vote, story or comment: max( vote version, newest published object ) */
    public static function activityStamp()
    {
        $vote = (int)eZExpiryHandler::getTimestamp( 'digg-vote-version', 0 );
        $rows = eZDB::instance()->arrayQuery( 'SELECT MAX( published ) AS p FROM ezcontentobject' );
        $published = is_array( $rows ) && $rows ? (int)$rows[0]['p'] : 0;
        $follow = (int)eZExpiryHandler::getTimestamp( 'digg-follow-version', 0 );
        return max( $vote, $published, $follow );
    }

    public static function cacheFile()
    {
        return eZSys::cacheDirectory() . '/diggstats/aggregates.php';
    }

    protected static function emptyData()
    {
        return array( 'format' => self::FORMAT, 'generated' => 0, 'stamp' => 0, 'categories' => array(), 'order' => array(),
                      'site' => array( 'stories_today' => 0, 'stories_week' => 0, 'diggs_today' => 0, 'comments_today' => 0,
                                       'active_members_week' => 0, 'hottest' => 0, 'stories' => 0, 'members' => 0 ),
                      'members' => array(), 'stories' => array(),
                      'member_followers' => array(), 'directory' => array(), 'directory_order' => array( 'active' => array(), 'newest' => array(), 'stories' => array(), 'name' => array() ) );
    }

    protected static function setting( $name, $default )
    {
        $ini = eZINI::instance( 'diggstats.ini' );
        return $ini->hasVariable( 'CategoryCards', $name ) ? $ini->variable( 'CategoryCards', $name ) : $default;
    }

    /** The class ids of the given identifiers, as one comma list of integers. */
    protected static function classIDs( array $identifiers )
    {
        $ids = array();
        foreach ( $identifiers as $identifier )
        {
            $id = eZContentClass::classIDByIdentifier( $identifier );
            if ( $id )
                $ids[] = (int)$id;
        }
        return $ids ? implode( ', ', $ids ) : '0';
    }

    /** @var array|null user id => true, see excludedUserIDs() */
    protected static $excluded = null;

    /**
     * The accounts left out of every ranking and member list (owner request 2026-12-10): the anonymous user, the users
     * of diggstats.ini [Rankings] ExcludedUserIDs[] and every user below ExcludedGroupNodeIDs[] (by default admin and
     * the Administrator users group). Read by build() (the members' ranks, a category's most active members, the member
     * directory) and by fetch( 'diggstats', 'top_owners' ) and 'top_owners_summary' (/tools/top-users), so the counts
     * and the ranks are computed without them.
     *
     * @return array user id => true
     */
    public static function excludedUserIDs()
    {
        if ( self::$excluded !== null )
            return self::$excluded;
        $ids = array( (int)eZINI::instance()->variable( 'UserSettings', 'AnonymousUserID' ) => true );
        $ini = eZINI::instance( 'diggstats.ini' );
        if ( $ini->hasVariable( 'Rankings', 'ExcludedUserIDs' ) )
            foreach ( (array)$ini->variable( 'Rankings', 'ExcludedUserIDs' ) as $id )
                if ( (int)$id > 0 )
                    $ids[(int)$id] = true;
        if ( $ini->hasVariable( 'Rankings', 'ExcludedGroupNodeIDs' ) )
        {
            $db = eZDB::instance();
            foreach ( (array)$ini->variable( 'Rankings', 'ExcludedGroupNodeIDs' ) as $nodeID )
            {
                $group = (int)$nodeID > 0 ? eZContentObjectTreeNode::fetch( (int)$nodeID, false, false ) : null;
                if ( !is_array( $group ) || empty( $group['path_string'] ) )
                    continue;
                foreach ( (array)$db->arrayQuery( "SELECT DISTINCT t.contentobject_id
                                                   FROM ezcontentobject_tree t
                                                   JOIN ezuser u ON u.contentobject_id = t.contentobject_id
                                                   WHERE t.path_string LIKE '" . $db->escapeString( $group['path_string'] ) . "%'" ) as $row )
                    $ids[(int)$row['contentobject_id']] = true;
            }
        }
        return self::$excluded = $ids;
    }

    /**
     * Builds every figure from the database.
     */
    public static function build()
    {
        $db = eZDB::instance();
        $now = time();
        $stamp = self::activityStamp();
        $anonymousID = (int)eZINI::instance()->variable( 'UserSettings', 'AnonymousUserID' );
        $excluded = self::excludedUserIDs();
        $rootID = (int)self::setting( 'RootNodeID', 687 );
        $root = eZContentObjectTreeNode::fetch( $rootID );
        $data = self::emptyData();
        $data['generated'] = $now;
        $data['stamp'] = $stamp;
        if ( !$root instanceof eZContentObjectTreeNode )
            return $data;
        $rootPath = $root->attribute( 'path_string' );
        $storyClassIDs = self::classIDs( (array)self::setting( 'StoryClasses', array( 'story', 'youtube_video', 'instagram_video' ) ) );
        $commentClassIDs = self::classIDs( array( (string)self::setting( 'CommentClass', 'comment' ) ) );
        $dayStart = mktime( 0, 0, 0 );
        $week = $now - 7 * self::DAY;
        $twoWeeks = $now - 14 * self::DAY;
        $month = $now - self::SPARK_DAYS * self::DAY;
        $sparkStart = $dayStart - ( self::SPARK_DAYS - 1 ) * self::DAY;

        // the categories, in the editor's order (priority, highest first, as the admin lists them)
        $categories = array();
        $children = eZContentObjectTreeNode::subTreeByNodeID( array( 'Depth' => 1, 'DepthOperator' => 'eq',
                                                                      'SortBy' => array( array( 'priority', false ), array( 'name', true ) ),
                                                                      'ClassFilterType' => 'include',
                                                                      'ClassFilterArray' => array( 'category' ),
                                                                      'IgnoreVisibility' => false ), $rootID );
        $icons = (array)self::setting( 'Icon', array() );
        $defaultIcon = (string)self::setting( 'DefaultIcon', 'news.png' );
        foreach ( (array)$children as $node )
        {
            $nodeID = (int)$node->attribute( 'node_id' );
            $path = trim( (string)$node->attribute( 'path_identification_string' ), '/' );
            $slug = basename( $path );
            $dataMap = $node->dataMap();
            $description = '';
            foreach ( array( 'short_description', 'description' ) as $identifier )
            {
                if ( $description === '' && isset( $dataMap[$identifier] ) && $dataMap[$identifier]->attribute( 'has_content' ) )
                    $description = self::plainText( $dataMap[$identifier] );
            }
            $categories[$nodeID] = array(
                'node_id' => $nodeID, 'object_id' => (int)$node->attribute( 'contentobject_id' ),
                'name' => (string)$node->attribute( 'name' ), 'url' => (string)$node->attribute( 'url_alias' ),
                'slug' => $slug, 'priority' => (int)$node->attribute( 'priority' ), 'description' => $description,
                'icon' => isset( $icons[$slug] ) ? (string)$icons[$slug] : $defaultIcon,
                'accent' => 1 + ( abs( crc32( $slug ) ) % 12 ),
                'stories' => 0, 'stories_week' => 0, 'diggs' => 0, 'comments' => 0, 'followers' => 0,
                'latest' => null, 'top_week' => null, 'previews' => array(),
                'spark_stories' => array_fill( 0, self::SPARK_DAYS, 0 ), 'spark_diggs' => array_fill( 0, self::SPARK_DAYS, 0 ),
                'members_30' => 0, 'avatars' => array(), 'this_week' => 0, 'last_week' => 0, 'trend' => 'quiet',
                'last_activity' => 0, 'feed' => '', 'empty' => true, 'items' => array(), 'item_count' => 0 );
            $data['order'][] = $nodeID;
        }
        $rootDepthParts = count( explode( '/', trim( $rootPath, '/' ) ) );
        $categoryOf = function ( $path ) use ( $rootPath, $rootDepthParts, &$categories )
        {
            if ( strpos( $path, $rootPath ) !== 0 )
                return 0;
            $parts = explode( '/', trim( $path, '/' ) );
            $id = isset( $parts[$rootDepthParts] ) ? (int)$parts[$rootDepthParts] : 0;
            return isset( $categories[$id] ) ? $id : 0;
        };
        $dayIndex = function ( $time ) use ( $sparkStart )
        {
            $i = (int)floor( ( $time - $sparkStart ) / self::DAY );
            return $i >= 0 && $i < self::SPARK_DAYS ? $i : -1;
        };

        // stories: every visible location (a story listed in two categories counts in both, as their pages list it)
        $stories = array();          // object id => hash( owner, published, name, node (main), categories => node id => location node id )
        foreach ( (array)$db->arrayQuery( "SELECT t.node_id, t.main_node_id, t.path_string, o.id, o.owner_id, o.published, o.name
                                           FROM ezcontentobject_tree t JOIN ezcontentobject o ON o.id = t.contentobject_id
                                           WHERE o.contentclass_id IN ( $storyClassIDs ) AND o.status = 1
                                             AND t.is_hidden = 0 AND t.is_invisible = 0" ) as $row )
        {
            $objectID = (int)$row['id'];
            if ( !isset( $stories[$objectID] ) )
                $stories[$objectID] = array( 'owner' => (int)$row['owner_id'], 'published' => (int)$row['published'],
                                             'name' => (string)$row['name'], 'node' => (int)$row['node_id'],
                                             'categories' => array(), 'diggs' => 0, 'diggs_week' => 0, 'comments' => 0 );
            if ( (int)$row['node_id'] === (int)$row['main_node_id'] )
                $stories[$objectID]['node'] = (int)$row['node_id'];
            $categoryID = $categoryOf( $row['path_string'] );
            if ( $categoryID && !isset( $stories[$objectID]['categories'][$categoryID] ) )
                $stories[$objectID]['categories'][$categoryID] = (int)$row['node_id'];
        }

        // diggs (votes whose option is 0), one row per vote
        $active = array();           // category id => user id => true (last 30 days)
        $activeCount = array();      // category id => user id => actions (last 30 days)
        $activity = array();         // category id => array( this week, last week, last time )
        $members = array();
        $member = function ( $userID ) use ( &$members )
        {
            if ( !isset( $members[$userID] ) )
                $members[$userID] = array( 'stories' => 0, 'diggs_given' => 0, 'diggs_received' => 0, 'comments' => 0,
                                           'categories' => array(), 'last_published' => 0, 'last_active' => 0, 'rank' => 0 );
        };
        $siteActiveWeek = array();
        $touch = function ( $categoryID, $userID, $time ) use ( &$active, &$activeCount, &$activity, $month, $week, $twoWeeks, $anonymousID, $excluded )
        {
            if ( !isset( $activity[$categoryID] ) )
                $activity[$categoryID] = array( 0, 0, 0 );
            if ( $time >= $week )
                $activity[$categoryID][0]++;
            elseif ( $time >= $twoWeeks )
                $activity[$categoryID][1]++;
            $activity[$categoryID][2] = max( $activity[$categoryID][2], $time );
            if ( $time >= $month && $userID > 0 && $userID !== $anonymousID && !isset( $excluded[$userID] ) )
            {
                $active[$categoryID][$userID] = true;
                $activeCount[$categoryID][$userID] = ( isset( $activeCount[$categoryID][$userID] ) ? $activeCount[$categoryID][$userID] : 0 ) + 1;
            }
        };
        foreach ( (array)$db->arrayQuery( 'SELECT c.contentobject_id, c.creator_id, c.created
                                           FROM digginfocollection c
                                           WHERE EXISTS ( SELECT 1 FROM digginfocollection_attribute a
                                                          WHERE a.informationcollection_id = c.id AND a.data_int = 0 )' ) as $row )
        {
            $objectID = (int)$row['contentobject_id'];
            $userID = (int)$row['creator_id'];
            $time = (int)$row['created'];
            if ( $userID > 0 && $userID !== $anonymousID )
            {
                $member( $userID );
                $members[$userID]['diggs_given']++;
                $members[$userID]['last_active'] = max( $members[$userID]['last_active'], $time );
                if ( $time >= $week )
                    $siteActiveWeek[$userID] = true;
            }
            if ( $time >= $dayStart )
                $data['site']['diggs_today']++;
            if ( !isset( $stories[$objectID] ) )
                continue;
            $stories[$objectID]['diggs']++;
            if ( $time >= $week )
                $stories[$objectID]['diggs_week']++;
            $owner = $stories[$objectID]['owner'];
            if ( $owner !== $anonymousID )
            {
                $member( $owner );
                $members[$owner]['diggs_received']++;
            }
            $day = $dayIndex( $time );
            foreach ( $stories[$objectID]['categories'] as $categoryID => $locationID )
            {
                $categories[$categoryID]['diggs']++;
                if ( $day >= 0 )
                    $categories[$categoryID]['spark_diggs'][$day]++;
                $touch( $categoryID, $userID, $time );
            }
        }

        // the stories' own figures per category and member
        foreach ( $stories as $objectID => $story )
        {
            $owner = $story['owner'];
            $time = $story['published'];
            if ( $owner !== $anonymousID )
            {
                $member( $owner );
                $members[$owner]['stories']++;
                $members[$owner]['last_published'] = max( $members[$owner]['last_published'], $time );
                $members[$owner]['last_active'] = max( $members[$owner]['last_active'], $time );
                if ( $time >= $week )
                    $siteActiveWeek[$owner] = true;
            }
            if ( $time >= $dayStart )
                $data['site']['stories_today']++;
            if ( $time >= $week )
                $data['site']['stories_week']++;
            $data['site']['stories']++;
            $day = $dayIndex( $time );
            foreach ( $story['categories'] as $categoryID => $locationID )
            {
                $category =& $categories[$categoryID];
                $category['stories']++;
                $category['empty'] = false;
                if ( $time >= $week )
                    $category['stories_week']++;
                if ( $day >= 0 )
                    $category['spark_stories'][$day]++;
                if ( $owner !== $anonymousID )
                    $members[$owner]['categories'][$categoryID] = ( isset( $members[$owner]['categories'][$categoryID] ) ? $members[$owner]['categories'][$categoryID] : 0 ) + 1;
                $touch( $categoryID, $owner, $time );
                unset( $category );
            }
        }

        // comments: counted for their story and the category of their own location
        foreach ( (array)$db->arrayQuery( "SELECT o.owner_id, o.published, t.path_string, p.contentobject_id AS parent_object_id
                                           FROM ezcontentobject o
                                           JOIN ezcontentobject_tree t ON t.contentobject_id = o.id AND t.node_id = t.main_node_id
                                           JOIN ezcontentobject_tree p ON p.node_id = t.parent_node_id
                                           WHERE o.contentclass_id IN ( $commentClassIDs ) AND o.status = 1
                                             AND t.is_hidden = 0 AND t.is_invisible = 0" ) as $row )
        {
            $userID = (int)$row['owner_id'];
            $time = (int)$row['published'];
            $parentID = (int)$row['parent_object_id'];
            if ( isset( $stories[$parentID] ) )
                $stories[$parentID]['comments']++;
            if ( $userID > 0 && $userID !== $anonymousID )
            {
                $member( $userID );
                $members[$userID]['comments']++;
                $members[$userID]['last_active'] = max( $members[$userID]['last_active'], $time );
                if ( $time >= $week )
                    $siteActiveWeek[$userID] = true;
            }
            if ( $time >= $dayStart )
                $data['site']['comments_today']++;
            $categoryID = $categoryOf( $row['path_string'] );
            if ( $categoryID )
            {
                $categories[$categoryID]['comments']++;
                $touch( $categoryID, $userID, $time );
            }
        }

        // followers per category (the follow table may not exist yet)
        if ( class_exists( 'sevenxDiggCloneCategoryFollow' ) )
        {
            foreach ( sevenxDiggCloneCategoryFollow::countsByNode() as $nodeID => $count )
            {
                if ( isset( $categories[$nodeID] ) )
                    $categories[$nodeID]['followers'] = (int)$count;
            }
        }

        // every item of each category, any class, newest first (owner request 2026-12-10: /c lists a category's items
        // under it and its filter searches them): one query over the categories' direct children that are visible
        if ( $categories )
        {
            foreach ( (array)$db->arrayQuery( 'SELECT t.node_id, t.parent_node_id, t.path_identification_string, o.name, o.published
                                               FROM ezcontentobject_tree t JOIN ezcontentobject o ON o.id = t.contentobject_id
                                               WHERE t.parent_node_id IN ( ' . implode( ', ', array_map( 'intval', array_keys( $categories ) ) ) . ' )
                                                 AND o.status = 1 AND t.is_hidden = 0 AND t.is_invisible = 0
                                               ORDER BY o.published DESC, t.node_id DESC' ) as $row )
            {
                $categoryID = (int)$row['parent_node_id'];
                $categories[$categoryID]['items'][] = array( 'name' => (string)$row['name'], 'published' => (int)$row['published'],
                                                             'url' => (string)$row['path_identification_string'] );
            }
            foreach ( $categories as $categoryID => $category )
                $categories[$categoryID]['item_count'] = isset( $category['items'] ) ? count( $category['items'] ) : 0;
        }

        // latest stories, top story of the week and the three previews per category
        $byCategory = array();
        foreach ( $stories as $objectID => $story )
            foreach ( $story['categories'] as $categoryID => $locationID )
                $byCategory[$categoryID][] = array( $story['published'], $objectID, $locationID );
        $wantNodes = array();
        $picks = array();
        foreach ( $byCategory as $categoryID => $list )
        {
            usort( $list, function ( $a, $b ) { return $b[0] <=> $a[0] ?: $b[1] <=> $a[1]; } );
            $picks[$categoryID]['previews'] = array_slice( $list, 0, 3 );
            $top = null;
            foreach ( $list as $item )
            {
                if ( $item[0] < $week )
                    break;
                $score = $stories[$item[1]]['diggs'];
                if ( $top === null || $score > $top[3] )
                    $top = array( $item[0], $item[1], $item[2], $score );
            }
            $picks[$categoryID]['top'] = $top;
            foreach ( $picks[$categoryID]['previews'] as $item )
                $wantNodes[$item[2]] = true;
            if ( $top )
                $wantNodes[$top[2]] = true;
        }
        $urls = self::nodeURLs( array_keys( $wantNodes ) );
        $storyItem = function ( $item ) use ( &$stories, $urls )
        {
            $story = $stories[$item[1]];
            return array( 'object_id' => (int)$item[1], 'node_id' => (int)$item[2], 'name' => $story['name'],
                          'url' => isset( $urls[$item[2]] ) ? $urls[$item[2]] : 'content/view/full/' . (int)$item[2],
                          'published' => $story['published'], 'diggs' => $story['diggs'], 'comments' => $story['comments'] );
        };
        foreach ( $picks as $categoryID => $pick )
        {
            foreach ( $pick['previews'] as $item )
                $categories[$categoryID]['previews'][] = $storyItem( $item );
            $categories[$categoryID]['latest'] = $categories[$categoryID]['previews'] ? $categories[$categoryID]['previews'][0] : null;
            $categories[$categoryID]['top_week'] = $pick['top'] ? $storyItem( $pick['top'] ) : null;
        }

        // members ranked by stories (as /tools/top-users), with their main nodes for names, links and avatars
        $ranking = array();
        foreach ( $members as $userID => $figures )
            if ( $figures['stories'] > 0 && !isset( $excluded[$userID] ) )
                $ranking[] = array( $figures['stories'], $figures['last_published'], $userID );
        usort( $ranking, function ( $a, $b ) { return $b[0] <=> $a[0] ?: ( $b[1] <=> $a[1] ?: $a[2] <=> $b[2] ); } );
        foreach ( $ranking as $i => $item )
            $members[$item[2]]['rank'] = $i + 1;
        foreach ( $members as $userID => $figures )
        {
            arsort( $members[$userID]['categories'] );
            $members[$userID]['categories'] = array_slice( $members[$userID]['categories'], 0, 3, true );
            unset( $members[$userID]['last_published'] );
        }

        // active members and avatars, trend and last activity per category
        $avatarIDs = array();
        foreach ( $categories as $categoryID => $category )
        {
            $categories[$categoryID]['members_30'] = isset( $active[$categoryID] ) ? count( $active[$categoryID] ) : 0;
            if ( isset( $activeCount[$categoryID] ) )
            {
                arsort( $activeCount[$categoryID] );
                $categories[$categoryID]['avatars'] = array_slice( array_keys( $activeCount[$categoryID] ), 0, 4 );
                foreach ( $categories[$categoryID]['avatars'] as $userID )
                    $avatarIDs[$userID] = true;
            }
            list( $thisWeek, $lastWeek, $last ) = isset( $activity[$categoryID] ) ? $activity[$categoryID] : array( 0, 0, 0 );
            $categories[$categoryID]['this_week'] = $thisWeek;
            $categories[$categoryID]['last_week'] = $lastWeek;
            $categories[$categoryID]['last_activity'] = $last;
            // stories, diggs and comments of the last 7 days against the 7 before: busy or doubling is hot,
            // growing is rising, the rest is quiet
            if ( $thisWeek >= 20 || ( $thisWeek >= 5 && $thisWeek >= 2 * max( 1, $lastWeek ) ) )
                $categories[$categoryID]['trend'] = 'hot';
            elseif ( $thisWeek > 0 && $thisWeek > $lastWeek )
                $categories[$categoryID]['trend'] = 'rising';
            else
                $categories[$categoryID]['trend'] = 'quiet';
            $categories[$categoryID]['spark'] = self::sparkline( $categories[$categoryID]['spark_stories'], $categories[$categoryID]['spark_diggs'] );
        }
        $people = self::people( array_keys( $avatarIDs ) );
        foreach ( $categories as $categoryID => $category )
        {
            $list = array();
            foreach ( $category['avatars'] as $userID )
                if ( isset( $people[$userID] ) )
                    $list[] = $people[$userID];
            $categories[$categoryID]['avatars'] = $list;
        }

        // feeds: the ATOM/RSS export of each category
        if ( $categories )
        {
            foreach ( (array)$db->arrayQuery( 'SELECT i.source_node_id, MIN( e.access_url ) AS access_url
                                               FROM ezrss_export e JOIN ezrss_export_item i ON i.rssexport_id = e.id AND i.status = e.status
                                               WHERE e.status = 1 AND e.active = 1
                                                 AND i.source_node_id IN ( ' . implode( ', ', array_keys( $categories ) ) . ' )
                                               GROUP BY i.source_node_id' ) as $row )
            {
                if ( isset( $categories[(int)$row['source_node_id']] ) && $row['access_url'] !== '' )
                    $categories[(int)$row['source_node_id']]['feed'] = 'rss/feed/' . $row['access_url'];
            }
        }

        // site figures
        $hottest = 0;
        $best = 0;
        foreach ( $categories as $categoryID => $category )
        {
            if ( $category['this_week'] > $best )
            {
                $best = $category['this_week'];
                $hottest = $categoryID;
            }
        }
        $data['site']['hottest'] = $hottest;
        $data['site']['active_members_week'] = count( $siteActiveWeek );
        $data['site']['members'] = count( $ranking );

        foreach ( $categories as $categoryID => $category )
            unset( $categories[$categoryID]['spark_stories'], $categories[$categoryID]['spark_diggs'] );
        $data['categories'] = $categories;
        $data['members'] = $members;
        list( $data['directory'], $data['directory_order'] ) = self::directory( $members );
        // followers per member (the follow table may not exist yet)
        if ( class_exists( 'sevenxDiggCloneMemberFollow' ) )
        {
            try { $data['member_followers'] = sevenxDiggCloneMemberFollow::countsByMember(); }
            catch ( Throwable $e ) { $data['member_followers'] = array(); }
        }
        foreach ( $stories as $objectID => $story )
            $data['stories'][$objectID] = array( 'comments' => $story['comments'], 'diggs' => $story['diggs'] );
        return $data;
    }

    /**
     * The member directory of /users/members (owner request 2026-12-10): every enabled, visible member below the
     * members group (diggstats.ini [Members] RootNodeID, UserClass) in one query, with the public facts only (name,
     * member since, profile address; never the e-mail or the login), and the member ids in each of the page's sort
     * orders, so a page of the directory is a slice of a list and never a query per card.
     *
     * @param array $members user id => figures, as built above (stories, diggs_given, comments, last_active)
     * @return array( user id => hash( name, since, url ), sort => user ids )
     */
    protected static function directory( array $members )
    {
        $db = eZDB::instance();
        $ini = eZINI::instance( 'diggstats.ini' );
        $rootID = $ini->hasVariable( 'Members', 'RootNodeID' ) ? (int)$ini->variable( 'Members', 'RootNodeID' ) : 12;
        $classIDs = self::classIDs( array( $ini->hasVariable( 'Members', 'UserClass' ) ? (string)$ini->variable( 'Members', 'UserClass' ) : 'user' ) );
        $root = eZContentObjectTreeNode::fetch( $rootID, false, false );
        $directory = array();
        $order = array( 'active' => array(), 'newest' => array(), 'stories' => array(), 'name' => array() );
        if ( !is_array( $root ) || empty( $root['path_string'] ) )
            return array( $directory, $order );
        $prefix = '';
        $siteINI = eZINI::instance();
        if ( $siteINI->hasVariable( 'SiteAccessSettings', 'PathPrefix' ) && $siteINI->variable( 'SiteAccessSettings', 'PathPrefix' ) !== '' )
            $prefix = trim( (string)$siteINI->variable( 'SiteAccessSettings', 'PathPrefix' ), '/' ) . '/';
        $excluded = self::excludedUserIDs();
        foreach ( (array)$db->arrayQuery( "SELECT o.id, o.name, o.published, t.node_id, t.path_identification_string
                                           FROM ezcontentobject o
                                           JOIN ezcontentobject_tree t ON t.contentobject_id = o.id AND t.node_id = t.main_node_id
                                           LEFT JOIN ezuser_setting s ON s.user_id = o.id
                                           WHERE o.contentclass_id IN ( $classIDs ) AND o.status = 1
                                             AND t.path_string LIKE '" . $db->escapeString( $root['path_string'] ) . "%'
                                             AND t.is_hidden = 0 AND t.is_invisible = 0
                                             AND ( s.is_enabled IS NULL OR s.is_enabled = 1 )" ) as $row )
        {
            $url = (string)$row['path_identification_string'];
            if ( $prefix !== '' && stripos( $url, $prefix ) === 0 )
                $url = substr( $url, strlen( $prefix ) );
            $name = trim( (string)$row['name'] );
            // a name that is an e-mail address is never shown or searched (public profile facts only)
            if ( $name === '' || strpos( $name, '@' ) !== false )
            {
                $name = 'Member ' . (int)$row['id'];
                $url = 'content/view/full/' . (int)$row['node_id'];
            }
            if ( isset( $excluded[(int)$row['id']] ) )
                continue;   // an excluded account (diggstats.ini [Rankings]) is not listed
            $directory[(int)$row['id']] = array( 'name' => $name, 'since' => (int)$row['published'], 'url' => $url );
        }
        $figure = function ( $userID, $key ) use ( $members )
        {
            return isset( $members[$userID][$key] ) ? (int)$members[$userID][$key] : 0;
        };
        $rows = array();
        foreach ( $directory as $userID => $entry )
        {
            $rows[] = array( 'id' => $userID, 'since' => $entry['since'], 'lc' => mb_strtolower( $entry['name'] ),
                             'actions' => $figure( $userID, 'stories' ) + $figure( $userID, 'comments' ) + $figure( $userID, 'diggs_given' ),
                             'stories' => $figure( $userID, 'stories' ), 'last' => $figure( $userID, 'last_active' ) );
        }
        $sorts = array(
            'active' => function ( $a, $b ) { return $b['actions'] <=> $a['actions'] ?: ( $b['last'] <=> $a['last'] ?: $b['since'] <=> $a['since'] ); },
            'newest' => function ( $a, $b ) { return $b['since'] <=> $a['since'] ?: $b['id'] <=> $a['id']; },
            'stories' => function ( $a, $b ) { return $b['stories'] <=> $a['stories'] ?: ( $b['last'] <=> $a['last'] ?: strnatcmp( $a['lc'], $b['lc'] ) ); },
            'name' => function ( $a, $b ) { return strnatcmp( $a['lc'], $b['lc'] ) ?: $a['id'] <=> $b['id']; } );
        foreach ( $sorts as $sort => $compare )
        {
            usort( $rows, $compare );
            $order[$sort] = array_map( function ( $row ) { return $row['id']; }, $rows );
        }
        return array( $directory, $order );
    }

    /**
     * Avatars of one page of members: their main nodes in one query and their attributes in one more
     * (eZContentObject::fillNodeListAttributes), the 'small' alias of the image attribute when there is one.
     *
     * @return array user id => image url ('' without a picture)
     */
    public static function avatars( array $userIDs )
    {
        $images = array();
        if ( !$userIDs )
            return $images;
        $nodes = (array)eZContentObjectTreeNode::findMainNodeArray( array_values( $userIDs ), true );
        if ( $nodes )
            eZContentObject::fillNodeListAttributes( $nodes );
        foreach ( $nodes as $node )
        {
            $userID = (int)$node->attribute( 'contentobject_id' );
            $images[$userID] = '';
            $dataMap = $node->dataMap();
            if ( isset( $dataMap['image'] ) && $dataMap['image']->attribute( 'has_content' ) )
            {
                $alias = $dataMap['image']->content()->imageAlias( 'small' );
                if ( is_array( $alias ) && !empty( $alias['url'] ) )
                    $images[$userID] = (string)$alias['url'];
            }
        }
        eZContentObject::clearCache( array_values( $userIDs ) );
        return $images;
    }

    /** @return array node id => url alias */
    protected static function nodeURLs( array $nodeIDs )
    {
        $urls = array();
        foreach ( array_chunk( $nodeIDs, 200 ) as $chunk )
        {
            $nodes = eZContentObjectTreeNode::fetch( $chunk, false, false );
            if ( isset( $nodes['node_id'] ) )
                $nodes = array( $nodes );
            foreach ( (array)$nodes as $row )
                $urls[(int)$row['node_id']] = (string)$row['path_identification_string'];
        }
        return $urls;
    }

    /** @return array user id => hash( id, name, url, image ) from the users' main nodes (no e-mail, no login) */
    protected static function people( array $userIDs )
    {
        $people = array();
        if ( !$userIDs )
            return $people;
        foreach ( (array)eZContentObjectTreeNode::findMainNodeArray( $userIDs, true ) as $node )
        {
            $userID = (int)$node->attribute( 'contentobject_id' );
            $name = trim( (string)$node->attribute( 'name' ) );
            $image = '';
            $dataMap = $node->dataMap();
            if ( isset( $dataMap['image'] ) && $dataMap['image']->attribute( 'has_content' ) )
            {
                $alias = $dataMap['image']->content()->imageAlias( 'small' );
                if ( is_array( $alias ) && !empty( $alias['url'] ) )
                    $image = (string)$alias['url'];
            }
            $people[$userID] = array( 'id' => $userID, 'name' => $name, 'url' => (string)$node->attribute( 'url_alias' ),
                                      'image' => $image, 'initial' => mb_strtoupper( mb_substr( $name !== '' ? $name : '?', 0, 1 ) ),
                                      'tone' => 1 + ( $userID % 6 ) );
            eZContentObject::clearCache( array( $userID ) );
        }
        return $people;
    }

    /** Plain text of a rich text attribute, at most 180 characters. */
    protected static function plainText( eZContentObjectAttribute $attribute )
    {
        $text = '';
        $content = $attribute->content();
        if ( is_object( $content ) && $content->hasAttribute( 'output' ) )
            $text = (string)$content->attribute( 'output' )->attribute( 'output_text' );
        else
            $text = (string)$attribute->toString();
        $text = trim( preg_replace( '/\s+/u', ' ', html_entity_decode( strip_tags( $text ), ENT_QUOTES | ENT_HTML5, 'UTF-8' ) ) );
        if ( mb_strlen( $text ) > 180 )
            $text = rtrim( mb_substr( $text, 0, 177 ) ) . '...';
        return $text;
    }

    /**
     * The 30-day sparkline as SVG geometry (viewBox 0 0 120 32): stories as bars, diggs as a line, each scaled to its
     * own highest day; the template draws it with classes only.
     *
     * @return array( bars => path d, line => polyline points, stories => n, diggs => n )
     */
    public static function sparkline( array $stories, array $diggs )
    {
        $width = 120;
        $height = 32;
        $step = $width / self::SPARK_DAYS;
        $maxStories = max( 1, max( $stories ) );
        $maxDiggs = max( 1, max( $diggs ) );
        $bars = '';
        $points = array();
        foreach ( $stories as $i => $n )
        {
            if ( $n > 0 )
            {
                $h = max( 2, round( ( $height - 4 ) * $n / $maxStories, 1 ) );
                $bars .= sprintf( 'M%s %sh%sv%sh-%sz', round( $i * $step + 0.5, 1 ), $height, round( $step - 1, 1 ), -$h, round( $step - 1, 1 ) );
            }
            $points[] = round( $i * $step + $step / 2, 1 ) . ',' . round( $height - 2 - ( $height - 6 ) * $diggs[$i] / $maxDiggs, 1 );
        }
        return array( 'bars' => $bars, 'line' => implode( ' ', $points ),
                      'stories' => array_sum( $stories ), 'diggs' => array_sum( $diggs ) );
    }
}

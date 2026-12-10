<?php
/**
 * File containing the sevenxDiggCloneStatsFunctionCollection class.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * Template fetch functions of the module diggstats over sevenxDiggCloneStats (owner request 2026-12-09). All of them
 * read the one shared set of figures; none queries per card or per story.
 *
 *   fetch( 'diggstats', 'version' )                                   cache-block key: when the figures were built
 *   fetch( 'diggstats', 'category_cards' )                            the categories of /c: active ones in the editor's
 *                                                                     order, then the empty ones in the same order
 *   fetch( 'diggstats', 'category', hash( 'node_id', 698 ) )          one category's figures, false when unknown
 *   fetch( 'diggstats', 'site' )                                      site figures with the hottest category
 *   fetch( 'diggstats', 'member', hash( 'user_id', 14 ) )             a member's figures, top categories as hashes
 *   fetch( 'diggstats', 'story', hash( 'object_id', 1, 'owner_id', 14 ) )  comments, diggs, the submitter's rank
 *   fetch( 'diggstats', 'followed', hash( 'user_id', 14 ) )           category node ids the member follows
 *   fetch( 'diggstats', 'members', hash( 'sort', 'active', 'filter', 'ann', 'offset', 0, 'limit', 30 ) )
 *                                                                     one page of the member directory (/users/members)
 *   fetch( 'diggstats', 'followed_members', hash( 'user_id', 14 ) )   member cards of the people the member follows
 */
class sevenxDiggCloneStatsFunctionCollection
{
    public static function fetchVersion()
    {
        return array( 'result' => sevenxDiggCloneStats::version() );
    }

    public static function fetchCategoryCards()
    {
        $data = sevenxDiggCloneStats::data();
        $active = array();
        $empty = array();
        foreach ( $data['order'] as $nodeID )
        {
            if ( !isset( $data['categories'][$nodeID] ) )
                continue;
            $category = $data['categories'][$nodeID];
            if ( $category['empty'] )
                $empty[] = $category;
            else
                $active[] = $category;
        }
        return array( 'result' => array_merge( $active, $empty ) );
    }

    public static function fetchCategory( $nodeID )
    {
        $data = sevenxDiggCloneStats::data();
        $nodeID = (int)$nodeID;
        return array( 'result' => isset( $data['categories'][$nodeID] ) ? $data['categories'][$nodeID] : false );
    }

    public static function fetchSite()
    {
        $data = sevenxDiggCloneStats::data();
        $site = $data['site'];
        $site['hottest_category'] = $site['hottest'] && isset( $data['categories'][$site['hottest']] ) ? $data['categories'][$site['hottest']] : false;
        $site['generated'] = (int)$data['generated'];
        return array( 'result' => $site );
    }

    public static function fetchMember( $userID )
    {
        $data = sevenxDiggCloneStats::data();
        $userID = (int)$userID;
        $member = isset( $data['members'][$userID] ) ? $data['members'][$userID]
                : array( 'stories' => 0, 'diggs_given' => 0, 'diggs_received' => 0, 'comments' => 0, 'categories' => array(), 'rank' => 0 );
        $top = array();
        foreach ( $member['categories'] as $nodeID => $count )
        {
            if ( isset( $data['categories'][$nodeID] ) )
            {
                $category = $data['categories'][$nodeID];
                $top[] = array( 'node_id' => (int)$nodeID, 'name' => $category['name'], 'url' => $category['url'],
                                'icon' => $category['icon'], 'accent' => $category['accent'], 'count' => (int)$count );
            }
        }
        $member['categories'] = $top;
        $member['followers'] = isset( $data['member_followers'][$userID] ) ? (int)$data['member_followers'][$userID] : 0;
        $member['ranked'] = count( array_filter( $data['members'], function ( $m ) { return $m['rank'] > 0; } ) );
        return array( 'result' => $member );
    }

    public static function fetchStory( $objectID, $ownerID = 0 )
    {
        $data = sevenxDiggCloneStats::data();
        $objectID = (int)$objectID;
        $ownerID = (int)$ownerID;
        $story = isset( $data['stories'][$objectID] ) ? $data['stories'][$objectID] : array( 'comments' => 0, 'diggs' => 0 );
        $story['owner_rank'] = $ownerID && isset( $data['members'][$ownerID] ) ? (int)$data['members'][$ownerID]['rank'] : 0;
        return array( 'result' => $story );
    }

    /** The sort orders of the member directory, the first is the default. */
    public static function memberSorts()
    {
        return array( 'active', 'newest', 'stories', 'name' );
    }

    /**
     * The words of a member filter: lower case letters and digits, at most 4 words and 40 characters; anything
     * else separates words. The same rule makes the filter's address (words joined by "-").
     */
    public static function memberFilterWords( $filter )
    {
        $filter = mb_substr( mb_strtolower( trim( (string)$filter ) ), 0, 40 );
        $words = preg_split( '/[^\p{L}\p{N}]+/u', $filter, -1, PREG_SPLIT_NO_EMPTY );
        return array_slice( is_array( $words ) ? $words : array(), 0, 4 );
    }

    /**
     * One page of the member directory (owner request 2026-12-10, /users/members): the members in the chosen order,
     * those whose name holds every word of the filter, with their figures, top categories and avatar. Reads the shared
     * figures (sevenxDiggCloneStats::data()); the only queries are the avatars of the page's members (two queries for
     * the whole page).
     *
     * @return array( total => matching members, all => every member, offset, limit, sort, filter (address form),
     *                words, items => list of hash( id, name, url, since, last_active, stories, diggs_given,
     *                diggs_received, comments, rank, categories, image, initial, tone ) )
     */
    public static function fetchMembers( $sort = 'active', $filter = '', $offset = 0, $limit = 30 )
    {
        $data = sevenxDiggCloneStats::data();
        $sort = in_array( $sort, self::memberSorts(), true ) ? $sort : 'active';
        $limit = max( 1, min( 60, (int)$limit ) );
        $offset = max( 0, (int)$offset );
        $words = self::memberFilterWords( $filter );
        $directory = isset( $data['directory'] ) ? $data['directory'] : array();
        $ids = isset( $data['directory_order'][$sort] ) ? $data['directory_order'][$sort] : array();
        if ( $words )
        {
            $ids = array_values( array_filter( $ids, function ( $id ) use ( $directory, $words )
            {
                if ( !isset( $directory[$id] ) )
                    return false;
                $name = mb_strtolower( $directory[$id]['name'] );
                foreach ( $words as $word )
                {
                    if ( mb_strpos( $name, $word ) === false )
                        return false;
                }
                return true;
            } ) );
        }
        $total = count( $ids );
        $items = self::memberItems( array_slice( $ids, $offset, $limit ), $data );
        return array( 'result' => array( 'total' => $total, 'all' => count( $directory ), 'offset' => $offset, 'limit' => $limit,
                                         'sort' => $sort, 'filter' => implode( '-', $words ), 'words' => implode( ' ', $words ),
                                         'items' => $items ) );
    }

    /**
     * The cards of some members, in the given order: public facts from the directory, figures, top categories,
     * followers and avatar (two queries for all of them together).
     */
    public static function memberItems( array $page, array $data = null )
    {
        if ( $data === null )
            $data = sevenxDiggCloneStats::data();
        $directory = isset( $data['directory'] ) ? $data['directory'] : array();
        $page = array_values( array_filter( array_map( 'intval', $page ), function ( $id ) use ( $directory ) { return isset( $directory[$id] ); } ) );
        $images = sevenxDiggCloneStats::avatars( $page );
        $empty = array( 'stories' => 0, 'diggs_given' => 0, 'diggs_received' => 0, 'comments' => 0, 'categories' => array(),
                        'rank' => 0, 'last_active' => 0 );
        $items = array();
        foreach ( $page as $id )
        {
            if ( !isset( $directory[$id] ) )
                continue;
            $entry = $directory[$id];
            $m = isset( $data['members'][$id] ) ? $data['members'][$id] + $empty : $empty;
            $top = array();
            foreach ( $m['categories'] as $nodeID => $count )
            {
                if ( isset( $data['categories'][$nodeID] ) )
                {
                    $category = $data['categories'][$nodeID];
                    $top[] = array( 'node_id' => (int)$nodeID, 'name' => $category['name'], 'url' => $category['url'],
                                    'icon' => $category['icon'], 'accent' => $category['accent'], 'count' => (int)$count );
                }
            }
            $items[] = array( 'id' => (int)$id, 'name' => $entry['name'], 'url' => $entry['url'], 'since' => $entry['since'],
                              'last_active' => (int)$m['last_active'], 'stories' => (int)$m['stories'],
                              'diggs_given' => (int)$m['diggs_given'], 'diggs_received' => (int)$m['diggs_received'],
                              'comments' => (int)$m['comments'], 'rank' => (int)$m['rank'], 'categories' => $top,
                              'image' => isset( $images[$id] ) ? $images[$id] : '',
                              'initial' => mb_strtoupper( mb_substr( $entry['name'], 0, 1 ) ), 'tone' => 1 + ( $id % 6 ),
                              'followers' => isset( $data['member_followers'][$id] ) ? (int)$data['member_followers'][$id] : 0 );
        }
        return $items;
    }

    /** The cards of the members the given member follows, newest follow first ("People I follow"). */
    public static function fetchFollowedMembers( $userID )
    {
        if ( !class_exists( 'sevenxDiggCloneMemberFollow' ) || (int)$userID <= 0 )
            return array( 'result' => array() );
        return array( 'result' => self::memberItems( sevenxDiggCloneMemberFollow::memberIDs( (int)$userID ) ) );
    }

    public static function fetchFollowed( $userID )
    {
        if ( !class_exists( 'sevenxDiggCloneCategoryFollow' ) || (int)$userID <= 0 )
            return array( 'result' => array() );
        $ids = sevenxDiggCloneCategoryFollow::nodeIDs( (int)$userID );
        sort( $ids );
        return array( 'result' => $ids );
    }
}

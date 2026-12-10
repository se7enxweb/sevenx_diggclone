<?php
/**
 * spy/feed/<bucket> (owner request 2026-12-09): the live updates of digg spy as JSON, the same for every reader.
 *
 * The bucket (the page's script asks for floor( now / 5 s )) only makes the address change every 5 seconds, so all
 * readers polling in the same 5 seconds ask for the same address and LiteSpeed answers all but the first from its
 * cache (public, max-age 5, tag diggspy). On a miss the version check costs no query (an expiry timestamp raised by
 * every vote), If-None-Match on the version answers 304, and the entries come from the shared file that is rebuilt
 * only after a vote (sevenxDiggCloneSpyFeed, spyfeed.php). The session is not touched; nothing in the answer belongs
 * to the reader.
 *
 * Answer: { "version": int, "total": int, "entries": [ { "key": "<vote id>-<time>", "id": int, "time": int,
 *           "card": "<li ...>" }, ... newest first, 20 at most ] }
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

require_once __DIR__ . '/spyfeed.php';

$feedLimit = 20;
$feedMaxAge = 5;

$version = sevenxDiggCloneSpyFeed::version();
$etag = '"diggspy-' . $version . '"';

header_remove( 'Pragma' );
header_remove( 'Expires' );
header_remove( 'Set-Cookie' );
header( 'Content-Type: application/json; charset=utf-8', true );
header( 'X-Content-Type-Options: nosniff', true );

// Only a good answer may be kept by LiteSpeed or the browser: a failed build answers 503 JSON that nobody caches,
// or one bad answer would be served to every reader of that 5 s bucket.
if ( !function_exists( 'diggSpyFeedPublicHeaders' ) ) { function diggSpyFeedPublicHeaders( $etag, $version, $maxAge )
{
    header( 'Cache-Control: public, max-age=' . $maxAge . ', stale-while-revalidate=10', true );
    header( 'X-LiteSpeed-Cache-Control: public,max-age=' . $maxAge, true );
    header( 'X-LiteSpeed-Tag: diggspy', true );
    header( 'ETag: ' . $etag, true );
    header( 'Last-Modified: ' . gmdate( 'D, d M Y H:i:s', max( 1, $version ) ) . ' GMT', true );
} }

$ifNoneMatch = isset( $_SERVER['HTTP_IF_NONE_MATCH'] ) ? trim( (string)$_SERVER['HTTP_IF_NONE_MATCH'] ) : '';
if ( $version > 0 && $ifNoneMatch !== '' && ( $ifNoneMatch === $etag || $ifNoneMatch === 'W/' . $etag ) )
{
    diggSpyFeedPublicHeaders( $etag, $version, $feedMaxAge );
    header( $_SERVER['SERVER_PROTOCOL'] . ' 304 Not Modified', true, 304 );
    eZExecution::cleanExit();
}

$json = false;
try
{
    $bufferLevel = ob_get_level();
    ob_start();
    $newest = sevenxDiggCloneSpyFeed::newest();
    ob_end_clean();   // anything a template or a notice printed must not spoil the JSON
    if ( is_array( $newest ) && isset( $newest['entries'] ) && is_array( $newest['entries'] ) )
    {
        $json = json_encode( array( 'version' => (int)$newest['version'],
                                    'total' => (int)$newest['total'],
                                    'entries' => array_slice( $newest['entries'], 0, $feedLimit ) ),
                             JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE );
    }
}
catch ( Throwable $e )
{
    while ( isset( $bufferLevel ) && ob_get_level() > $bufferLevel )
        ob_end_clean();
    eZDebug::writeError( 'digg spy feed: ' . $e->getMessage(), 'spy/feed' );
    $json = false;
}

if ( !is_string( $json ) || $json === '' )
{
    header( 'Cache-Control: no-store', true );
    header( 'X-LiteSpeed-Cache-Control: no-cache', true );
    header( $_SERVER['SERVER_PROTOCOL'] . ' 503 Service Unavailable', true, 503 );
    header( 'Retry-After: 10', true );
    echo '{"error":"unavailable","entries":[]}';
    eZExecution::cleanExit();
}

diggSpyFeedPublicHeaders( $etag, $version, $feedMaxAge );
echo $json;
eZExecution::cleanExit();

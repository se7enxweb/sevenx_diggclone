<?php
/**
 * diggcat/opml (owner request 2026-12-09): an OPML 2.0 list of the Atom feeds of all categories of /c, in the order
 * of /c, for feed readers. The same for every reader; cached by LiteSpeed and the browser for 10 minutes.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */
$data = sevenxDiggCloneStats::data();
$base = 'https://' . eZSys::hostname();
$xml = new DOMDocument( '1.0', 'UTF-8' );
$xml->formatOutput = true;
$opml = $xml->appendChild( $xml->createElement( 'opml' ) );
$opml->setAttribute( 'version', '2.0' );
$head = $opml->appendChild( $xml->createElement( 'head' ) );
$head->appendChild( $xml->createElement( 'title' ) )->appendChild( $xml->createTextNode( 'digg.one categories' ) );
$head->appendChild( $xml->createElement( 'dateCreated' ) )->appendChild( $xml->createTextNode( gmdate( DATE_RFC2822, max( 1, (int)$data['generated'] ) ) ) );
$head->appendChild( $xml->createElement( 'docs' ) )->appendChild( $xml->createTextNode( 'http://opml.org/spec2.opml' ) );
$body = $opml->appendChild( $xml->createElement( 'body' ) );
$group = $body->appendChild( $xml->createElement( 'outline' ) );
$group->setAttribute( 'text', 'digg.one' );
$group->setAttribute( 'title', 'digg.one' );
foreach ( $data['order'] as $nodeID )
{
    $category = isset( $data['categories'][$nodeID] ) ? $data['categories'][$nodeID] : null;
    if ( !$category || $category['feed'] === '' )
        continue;
    $outline = $group->appendChild( $xml->createElement( 'outline' ) );
    $outline->setAttribute( 'type', 'rss' );
    $outline->setAttribute( 'text', $category['name'] );
    $outline->setAttribute( 'title', 'digg.one: ' . $category['name'] );
    if ( $category['description'] !== '' )
        $outline->setAttribute( 'description', $category['description'] );
    $outline->setAttribute( 'xmlUrl', $base . '/' . $category['feed'] );
    $outline->setAttribute( 'htmlUrl', $base . '/' . $category['url'] );
}
header_remove( 'Pragma' );
header_remove( 'Expires' );
header_remove( 'Set-Cookie' );
header( 'Content-Type: text/x-opml; charset=utf-8', true );
header( 'Content-Disposition: inline; filename="digg-one-categories.opml"', true );
header( 'Cache-Control: public, max-age=600', true );
header( 'X-LiteSpeed-Cache-Control: public,max-age=600', true );
header( 'X-Content-Type-Options: nosniff', true );
echo $xml->saveXML();
eZExecution::cleanExit();

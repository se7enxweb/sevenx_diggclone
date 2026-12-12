#!/usr/bin/env php
<?php
/**
 * File containing the llms.txt generator of sevenx_diggclone.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license https://www.gnu.org/licenses/gpl-2.0.txt GNU General Public License v2 (or any later version)
 * @package sevenx_diggclone
 */

/*
 * Builds an llms.txt file (https://llmstxt.org) from a Markdown template in doc/llms/, filling in the parts that
 * change from the sites' public pages and Packagist, then checks the result before it is written.
 *
 *   php extension/sevenx_diggclone/bin/php/llmstxt.php --template=extension/sevenx_diggclone/doc/llms/digg.one.md \
 *       --output=llms/digg.one.txt
 *   php extension/sevenx_diggclone/bin/php/llmstxt.php --check=llms/digg.one.txt
 *   php extension/sevenx_diggclone/bin/php/llmstxt.php --list
 *
 * The script needs neither the kernel nor a database: everything it reads is public (a site's category page, the
 * Packagist metadata of a package), so it can build the file of any diggClone site from anywhere.
 *
 * Placeholders in a template:
 *
 *   {{date}}                          today's date, YYYY-MM-DD (or --date)
 *   {{packagist:vendor/name}}         the newest stable version of a package on Packagist, without a "v"
 *   {{categories:https://host/c}}     the categories of a site's category page, one Markdown link per line
 *   {{category-count:https://host/c}} how many categories that page lists
 *
 * A placeholder that cannot be filled stops the run: nothing is written. So does a failed check:
 *
 *   - the llms.txt shape: an H1 title on the first line, then a blockquote summary;
 *   - every link is absolute (https://...);
 *   - none of the words the published files must not carry (an internal host or path, an IP address, a
 *     forbidden site, the old product name where it is not "formerly ...", except inside an address);
 *   - the file is not smaller than --min-words.
 *
 * Exit code 0 and PASS when the file was written (or checked), 1 and FAIL otherwise.
 */

if ( PHP_SAPI !== 'cli' )
{
    exit( 1 );
}

$options = getopt( '', array( 'template:', 'output:', 'check:', 'date:', 'min-words:', 'list', 'help' ) );
$templateDir = dirname( __DIR__, 2 ) . '/doc/llms';

if ( isset( $options['help'] ) || ( !isset( $options['template'] ) && !isset( $options['check'] ) && !isset( $options['list'] ) ) )
{
    fwrite( STDOUT, "Usage: llmstxt.php --template=<doc/llms/<host>.md> --output=<file>|- [--date=YYYY-MM-DD] [--min-words=N]\n"
        . "       llmstxt.php --check=<file> [--min-words=N]\n"
        . "       llmstxt.php --list\n" );
    exit( isset( $options['help'] ) ? 0 : 1 );
}

if ( isset( $options['list'] ) )
{
    foreach ( glob( $templateDir . '/*.md' ) as $file )
    {
        fwrite( STDOUT, basename( $file, '.md' ) . "\t" . $file . "\n" );
    }
    exit( 0 );
}

$minWords = isset( $options['min-words'] ) ? (int)$options['min-words'] : 500;

if ( isset( $options['check'] ) )
{
    $text = @file_get_contents( $options['check'] );
    if ( $text === false )
    {
        llmsFail( 'cannot read ' . $options['check'] );
    }
    $problems = llmsCheck( $text, $minWords );
    llmsReport( $options['check'], $text, $problems );
    exit( $problems ? 1 : 0 );
}

$template = @file_get_contents( $options['template'] );
if ( $template === false )
{
    llmsFail( 'cannot read ' . $options['template'] );
}
$date = isset( $options['date'] ) ? $options['date'] : gmdate( 'Y-m-d' );
if ( !preg_match( '/^\d{4}-\d{2}-\d{2}$/', $date ) )
{
    llmsFail( '--date must be YYYY-MM-DD' );
}

$errors = array();
$text = llmsExpand( $template, $date, $errors );
if ( $errors )
{
    foreach ( $errors as $error )
    {
        fwrite( STDERR, "FAIL: $error\n" );
    }
    llmsFail( 'placeholders could not be filled; nothing written' );
}

$problems = llmsCheck( $text, $minWords );
if ( $problems )
{
    llmsReport( $options['template'], $text, $problems );
    llmsFail( 'checks failed; nothing written' );
}

$output = isset( $options['output'] ) ? $options['output'] : '-';
if ( $output === '-' )
{
    fwrite( STDOUT, $text );
    exit( 0 );
}
$tmp = $output . '.tmp-' . getmypid();
if ( @file_put_contents( $tmp, $text ) === false || !@rename( $tmp, $output ) )
{
    @unlink( $tmp );
    llmsFail( 'cannot write ' . $output );
}
@chmod( $output, 0644 );
llmsReport( $output, $text, array() );
exit( 0 );


/**
 * Fills in the placeholders of a template.
 *
 * @param string $template
 * @param string $date YYYY-MM-DD
 * @param array $errors gets one line per placeholder that could not be filled
 * @return string
 */
function llmsExpand( $template, $date, array &$errors )
{
    $pages = array();
    return preg_replace_callback( '/\{\{([a-z-]+)(?::([^}\s]+))?\}\}/', function ( $m ) use ( $date, &$errors, &$pages )
    {
        $name = $m[1];
        $argument = isset( $m[2] ) ? $m[2] : '';
        switch ( $name )
        {
            case 'date':
                return $date;

            case 'packagist':
                $version = llmsPackagistVersion( $argument );
                if ( $version === null )
                {
                    $errors[] = "no stable version of $argument on Packagist";
                    return $m[0];
                }
                return $version;

            case 'categories':
            case 'category-count':
                if ( !isset( $pages[$argument] ) )
                {
                    $pages[$argument] = llmsCategories( $argument );
                }
                $categories = $pages[$argument];
                if ( !$categories )
                {
                    $errors[] = "no categories found on $argument";
                    return $m[0];
                }
                if ( $name === 'category-count' )
                {
                    return (string)count( $categories );
                }
                $lines = array();
                foreach ( $categories as $category )
                {
                    $lines[] = '- [' . $category['name'] . '](' . $category['url'] . ')';
                }
                return implode( "\n", $lines );
        }
        $errors[] = 'unknown placeholder ' . $m[0];
        return $m[0];
    }, $template );
}

/**
 * The newest stable version of a Packagist package, without a leading "v"; null when there is none.
 *
 * @param string $package vendor/name
 * @return string|null
 */
function llmsPackagistVersion( $package )
{
    if ( !preg_match( '#^[a-z0-9_.-]+/[a-z0-9_.-]+$#', $package ) )
    {
        return null;
    }
    $json = llmsFetch( 'https://repo.packagist.org/p2/' . $package . '.json' );
    $data = $json === null ? null : json_decode( $json, true );
    if ( !is_array( $data ) || !isset( $data['packages'][$package] ) || !is_array( $data['packages'][$package] ) )
    {
        return null;
    }
    $best = null;
    foreach ( $data['packages'][$package] as $release )
    {
        if ( !isset( $release['version'] ) || !preg_match( '/^v?(\d+(?:\.\d+)*)$/', $release['version'], $v ) )
        {
            continue;
        }
        if ( $best === null || version_compare( $v[1], $best, '>' ) )
        {
            $best = $v[1];
        }
    }
    return $best;
}

/**
 * The categories of a diggClone category page (/c), in page order: a heading that links to /c/<identifier>.
 * Works with the category cards of the digg design and with the category list of older designs; a path in front
 * of /c (a siteaccess or index.php) is dropped, so every link is the site's own short address.
 *
 * @param string $url https://host/c
 * @return array of hash( name, url )
 */
function llmsCategories( $url )
{
    if ( !preg_match( '#^(https://[a-z0-9.-]+)(/.*)?$#i', $url, $base ) )
    {
        return array();
    }
    $html = llmsFetch( $url );
    if ( $html === null )
    {
        return array();
    }
    preg_match_all( '#<h[2-4][^>]*>\s*<a\b[^>]*href="[^"]*/c/([a-z0-9][a-z0-9-]*)/?"[^>]*>(.*?)</a>#is', $html, $found, PREG_SET_ORDER );
    $categories = array();
    foreach ( $found as $match )
    {
        $identifier = strtolower( $match[1] );
        $name = trim( preg_replace( '/\s+/', ' ', html_entity_decode( strip_tags( $match[2] ), ENT_QUOTES | ENT_HTML5, 'UTF-8' ) ) );
        if ( $name === '' || isset( $categories[$identifier] ) )
        {
            continue;
        }
        // the product is called Exponential; a category still named after its old name is labelled so
        if ( preg_match( '/^ez ?publish$/i', $name ) )
        {
            $name = 'Exponential (formerly eZ Publish)';
        }
        $categories[$identifier] = array( 'name' => str_replace( array( '[', ']' ), '', $name ),
                                          'url' => $base[1] . '/c/' . $identifier );
    }
    return array_values( $categories );
}

/**
 * GET a public URL; null on any error or a status other than 200.
 *
 * @param string $url
 * @return string|null
 */
function llmsFetch( $url )
{
    $context = stream_context_create( array(
        'http' => array( 'method' => 'GET', 'timeout' => 30, 'ignore_errors' => true, 'follow_location' => 1,
                         'header' => "User-Agent: Mozilla/5.0 (compatible; diggClone-llmstxt/1.0)\r\nAccept: text/html,application/json\r\n" ) ) );
    $body = @file_get_contents( $url, false, $context );
    if ( $body === false || !isset( $http_response_header ) )
    {
        return null;
    }
    $status = 0;
    foreach ( $http_response_header as $header )
    {
        if ( preg_match( '#^HTTP/\S+\s+(\d{3})#', $header, $s ) )
        {
            $status = (int)$s[1];
        }
    }
    return $status === 200 ? $body : null;
}

/**
 * The checks every published llms.txt must pass.
 *
 * @param string $text
 * @param int $minWords
 * @return array of problem descriptions, empty when the text is fine
 */
function llmsCheck( $text, $minWords )
{
    $problems = array();
    $lines = preg_split( '/\R/', $text );
    if ( !isset( $lines[0] ) || !preg_match( '/^# \S/', $lines[0] ) )
    {
        $problems[] = 'the first line is not an H1 title ("# ...")';
    }
    $summary = false;
    foreach ( array_slice( $lines, 1, 6 ) as $line )
    {
        if ( trim( $line ) === '' )
        {
            continue;
        }
        $summary = strpos( $line, '> ' ) === 0;
        break;
    }
    if ( !$summary )
    {
        $problems[] = 'no blockquote summary ("> ...") after the title';
    }
    if ( preg_match( '/\{\{[a-z-]+/', $text ) )
    {
        $problems[] = 'an unfilled placeholder is left';
    }
    if ( !mb_check_encoding( $text, 'UTF-8' ) )
    {
        $problems[] = 'the text is not valid UTF-8';
    }
    if ( preg_match_all( '/\]\(([^)\s]+)\)/', $text, $links ) )
    {
        foreach ( array_unique( $links[1] ) as $link )
        {
            if ( strpos( $link, 'https://' ) !== 0 && strpos( $link, 'mailto:' ) !== 0 )
            {
                $problems[] = "a link that is not absolute: $link";
            }
            if ( strpos( $link, '(' ) !== false )
            {
                $problems[] = "a parenthesis in a link breaks Markdown, write %28 and %29: $link";
            }
        }
    }
    $forbidden = array(
        '/kracker\.org/i' => 'a link to a site the files never link',
        '/\b[a-z0-9-]+\.my\.se7enx\.com\b/i' => 'an internal host name',
        '/\bportfolio\.se7enx\.com\b/i' => 'an internal host name',
        '/\balpha\.se7enx\.com\b/i' => 'an internal host name',
        '/\/var\/www\/vhosts|\/opt\/sevenx|\/root\/|\barc\/state\b/' => 'a server path',
        '/\b(?:Password|Secret)=(?!<)[^\s`]+/' => 'a secret value',
        '/\boauth_token=/i' => 'a token in a URL',
    );
    foreach ( $forbidden as $pattern => $what )
    {
        if ( preg_match( $pattern, $text, $hit ) )
        {
            $problems[] = "$what: " . $hit[0];
        }
    }
    // an IP address; a version number of four parts starts with 0 (0.0.1.17) or has every part below 10 (1.0.0.2)
    if ( preg_match_all( '/(?<![\w.])(?:\d{1,3}\.){3}\d{1,3}(?![\w.])/', $text, $addresses ) )
    {
        foreach ( $addresses[0] as $address )
        {
            $parts = array_map( 'intval', explode( '.', $address ) );
            if ( $parts[0] !== 0 && max( $parts ) >= 10 )
            {
                $problems[] = "an IP address: $address";
                break;
            }
        }
    }
    if ( preg_match_all( '/(.{0,12})(?<![\/\w-])eZ ?Publish\b/i', $text, $names, PREG_SET_ORDER ) )
    {
        foreach ( $names as $name )
        {
            if ( stripos( $name[1], 'formerly' ) === false )
            {
                $problems[] = 'the old product name outside "formerly ...": ' . trim( $name[0] );
                break;
            }
        }
    }
    $words = str_word_count( strip_tags( $text ) );
    if ( $words < $minWords )
    {
        $problems[] = "only $words words (at least $minWords)";
    }
    return $problems;
}

/**
 * Prints PASS with the size and the sections, or FAIL with the problems.
 *
 * @param string $name
 * @param string $text
 * @param array $problems
 */
function llmsReport( $name, $text, array $problems )
{
    if ( $problems )
    {
        foreach ( $problems as $problem )
        {
            fwrite( STDERR, "FAIL: $name: $problem\n" );
        }
        return;
    }
    preg_match_all( '/^## (.+)$/m', $text, $sections );
    fwrite( STDOUT, sprintf( "PASS: %s: %d words, %d lines, %d bytes, %d sections\n", $name,
        str_word_count( strip_tags( $text ) ), substr_count( $text, "\n" ), strlen( $text ), count( $sections[1] ) ) );
    foreach ( $sections[1] as $section )
    {
        fwrite( STDOUT, "  - $section\n" );
    }
}

/**
 * @param string $message
 */
function llmsFail( $message )
{
    fwrite( STDERR, "FAIL: $message\n" );
    exit( 1 );
}

<?php
/**
 * DiggCloneRequestScope without a database or the kernel: a request reached through another directory (a subdomain's
 * docroot inside the domain's, https://digg.one/clone.digg.one/...) or on an unknown host of a wildcard goes to the
 * site's own address, and the view cache scope tells those requests apart.
 *   php tests/request-scope.php                                                                     Exit 0 on PASS.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 */
require dirname( __DIR__ ) . '/classes/diggclonerequestscope.php';
$fail = 0;
$check = function ( $ok, $what ) use ( &$fail )
{
    echo ( $ok ? 'PASS ' : 'FAIL ' ), $what, "\n";
    if ( !$ok )
        $fail++;
};
$settings = array( 'redirect_dirs' => true, 'allowed_dirs' => array(), 'redirect_hosts' => true,
                   'known_hosts' => DiggCloneRequestScope::mapHosts( array( 'digg.one;digg', 'blog.digg.one;blog', 'clone.digg.one;clone', 'rest.digg.one:443;digg' ) ),
                   'site_host' => DiggCloneRequestScope::siteHost( 'digg.one' ) );
$request = function ( array $over ) { return $over + array( 'www_dir' => '', 'host' => 'digg.one', 'uri' => '/c/news', 'query' => '', 'https' => true, 'method' => 'GET' ); };

$check( DiggCloneRequestScope::decide( $request( array() ), $settings ) === null, 'the site itself: answered' );
$check( DiggCloneRequestScope::decide( $request( array( 'host' => 'clone.digg.one' ) ), $settings ) === null, 'another mapped host: answered' );
$check( DiggCloneRequestScope::decide( $request( array( 'host' => 'ipv4.digg.one' ) ), $settings ) === null, 'ipv4. alias of a known host: answered' );
$d = DiggCloneRequestScope::decide( $request( array( 'www_dir' => '/clone.digg.one', 'query' => '?a=1' ) ), $settings );
$check( $d !== null && $d['status'] === 301 && $d['location'] === 'https://digg.one/c/news?a=1' && $d['reason'] === 'dir', 'digg.one/clone.digg.one/c/news: 301 to digg.one/c/news' );
$d = DiggCloneRequestScope::decide( $request( array( 'host' => 'katalyst-test-ss-1.digg.one', 'www_dir' => '/clone.digg.one' ) ), $settings );
$check( $d !== null && $d['location'] === 'https://digg.one/c/news', 'unknown wildcard host below the directory: to SiteURL root' );
$d = DiggCloneRequestScope::decide( $request( array( 'host' => 'katalyst-test-ss-1.digg.one' ) ), $settings );
$check( $d !== null && $d['reason'] === 'host' && $d['location'] === 'https://digg.one/c/news', 'unknown wildcard host: to SiteURL host' );
$d = DiggCloneRequestScope::decide( $request( array( 'www_dir' => '/clone.digg.one', 'method' => 'POST', 'uri' => '/contextual/action' ) ), $settings );
$check( $d !== null && $d['status'] === 308, 'a form post keeps its method (308)' );
$check( DiggCloneRequestScope::decide( $request( array( 'www_dir' => '/site' ) ), array( 'allowed_dirs' => array( '/site/' ) ) + $settings ) === null, 'an allowed directory: answered' );
$check( DiggCloneRequestScope::decide( $request( array( 'host' => 'x.digg.one' ) ), array( 'redirect_hosts' => false ) + $settings ) === null, 'host guard off: answered' );
$check( DiggCloneRequestScope::decide( $request( array( 'www_dir' => '/clone.digg.one' ) ), array( 'redirect_dirs' => false ) + $settings ) === null, 'directory guard off: answered' );
$d = DiggCloneRequestScope::decide( $request( array( 'www_dir' => '/clone.digg.one', 'uri' => "/a\r\nSet-Cookie: x" ) ), $settings );
$check( $d !== null && strpbrk( $d['location'], "\r\n" ) === false, 'no header injection through the path' );
$check( DiggCloneRequestScope::decide( $request( array( 'host' => '' ) ), $settings ) === null, 'no host: nothing to do' );
$check( DiggCloneRequestScope::scopeKey( '', 'digg.one', 'digg.one' ) === '', 'scope at the root of the own host: empty (view cache keys unchanged)' );
$check( DiggCloneRequestScope::scopeKey( '', 'DIGG.one:443', 'digg.one' ) === '', 'scope: case and default port' );
$check( DiggCloneRequestScope::scopeKey( '/clone.digg.one', 'digg.one', 'digg.one' ) === 'dir=/clone.digg.one', 'scope: the directory' );
$check( DiggCloneRequestScope::scopeKey( '/clone.digg.one', 'p.digg.one', 'digg.one' ) === 'dir=/clone.digg.one;host=p.digg.one', 'scope: directory and host' );
$check( DiggCloneRequestScope::siteHost( 'https://Digg.one/x' ) === 'digg.one' && DiggCloneRequestScope::siteHost( '' ) === '', 'SiteURL host' );
echo $fail ? "FAIL\n" : "PASS\n";
exit( $fail ? 1 : 0 );

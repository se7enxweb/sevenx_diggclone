<?php
/**
 * File containing the DiggCloneRequestScope class.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license https://www.gnu.org/licenses/gpl-2.0.txt GNU General Public License v2 (or any later version)
 * @package sevenx_diggclone
 */

/**
 * Keeps a page from being built for an address whose links differ from the site's own, so no cache ever hands such
 * links to the site's visitors.
 *
 * Why: digg.one's document root holds the folder of clone.digg.one's document root (Plesk puts a subdomain's docroot
 * in the domain's). https://digg.one/clone.digg.one/<path> therefore reached index.php in that folder, as digg.one's
 * siteaccess with wwwDir "/clone.digg.one", so ezurl, ezdesign and ezimage wrote "/clone.digg.one" in front of every
 * link. A wildcard host (*.digg.one) answered on any name, and ezurl( ..., 'full' ) wrote that name into every
 * absolute link. The kernel kept those pages in its content view cache, its cache-blocks and its compiled templates,
 * keyed on the siteaccess and access path only, so every visitor of digg.one got the prefixed links (244 on /c/news)
 * and crawlers that followed them built more. Kernels with eZSys::linkScopeKey() key those caches on the directory
 * and the host themselves; this class does what an extension can for every kernel:
 *
 * - request/preinput (preinput()): a request reached through another directory goes (301) to the same page at the
 *   root of its host; with RedirectUnknownHosts=enabled a host that neither the siteaccess map nor SiteURL names goes
 *   to the same page on SiteURL's host. Before any module runs, so nothing is rendered or cached for them.
 * - content/view/cachekeys (viewCacheKeys()): on kernels without eZSys::linkScopeKey() the view cache key gets the
 *   directory and the foreign host, for the requests that still get through (a guard switched off).
 *
 * Settings: site.ini [DiggCloneRequestScopeSettings].
 */
class DiggCloneRequestScope
{
    /**
     * Where a request must go instead, or null when it is answered where it is. No kernel needed.
     *
     * @param array $request 'www_dir', 'host' (as the client sent it, port included), 'uri' (the path inside the
     *                       site, '' or '/...'), 'query' ('' or '?...'), 'https' (bool), 'method'
     * @param array $settings 'redirect_dirs' (bool), 'allowed_dirs' (list), 'redirect_hosts' (bool),
     *                        'known_hosts' (list, lower case, no port), 'site_host' (SiteURL's host)
     * @return array|null array( 'status' => 301|308, 'location' => url, 'reason' => 'dir'|'host' )
     */
    public static function decide( array $request, array $settings )
    {
        $wwwDir = rtrim( (string)$request['www_dir'], '/' );
        $hostWithPort = strtolower( trim( (string)$request['host'] ) );
        $host = preg_replace( '/:\d+$/', '', $hostWithPort );
        if ( $host === '' )
            return null;
        $reason = null;
        $targetHost = $hostWithPort;
        if ( $wwwDir !== '' && !empty( $settings['redirect_dirs'] ) &&
             !in_array( $wwwDir, array_map( function ( $d ) { return rtrim( (string)$d, '/' ); }, (array)$settings['allowed_dirs'] ), true ) )
        {
            $reason = 'dir';
        }
        if ( !empty( $settings['redirect_hosts'] ) && (string)$settings['site_host'] !== '' &&
             !self::isKnownHost( $host, (array)$settings['known_hosts'], (string)$settings['site_host'] ) )
        {
            $reason = $reason === null ? 'host' : $reason;
            $targetHost = strtolower( (string)$settings['site_host'] );
        }
        if ( $reason === null )
            return null;
        $uri = (string)$request['uri'];
        if ( $uri === '' || $uri[0] !== '/' )
            $uri = '/' . $uri;
        $location = ( !empty( $request['https'] ) ? 'https' : 'http' ) . '://' . $targetHost .
                    str_replace( array( "\r", "\n" ), '', $uri . (string)$request['query'] );
        $method = strtoupper( (string)( isset( $request['method'] ) ? $request['method'] : 'GET' ) );
        return array( 'status' => in_array( $method, array( 'GET', 'HEAD' ), true ) ? 301 : 308,
                      'location' => $location, 'reason' => $reason );
    }

    /**
     * Whether $host is one of the site's: in the list, SiteURL's, or one of them with "ipv4." or "www." in front.
     */
    public static function isKnownHost( $host, array $knownHosts, $siteHost )
    {
        $host = strtolower( $host );
        $known = array_map( 'strtolower', array_merge( $knownHosts, array( $siteHost ) ) );
        foreach ( array( $host, preg_replace( '/^(ipv4|www)\./', '', $host ) ) as $candidate )
        {
            if ( in_array( $candidate, $known, true ) )
                return true;
        }
        return false;
    }

    /**
     * The hosts the siteaccess map names ([SiteAccessSettings] HostMatchMapItems[], "host;siteaccess"), lower case.
     */
    public static function mapHosts( array $hostMatchMapItems )
    {
        $hosts = array();
        foreach ( $hostMatchMapItems as $item )
        {
            $parts = explode( ';', (string)$item );
            $host = strtolower( trim( $parts[0] ) );
            if ( $host !== '' )
                $hosts[] = preg_replace( '/:\d+$/', '', $host );
        }
        return array_values( array_unique( $hosts ) );
    }

    /** SiteURL's host ("digg.one" for "digg.one" or "https://digg.one/x"), lower case. */
    public static function siteHost( $siteURL )
    {
        $siteURL = (string)$siteURL;
        if ( $siteURL === '' )
            return '';
        $parsed = parse_url( preg_match( '#^[a-z][a-z0-9+.-]*://#i', $siteURL ) ? $siteURL : 'http://' . $siteURL );
        return isset( $parsed['host'] ) ? strtolower( $parsed['host'] ) : '';
    }

    /**
     * The link scope of the request for the view cache key: 'dir=<wwwDir>' and 'host=<host>' when the host is not
     * SiteURL's; '' at the root of the site's own host (the same as eZSys::linkScopeKey() of newer kernels).
     */
    public static function scopeKey( $wwwDir, $host, $siteHost )
    {
        $parts = array();
        $wwwDir = rtrim( (string)$wwwDir, '/' );
        if ( $wwwDir !== '' )
            $parts[] = 'dir=' . $wwwDir;
        $plain = preg_replace( '/:(80|443)$/', '', strtolower( trim( (string)$host ) ) );
        if ( $plain !== '' && (string)$siteHost !== '' && $plain !== strtolower( $siteHost ) )
            $parts[] = 'host=' . $plain;
        return implode( ';', $parts );
    }

    /** The settings for decide(), from site.ini. */
    private static function settings()
    {
        $ini = eZINI::instance();
        $group = 'DiggCloneRequestScopeSettings';
        $read = function ( $name, $default ) use ( $ini, $group )
        {
            return $ini->hasVariable( $group, $name ) ? $ini->variable( $group, $name ) : $default;
        };
        $mapItems = $ini->hasVariable( 'SiteAccessSettings', 'HostMatchMapItems' ) ? (array)$ini->variable( 'SiteAccessSettings', 'HostMatchMapItems' ) : array();
        return array(
            'redirect_dirs' => $read( 'RedirectForeignDirectories', 'enabled' ) === 'enabled',
            'allowed_dirs' => (array)$read( 'AllowedDirectories', array() ),
            'redirect_hosts' => $read( 'RedirectUnknownHosts', 'disabled' ) === 'enabled',
            'known_hosts' => array_merge( self::mapHosts( $mapItems ), array_map( 'strtolower', (array)$read( 'KnownHosts', array() ) ) ),
            'site_host' => self::siteHost( $ini->variable( 'SiteSettings', 'SiteURL' ) ),
        );
    }

    /**
     * Listener of request/preinput: sends a request for a foreign directory or host to the site's own address.
     */
    public static function preinput( $uri = null )
    {
        if ( PHP_SAPI === 'cli' || !isset( $_SERVER['HTTP_HOST'] ) )
            return;
        $decision = self::decide( array(
            'www_dir' => eZSys::wwwDir(),
            'host' => $_SERVER['HTTP_HOST'],
            'uri' => eZSys::requestURI(),
            'query' => eZSys::queryString(),
            'https' => eZSys::isSSLNow(),
            'method' => isset( $_SERVER['REQUEST_METHOD'] ) ? $_SERVER['REQUEST_METHOD'] : 'GET',
        ), self::settings() );
        if ( $decision === null )
            return;
        eZDebug::writeNotice( "Request below '" . eZSys::wwwDir() . "' on '" . $_SERVER['HTTP_HOST'] . "' sent to " . $decision['location'], __METHOD__ );
        header( 'Cache-Control: max-age=86400' );
        header( 'X-DiggClone-Scope: ' . $decision['reason'] );
        header( 'Location: ' . $decision['location'], true, $decision['status'] );
        eZExecution::cleanExit();
    }

    /**
     * Filter of content/view/cachekeys: adds the link scope on kernels that do not key on it themselves.
     */
    public static function viewCacheKeys( $keys, $context = array() )
    {
        if ( !is_array( $keys ) || method_exists( 'eZSys', 'linkScopeKey' ) )
            return $keys;
        $scope = self::scopeKey( eZSys::wwwDir(), isset( $_SERVER['HTTP_HOST'] ) ? $_SERVER['HTTP_HOST'] : '',
                                 self::siteHost( eZINI::instance()->variable( 'SiteSettings', 'SiteURL' ) ) );
        if ( $scope !== '' )
            $keys['link_scope'] = $scope;
        return $keys;
    }
}

<?php
/**
 * spy without a view (/spy, owner request 2026-12-09): a permanent redirect to digg spy, /spy/overview.
 * redirectTo() carries the query string across by itself.
 *
 * @license GNU General Public License v2.0 (or any later version)
 * @package sevenx_diggclone
 */

$module = $Params['Module'];
$module->redirectTo( '/spy/overview' );
$module->setRedirectStatus( '301 Moved Permanently' );
return;

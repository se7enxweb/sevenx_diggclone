<?php /* #?ini charset="utf8"?

# diggclone_vote_counts and diggclone_page_state (autoloads/eztemplateautoload.php)
[TemplateSettings]
ExtensionAutoloadPath[]=sevenx_diggclone

//[RegionalSettings]
//TranslationExtensions[]=sevenx_diggclone


[PageAnchorSettings]
# Direct links to every heading, section and card (kernel documentation: doc/eng-us/features/6.0/page-anchors.md).
# Switched on per front siteaccess (PageAnchors=enabled); the admin keeps it off.
# What covers the top of the window, measured at every jump
OffsetSelectors[]
OffsetSelectors[]=#headerMain
OffsetSelectors[]=#ezwt
OffsetGap=8
Stylesheet=/extension/sevenx_diggclone/design/digg/stylesheets/digg-anchors-2026-12-09.css
Script=/extension/sevenx_diggclone/design/digg/javascript/exp_anchors.js

[Event]
# DiggCloneRequestScope (classes/diggclonerequestscope.php): no page is built for an address whose links differ from
# the site's own (https://digg.one/clone.digg.one/..., a wildcard host), so no cache hands such links to visitors
Listeners[]=request/preinput@DiggCloneRequestScope::preinput
Listeners[]=content/view/cachekeys@DiggCloneRequestScope::viewCacheKeys

[DiggCloneRequestScopeSettings]
# A request that reached index.php through a directory (a subdomain's docroot inside the domain's docroot:
# https://digg.one/clone.digg.one/c/news) goes (301) to the same page at the root of its host
RedirectForeignDirectories=enabled
# Directories an installation really lives in (wwwDir, e.g. /site); those are answered
AllowedDirectories[]
# A host that neither [SiteAccessSettings] HostMatchMapItems[] nor SiteURL names (a wildcard *.digg.one) goes to the
# same page on SiteURL's host; switch it on per installation once every host it answers on is listed
RedirectUnknownHosts=disabled
# Hosts answered besides those (lower case, no port); "ipv4." and "www." in front of a known host are known too
KnownHosts[]

*/ ?>


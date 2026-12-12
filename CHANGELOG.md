# Changelog

Releases before 1.1.34 are described in their GitHub release notes:
https://github.com/se7enxweb/sevenx_diggclone/releases

## 1.1.35 (2026-12-12)

- Fixed: Pages of digg.one carried hundreds of links below `/clone.digg.one/` (244 on /c/news). digg.one's document
  root holds clone.digg.one's, so `https://digg.one/clone.digg.one/<path>` reached index.php as digg.one's siteaccess
  with `/clone.digg.one` in front of every link, and a wildcard host (`*.digg.one`) wrote its own name into every full
  link; the kernel kept those pages in its view cache, cache-blocks and compiled templates for every visitor, and
  crawlers that followed the links built more. `DiggCloneRequestScope` (listener of `request/preinput`) now sends such
  a request (301, 308 for a form post) to the same page at the root of its host, before anything is rendered, and with
  `RedirectUnknownHosts=enabled` an unknown host to SiteURL's; on kernels without `eZSys::linkScopeKey()` its
  `content/view/cachekeys` filter adds the directory and the host to the view cache key. Settings:
  `site.ini [DiggCloneRequestScopeSettings]`. Tested in `tests/request-scope.php`.
- Added: `bin/php/llmstxt.php`, the generator of the llms.txt files of the diggClone sites, and their templates in
  `doc/llms/` (clone.digg.one, digg.one, hackernewsdelta.com, clone.hackernewsdelta.com). It fills in the date, the
  Packagist versions and a site's categories from public pages, and writes a file only when it passes its checks.
  The README's "llms.txt files" section has the serving rules for Apache and LiteSpeed.
- Added: Hover preloading for anonymous visitors with the browser's Speculation Rules API. The pagelayout of the
  digg design includes `design:page_head_speculation_rules.tpl`, which writes a `<script type="speculationrules">`
  block from `site.ini [SpeculationSettings]` (Enabled, Mode prefetch or prerender, Eagerness, ExcludeSiteAccesses[],
  ExcludePaths[], ExcludeSelectors[]): the browser loads a site link while the pointer rests on it, so the click shows a
  page that is already there. Same-origin links only; never sign-in, sign-out, user, edit, action, vote, digg, collect,
  download, layout or admin links, links with a query string, in a form, with an onclick, rel=nofollow or
  data-no-prefetch; never for signed-in members. Off until a siteaccess sets `Enabled=true`. The template writes the
  same rule set as the kernel's `{speculation_rules()}` (Exponential 6.0.15), so it also works on an older kernel.

## 1.1.34 (2026-12-12)

Pages of the digg design are fast for signed-in members and never show one member's data to another.

- Added: Template operators `diggclone_vote_counts` (the digg count of every story of a list with one query) and
  `diggclone_page_state` (keeps the vote form that fits the reader and fills in the member's own header links, with
  one query for the page, outside every cache-block). Tests without a database: `php tests/page-state.php`.
- Updated: Story lists, story pages and the header are kept in cache-blocks per set of roles and signed-in state,
  never per member; each story, video and image line in its own cache-blocks keyed on what changes it. A signed-in
  front page that ran its lists per member now reads them from shared blocks.
- Updated: Full views are kept in the view cache per set of roles: an hour for signed-in readers, 5 minutes for
  anonymous ones. Before, every reader's page was kept an hour per set of roles with that reader's vote buttons in
  it, so another member with the same roles could be shown them; the vote buttons are now fitted to each reader
  after the cache.
- Updated: YouTube videos play on click (youtube-nocookie.com), story images load lazily, the digg page scripts are
  deferred, and Google Analytics loads after the page.
- Updated: Open Sans and Roboto are served with the design (SIL Open Font License 1.1) instead of by Google Fonts; the
  unused Inter is no longer loaded.
- Removed: The per-story cache-blocks keyed on the member and on dugg(), and a cache-block keyed on a vote count
  alone.

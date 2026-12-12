# Hacker News Delta open source project

> The Hacker News Delta edition of diggClone: the free software (GPL-2.0-or-later) that runs hackernewsdelta.com, a Hacker News style social news and bookmarking site for tech professionals. It is diggClone (Exponential with sevenx_diggclone and sevenx_digg) plus the design extension sevenx_hackerNewsDelta and its own site settings. clone.hackernewsdelta.com is the project portal. What it shares with diggClone is summarized here and documented in full in clone.digg.one/llms.txt.

This file is for language models and the people who use them. It covers what is specific to the Hacker News Delta edition (its packages, designs, siteaccesses, lists, ranking, settings and differences from digg.one) and links to the shared diggClone material instead of repeating it.

- Generated: {{date}}, by `bin/php/llmstxt.php` of sevenx_diggclone from `doc/llms/clone.hackernewsdelta.com.md`.
- The engine, in full: [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt). The site, for readers: [hackernewsdelta.com/llms.txt](https://hackernewsdelta.com/llms.txt).
- Current releases: sevenx_hacker-news-delta {{packagist:se7enxweb/sevenx_hacker-news-delta}}, the distribution sevenx_hacker-news-delta-clone {{packagist:se7enxweb/sevenx_hacker-news-delta-clone}}, sevenx_diggclone {{packagist:se7enxweb/sevenx_diggclone}}, sevenx_digg {{packagist:se7enxweb/sevenx_digg}}.

## Project pages and downloads

- [clone.hackernewsdelta.com](https://clone.hackernewsdelta.com/): the project portal: what the project is, the source code and the downloads.
- [Open source FAQ](https://hackernewsdelta.com/about/faq/open-source): the licenses and download links on the site itself.
- Full website source: [github.com/se7enxweb/clone.hackerNewsDelta.com](https://github.com/se7enxweb/clone.hackerNewsDelta.com); release archive [v1.0.0.1 (zip)](https://github.com/se7enxweb/clone.hackerNewsDelta.com/archive/refs/tags/v1.0.0.1.zip); on Packagist as [se7enxweb/sevenx_hacker-news-delta-clone](https://packagist.org/packages/se7enxweb/sevenx_hacker-news-delta-clone).
- Design extension source: [github.com/se7enxweb/sevenx_hackerNewsDelta](https://github.com/se7enxweb/sevenx_hackerNewsDelta); release archive [v1.0.0 (zip)](https://github.com/se7enxweb/sevenx_hackerNewsDelta/archive/refs/tags/v1.0.0.zip); on Packagist as [se7enxweb/sevenx_hacker-news-delta](https://packagist.org/packages/se7enxweb/sevenx_hacker-news-delta).
- The live site: [hackernewsdelta.com](https://hackernewsdelta.com/), with its [about](https://hackernewsdelta.com/about), [FAQ](https://hackernewsdelta.com/about/faq), [guidelines](https://hackernewsdelta.com/about/faq/guidelines) and [lists](https://hackernewsdelta.com/lists) pages.

## What the Hacker News Delta edition is

Hacker News Delta gives a community the Hacker News style of social news, built on the diggClone engine: numbered story lists with points, "by <member> N days ago" lines, Ask HND and Show HND sections, a comments view, a past view and a lists page of every view, in a compact design for technical readers. It was released to the public as the hackerNewsClone and diggClone projects, so anyone can offer Hacker News, digg or Reddit style voting and discussion on a site of their own.

Everything else (members and roles, stories and categories, one vote per member per story, comments, feeds, the editing interface, caching and search) is the shared diggClone engine on Exponential, described in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt) under "What diggClone is", "Architecture", "Content model" and "Features".

## Packages

| Package | Role | Source |
|---|---|---|
| se7enxweb/sevenx_hacker-news-delta (extension sevenx_hackerNewsDelta) | the Hacker News Delta designs `hackernewsdelta` (the site) and `hackernewsdeltaclone` (the project portal), with the siteaccess settings `hackernews` and `clone` | [GitHub](https://github.com/se7enxweb/sevenx_hackerNewsDelta), [Packagist](https://packagist.org/packages/se7enxweb/sevenx_hacker-news-delta) |
| se7enxweb/sevenx_hacker-news-delta-clone | the full website: kernel, settings, Composer project, SQL | [GitHub](https://github.com/se7enxweb/clone.hackerNewsDelta.com), [Packagist](https://packagist.org/packages/se7enxweb/sevenx_hacker-news-delta-clone) |
| se7enxweb/sevenx_diggclone | the digg design the Hacker News Delta designs fall back on, lists, members, category features | [GitHub](https://github.com/se7enxweb/sevenx_diggclone), [Packagist](https://packagist.org/packages/se7enxweb/sevenx_diggclone) |
| se7enxweb/sevenx_digg | the vote datatype and vote handling | [GitHub](https://github.com/se7enxweb/sevenx_digg), [Packagist](https://packagist.org/packages/se7enxweb/sevenx_digg) |
| se7enxweb/exponential | the Exponential kernel | [GitHub](https://github.com/se7enxweb/exponential), [Packagist](https://packagist.org/packages/se7enxweb/exponential) |
| se7enxweb/exp_request_shield | the request shield in front of the site | [GitHub](https://github.com/se7enxweb/exp_request_shield), [Packagist](https://packagist.org/packages/se7enxweb/exp_request_shield) |

sevenx_hackerNewsDelta is a Composer package of type `exponential-extension` (installed into `extension/sevenx_hackerNewsDelta` by the Exponential installer plugin), GPL-2.0-or-later, an official Community Project for Exponential 6. The website package requires the usual site extensions (ezwebin, ezflow, ezstarrating, ezmultiupload, ezie, bcgooglesitemaps, xrowmetadata, recaptcha, hcaptcha, ezpm, sevenx_themes_simple and others).

## Architecture and siteaccesses

One installation serves the site and its project portal, the way digg.one serves digg.one and clone.digg.one (shared material: "Architecture" in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt)).

| Siteaccess | Host | Path prefix | Front page | Design list |
|---|---|---|---|---|
| `hackernews` | hackernewsdelta.com | `hackernews` | `/content/view/full/707`, the stories list | `delta`, `digg`, `ezwebin`, `standard`, `base` |
| `clone` | clone.hackernewsdelta.com | `clone` | the portal's own front page | `clone`, `delta`, `digg`, `ezwebin`, `standard`, `base` |
| `edit` | the administration host | | | the administration designs |

- `PathPrefixExclude[]` keeps `media` and `users` reachable on both public siteaccesses; the content tree root is node 710 (`content.ini [NodeSettings] RootNode`).
- The siteaccess settings name the designs `delta` and `clone`; in an installation these are the extension's `hackernewsdelta` and `hackernewsdeltaclone` designs under those names (design folders linked to them).
- The design list puts the Hacker News Delta design first and falls back on sevenx_diggclone's `digg` design, so HND overrides only the templates that make it look and work like Hacker News and inherits everything else.

## The designs

- `hackernewsdelta` (the site): page layout, header and footer (`pagelayout.tpl`, `page_header.tpl`, `page_footer.tpl`, `page_head.tpl`), `main.css` and `reset.css`, the Inter font served with the design instead of from Google Fonts, menus, navigator, tag cloud, user and info collector templates, and the full and line views below.
- `hackernewsdeltaclone` (the portal): the project portal on top of `hackernewsdelta`.
- The footer quote: `parts/quotes.tpl` shows a quote from a folder of quotes set in `project.ini [SlashdotQuoteSettings] QuoteNodeID`; without that setting it shows nothing.
- Links are built from the host name of the request, so one design serves both hosts and any copy of the site.

Full views the `hackernews` siteaccess maps in `override.ini` (by class and object):

| View | Template | What it does |
|---|---|---|
| lists | `full/lists.tpl` | the lists page: every view of the site in one table |
| Ask HND | `full/ask.tpl` | the Ask HND stories |
| Show HND | `full/show.tpl` | the Show HND stories |
| comments | `full/comments.tpl` | the comments view |
| past | `full/past.tpl` | front page submissions from the past |
| legal | `full/legal.tpl` | privacy policy, terms of use and trademarks on one page |
| front page and stories | `full/topstories.tpl` | the front page list |
| top stories | `full/stories-recent-range-based.tpl` | top stories of the last four weeks |
| all and upcoming | `full/upcomming.tpl` | every story, by points or newest first |
| top users | `full/topusers.tpl` | members by submissions |
| categories | `full/category.tpl` | the category list and category pages |
| members, a member, a member's votes | `full/members.tpl`, `full/user.tpl`, `full/user_diggs.tpl` | the members directory and profiles |
| stories | `full/story.tpl`, `line/story.tpl`, and the YouTube and Instagram views | the story page and the numbered story line with points |
| comment | `full/comment.tpl` | a single comment |

## Lists and ranking

Read from the Hacker News Delta templates. A point is one vote (one digg); there is no karma, no vote weighting and no decay in the code.

| List | Address | Rule |
|---|---|---|
| Front page and stories | `/` | the newest submissions, 35 per page; stories with at least 3 points (`$min_votes=3`) are shown, most points first |
| Top stories | `/tools/top-stories` | stories published in the last four weeks with at least 3 points, most points first, 6 per page |
| Highlights (all) | `/all/(dir)/0` | every story, most points first |
| Upcoming (shownew) | `/all/upcoming` | the newest submissions; voting starts here |
| Ask HND, Show HND | `/ask`, `/show` | the stories of those sections |
| Comments | `/comments` | the comments of the site |
| Past | `/past` | front page submissions from the past |
| Top users | `/tools/top-users` | members by the number of stories they submitted |

`(dir)/1` in an address turns a list's order around. Compared with digg.one, whose popular lists need 3 diggs and an age under 180 days (see "Ranking and promotion rules" in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt)), the HND front page applies the 3-point rule to the newest 35 submissions of each page and has no age limit, and HND's top stories use a four-week window.

## Differences from digg.one

| | Hacker News Delta | digg.one |
|---|---|---|
| Look | Hacker News style: numbered lines, points, compact typography (Inter) | digg style: story cards, mega menu of categories, light and dark mode (Open Sans, Roboto) |
| Votes are called | points | diggs |
| Extra sections | Ask HND, Show HND, comments, past, lists, legal | spy, category cards with activity figures |
| Front page | the newest 35 submissions per page with at least 3 points, by points | stories with at least 3 diggs younger than 180 days, by diggs |
| Top stories | last four weeks, at least 3 points | last 180 days, at least 3 diggs |
| Programs | the Exponential REST API (`/api/ezp/v1`) with a personal OAuth2 token on request | the digg REST API (`/api/digg/v1`) with members' own API keys |
| Feeds | `/rss/feed/main`, `/rss/feed/all`, `/rss/feed/c`, per category, `/rss/feed/user-submitted-<username>` | `/rss/feed/digg`, `/rss/feed/all`, per category and member, OPML |
| Brand | site name "Hacker News - The social news and networking website for tech professionals"; "Hacker News [Delta]" | `diggbrand.ini` brand settings; "Digg [Sigma]" |

## Settings specific to the edition

- `settings/siteaccess/hackernews/site.ini.append.php`: `SiteName`, `SiteURL`, `IndexPage=/content/view/full/707`, `PathPrefix=hackernews`, `PathPrefixExclude[]` (media, users), `[DesignSettings] SiteDesign=delta` with `AdditionalSiteDesignList[]` delta, digg, ezwebin, standard, base.
- `settings/siteaccess/clone/site.ini.append.php`: the portal's `SiteName`, `PathPrefix=clone`, `SiteDesign=clone` and the same fallbacks.
- `override.ini.append.php` of each siteaccess: the view mappings above; the object ids in the `Match[object]` lines are the site's own lists and pages.
- `content.ini.append.php`: `[NodeSettings] RootNode=710`.
- `project.ini [SlashdotQuoteSettings] QuoteNodeID`: the folder of footer quotes (optional).
- Host names: `site.ini [SiteAccessSettings] HostMatchMapItems[]` maps the site host to `hackernews`, the portal host to `clone` and the administration host to `edit`.
- The shared settings (sevenx_digg.ini vote settings, diggstats.ini, diggmoderation.ini, collect.ini, rest.ini, the request shield rules) work as described under "Configuration reference" in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt).

## Install, operate and upgrade

The steps are the diggClone steps; follow them in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt) ("Installation", "Cron jobs", "Caching", "Request shield", "Security checklist", "Upgrading with xne", "Troubleshooting"), with these HND parts:

1. Get the website from [clone.hackerNewsDelta.com](https://github.com/se7enxweb/clone.hackerNewsDelta.com) (git clone or the release archive) and run `composer install`, or add the design to an existing diggClone site with `composer require se7enxweb/sevenx_hacker-news-delta`.
2. Create the database from the starter database of sevenx_hackerNewsDelta (`sql/starter_database_for_hackernewsdeta.sql`, MySQL/MariaDB), plus the vote, follow and moderation tables of sevenx_digg and sevenx_diggclone when they are missing.
3. Activate `sevenx_hackerNewsDelta` next to `sevenx_diggclone` and `sevenx_digg` in `[ExtensionSettings] ActiveExtensions[]`, make the designs `delta` and `clone` available under those names, and map your hosts to the `hackernews`, `clone` and `edit` siteaccesses.
4. Regenerate the autoloads (`php bin/php/ezpgenerateautoloads.php -e`) and clear the caches (`php bin/php/ezcache.php --clear-all`).
5. Set up the cronjobs and the request shield, and review the legal pages, the moderation policy and the guidelines for your own community.
6. Upgrade with xne (`xne plan`, `xne upgrade`, `xne rollback`), which backs up the database and every changed file and rolls back by itself when a step fails.

## Feeds and API

- RSS: `/rss/feed/main` (front page), `/rss/feed/all` (every story), `/rss/feed/c` (categories), `/rss/feed/<category>`, `/rss/feed/user-submitted-<username>`; defined under RSS in the administration.
- Sitemap: `/sitemap.xml` (bcgooglesitemaps).
- REST: the kernel's REST API version 1 for reading content, for example `/api/ezp/v1/content/node/<node>/list/limit/<n>`, with an OAuth2 token that the site's crew issues on request ([REST FAQ](https://hackernewsdelta.com/about/faq/rest)). The diggClone member API with self-service keys is described in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt) ("REST API and bots").

## Contributing, security and license

- Issues and pull requests: [clone.hackerNewsDelta.com](https://github.com/se7enxweb/clone.hackerNewsDelta.com) for the site, [sevenx_hackerNewsDelta](https://github.com/se7enxweb/sevenx_hackerNewsDelta) for the design, and the diggClone repositories for the engine (see "Contributing" in [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt)). Commit messages start with `Added:`, `Updated:`, `Removed:` or `Renamed:`.
- Security: report privately to security@se7enx.com, as the site's [security page](https://hackernewsdelta.com/about/faq/security) asks.
- License: the software is free software under the GNU General Public License, version 2 or later (GPL-2.0-or-later). Content on hackernewsdelta.com is CC BY-SA 4.0 ([content license](https://hackernewsdelta.com/about/faq/license)).
- Credits: Hacker News Delta is an open website product project by 7x ([se7enx.com](https://se7enx.com)), built on diggClone and [Exponential](https://exponential.earth) (formerly eZ Publish), in the tradition of the Hacker News and digg style of social news.

## The diggClone network

- [hackernewsdelta.com](https://hackernewsdelta.com/) and its portal [clone.hackernewsdelta.com](https://clone.hackernewsdelta.com/).
- [digg.one](https://digg.one/) and its portal [clone.digg.one](https://clone.digg.one/), with the public demo [demo.digg.one](https://demo.digg.one).
- [slashnews.earth](https://slashnews.earth/) and its portal [project.slashnews.earth](https://project.slashnews.earth/).
- The network page: [clone.digg.one/network](https://clone.digg.one/network).

## Optional

- [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt): the complete diggClone reference (architecture, features, ranking, moderation, REST API, install, configuration, caching, request shield, xne, troubleshooting, FAQ, glossary).
- [Get diggClone](https://clone.digg.one/get-diggclone) and [Install and build](https://clone.digg.one/install-and-build) on the diggClone portal.
- [Exponential documentation](https://doc.exponential.earth).

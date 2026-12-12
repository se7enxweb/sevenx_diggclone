# diggClone

> diggClone is the free and open source social news engine behind digg.one: members submit links, digg (vote for) the stories they like, discuss them and decide together what reaches the front page. It is an Exponential 6.0.15 distribution with two extensions, sevenx_diggclone (design, lists, members, REST API) and sevenx_digg (votes, moderation), published on GitHub and Packagist under the GNU General Public License v2.0 or later. clone.digg.one is the project portal.

This file describes the diggClone software for language models and the people who use them: what it is, how it is built, how its lists are ranked, how to install, configure, cache, secure, upgrade and extend it, and where every part lives. Everything here is taken from the portal pages, the README files and changelogs of the repositories, and the code itself. Where a page of the portal or a file in a repository says more, it is linked.

- Generated: {{date}}, by `bin/php/llmstxt.php` of sevenx_diggclone from `doc/llms/clone.digg.one.md`.
- Current releases: sevenx_diggclone {{packagist:se7enxweb/sevenx_diggclone}}, sevenx_digg {{packagist:se7enxweb/sevenx_digg}}, the distribution se7enxweb/clone.digg.one {{packagist:se7enxweb/clone.digg.one}}, exp_request_shield {{packagist:se7enxweb/exp_request_shield}}, xne {{packagist:se7enxweb/xne}}.
- The news site that runs this software has its own file for readers: [digg.one/llms.txt](https://digg.one/llms.txt).

## Portal pages

- [Home](https://clone.digg.one/): what diggClone is and where to start.
- [About](https://clone.digg.one/about): what it is, why it exists, who it is for, how the project works in the open.
- [Features](https://clone.digg.one/features): stories and diggs, lists, categories, members, comments, moderation, light and dark mode, feeds, editing interface and REST API, with screenshots.
- [Algorithms](https://clone.digg.one/algorithms): how the engine ranks, counts and orders stories, the live order, and the security baseline.
- [Architecture](https://clone.digg.one/architecture): Exponential 6.0.15 with sevenx_diggclone and sevenx_digg, how a page is built, designs, one installation serving several sites, requirements.
- [Get diggClone](https://clone.digg.one/get-diggclone): every way to install with Composer or git, tested commands, the repositories, and how to contribute back.
- [Install and build](https://clone.digg.one/install-and-build): the short path from an empty server to a working site.
- [Network](https://clone.digg.one/network): the communities that run diggClone and their project portals.
- [Screenshots](https://clone.digg.one/screenshots): views of digg.one, the demo and the network, desktop and phone, light and dark.
- [Demo](https://clone.digg.one/demo): the public installation at demo.digg.one, rebuilt every night, with a demo account for the editing interface.
- [Contributing](https://clone.digg.one/contributing): issues, discussions, pull requests, stars and security reports.
- [License](https://clone.digg.one/license): GNU General Public License v2.0 or later, and what it covers.
- [Credits](https://clone.digg.one/credits): the people and projects behind diggClone and the story of how it began.

## Repositories and packages

| Package | What it holds | Source | Composer |
|---|---|---|---|
| se7enxweb/clone.digg.one | The distribution: Composer project, site settings, request shield rules, starter databases for PostgreSQL, MariaDB/MySQL and SQLite | [GitHub](https://github.com/se7enxweb/clone.digg.one) | [Packagist](https://packagist.org/packages/se7enxweb/clone.digg.one) |
| se7enxweb/sevenx_diggclone | Design "digg" and its companions, the story lists, category cards, spy, follow, members directory, top users, OPML, light and dark mode, the digg REST API provider | [GitHub](https://github.com/se7enxweb/sevenx_diggclone) | [Packagist](https://packagist.org/packages/se7enxweb/sevenx_diggclone) |
| se7enxweb/sevenx_digg | The vote datatype (ezdiggboxoption, "Digg SE"), the vote service and AJAX vote, story moderation, the contextual and digg modules | [GitHub](https://github.com/se7enxweb/sevenx_digg) | [Packagist](https://packagist.org/packages/se7enxweb/sevenx_digg) |
| se7enxweb/exponential | The Exponential kernel | [GitHub](https://github.com/se7enxweb/exponential) | [Packagist](https://packagist.org/packages/se7enxweb/exponential) |
| se7enxweb/exp_request_shield | The request shield, a web application firewall that decides every request before the kernel | [GitHub](https://github.com/se7enxweb/exp_request_shield) | [Packagist](https://packagist.org/packages/se7enxweb/exp_request_shield) |
| se7enxweb/xne | Exponential Network, the upgrade tool for Exponential installations | [GitHub](https://github.com/se7enxweb/xne) | [Packagist](https://packagist.org/packages/se7enxweb/xne) |

The distribution's composer.json also pulls in the extensions a full site uses, each a repository of the same name under github.com/se7enxweb and a package on Packagist: expui (administration interface components), ezwebin (website interface), ezflow (landing pages), ezstarrating (ratings), ezmultiupload (uploads), ezie (image editing), bcgooglesitemaps (sitemaps), xrowmetadata (metadata), autorss (feeds), recaptcha and hcaptcha (form protection), ezpm (private messages), ezprestapiprovider (REST), sevenx_themes_simple (the base theme the digg design builds on) and more. The require section of composer.json is the full list.

## What diggClone is

diggClone is a community news site, packaged so it installs like any other web application: one Composer command or one git clone, a starter database and a few settings. The same code runs digg.one every day; every improvement made for digg.one ships as a release of sevenx_diggclone or sevenx_digg, and the distribution pins the newest of them, so a new site starts from what runs on digg.one.

It is built around a few objects:

- Members sign up, submit stories, digg stories, write comments, and follow categories and other members.
- Stories are links, text posts, images, YouTube videos or Instagram posts, each filed in one category.
- Diggs are votes. A member diggs a story once; an undigg takes the digg back.
- Comments sit below every story, in collapsible threads on the story page.
- Categories are shelves for one topic, each with its own page, feed and follow button.
- Feeds and Spy are windows onto all of it: Atom feeds per site, category and member, an OPML list of the categories, and a live page of the newest diggs.

Who it is for:

- Communities that want their own front page for the news and links that matter to them.
- Developers who want to see how a social news engine works (ranking, voting, moderation and feeds) in readable PHP and templates.
- Site owners and agencies who need a social news site on a proven content platform, with an editing interface, roles and caching built in.
- Students and teachers: digg.one's [algorithm page](https://digg.one/about/algorithm) explains the engine with simple math, and the code shows the same ideas in practice.

A fresh installation looks like digg.one's design with its own diggClone name, wordmark and accent color; one settings file renames it.

## Architecture

diggClone is an Exponential 6.0.15 installation with two extensions that hold everything specific to social news. Everything else (the content model and content tree, versions and drafts, users, roles and policies, the template engine and design fallback, the view cache and HTTP cache, search, the REST layer, the editing interface, multisite siteaccesses, cronjobs and the upgrade tools) comes from the platform, so a diggClone site is a full content management system as well as a social network.

Layout of the distribution:

```
diggClone (Composer type "project")
+-- Exponential 6.0.15 kernel       kernel/, lib/, bin/, design/{standard,base,admin*}, settings/*.ini, doc/
+-- site files                      settings/override/, settings/siteaccess/, settings/request-shield/,
|                                   dba/diggclone.{postgresql,mysql}.sql, dba/diggclone.sqlite, config.php, .htaccess
+-- extensions (installed by Composer into extension/)
    +-- sevenx_diggclone            design "digg" and its companions, lists, category cards, spy, follow, members,
    |                               top users, OPML, dark mode, the REST API provider (sevenxDiggRestProvider)
    +-- sevenx_digg                 the vote datatype (ezdiggboxoption), DiggVoteService, the AJAX vote,
    |                               story moderation (diggmoderation), the contextual and digg modules
    +-- sevenx_themes_simple        the base theme the digg design builds on
    +-- exp_request_shield          the web application firewall
    +-- recaptcha, ezpm, ezstarrating, ezprestapiprovider, bcgooglesitemaps, bcwebsitestatistics,
        xrowmetadata, ezwebin, ezoe, ezjscore, ... (see composer.json)
```

How a page is built:

1. A request reaches the web server. If the request shield is on (it is as shipped), it decides the request first.
2. Exponential picks the siteaccess (the set of site settings) by host name.
3. The content tree holds categories, stories, pages and members as content objects of their classes.
4. Templates from sevenx_diggclone's designs render the page. A design falls back to the next one in its list, so a site overrides only what it needs.
5. sevenx_digg adds the vote attribute to stories and the modules for voting and moderation.
6. Exponential's view cache and template cache-blocks keep pages fast; a page cache in the web server (LiteSpeed's LSCache) or Exponential Velocity's response cache can sit in front for visitors who are not signed in.

### Siteaccesses

In the distribution:

| Siteaccess | Purpose | Default host | Design list |
|---|---|---|---|
| `clone` | the public site | `clone.digg.one` (change it to yours) | `digg`, `digg_account`, `ezwebin`, `standard`, `base` |
| `edit` | the administration | `edit.clone.digg.one` (change it to yours) | `sevenx_site_admin`, `admin3`, `admin2`, `admin` |
| `digg`, `sevenx_site_admin` | the settings the two above build on | not matched | |
| `base`, `mysite`, `plain` | kernel defaults | not matched | |

Siteaccesses are matched by host name (`[SiteAccessSettings] MatchOrder=host`, `HostMatchMapItems[]`). The public site uses a path prefix (`PathPrefix=digg`), so the content under the `digg` folder is served from the root of the host; `PathPrefixExclude[]` keeps `media` and `users` reachable.

On digg.one itself, one installation serves several sites: digg.one and this portal are two siteaccesses of the same installation, sharing the kernel, the extensions and the database, each with its own part of the content tree and its own design (the portal uses the design `clone`, which keeps digg.one's header and look and changes only what the portal needs). The public demo at demo.digg.one is a separate, fresh installation of the distribution.

### Designs

- `digg` (sevenx_diggclone): the page layout, header, mega menu of categories, sidebar, story cards, lists, spy, widgets, pager, footer and dark mode.
- `digg_account` (sevenx_diggclone): account pages, comments, the screenshot lightbox.
- `clone` (sevenx_diggclone): the project portal design on top of `digg`.
- `simple` (sevenx_themes_simple): the styles the digg design builds on.
- `ezwebin`, `standard`, `base`: the fallbacks of the platform.

### Data

- The database holds the content (categories, stories, comments, users), the votes (`digginfocollection` and the kernel's `ezinfocollection`), story reports (`digg_moderation_report`), follows (`category_follow`, `member_follow`), the search index and the URL aliases.
- `var/site/storage` holds uploaded images: category icons, the logo, story pictures.
- `settings/override` and `settings/siteaccess` hold the configuration; `settings/request-shield` the firewall rules.

## Content model

Every object of the site is a content object of a class in the content tree, which is why versions, permissions, caching and search work for them without extra code.

- `story`: a link story. Fields include title, short title, the story link, summary, body, tags, image and moderation (the report reasons), and the vote attribute.
- `youtube_video`, `instagram_video`: stories that embed a video or post; YouTube videos play on click from youtube-nocookie.com.
- `image`: picture stories in the images category.
- `comment`: comments below a story.
- `category` and `folder`: the categories (under the categories root) and the site's lists and pages (all, stories, top stories, about, tools).
- `user`: members, in user groups with roles and policies.

The vote attribute is the datatype `ezdiggboxoption` of sevenx_digg, shown in the class editor as "Digg SE". It is based on the kernel's option datatype and on information collection: option 0 is a digg, option 1 an undigg. Any class can carry it; to add a story type, give a class the "Digg SE" attribute and list it in `diggstats.ini [CategoryCards] StoryClasses[]` and `diggmoderation.ini [ModerationSettings] ClassList[]`.

Node numbers the lists use (the starter database's and digg.one's), set in `digg.ini [DiggSettings]`: the categories root 687 (`CategoryNodeID`), the "all" list 277 (`AllNodeID`), the popular stories list 707 (`StoriesNodeID`, also the front page through `IndexPage=/content/view/full/707`), top stories 709 (`TopStoriesNodeID`) and the main menu root 710 (`MenuRootNodeID`). A site that builds its own content tree sets them to its own nodes.

## Features

Everything below is part of the shipped code and settings, and runs on digg.one.

### Stories and voting

- Submit: a member opens a category and uses the "submit story" menu to post a link with a description, a text story, an image, a YouTube video or an Instagram post.
- Digg and undigg: every story shows its digg count and a "digg it" or "undigg" control (`content/datatype/collect/ezdiggboxoption.tpl`).
- One digg per member per story: digging again changes nothing; an undigg removes the digg.
- Voting without a page reload: with JavaScript, `digg_vote.js` sends the vote to ezjscore (`POST /ezjscore/call` with `ezjscServer_function_arguments=digg::vote` and the form's own fields). The answer is JSON (`{"ok": true, "status": "ok", "dugg": true, "count": 7, "message": "..."}`); the count and the link change in place and a short notice (`role="status"`) says what happened. `digg::state::<object id>` answers with the count and the reader's state without voting.
- Voting never depends on JavaScript: without it, or when the call fails, the vote form is posted and the page reloads. A vote is only taken from a POST, and a signed-in member's vote carries the form token (ezformtoken).
- Comments below every story, collapsed by default on the story page and opened by the reader.
- Star ratings (ezstarrating) on the content that has them.

### Lists

- Upcoming (`/all/upcoming`, which leads to `/all/(dir)/1`): every story, newest first. Voting starts here.
- Popular (the front page and `/stories`): stories liked by enough members while they are still new, most dugg first.
- All (`/all`): every story, sorted by diggs.
- Top stories (`/tools/top-stories`) and top users (`/tools/top-users`).
- Categories (`/c`): category cards with a filter and activity figures (stories, diggs, comments, active members, the latest and the top story of the week), and a page per category (`/c/<category>`).
- Spy (`/spy/overview`): the newest diggs as they happen.
- Live order: on the lists ordered by diggs, a digg made with JavaScript re-sorts the list in place. The page fetches a light copy of itself with the order the server now gives, and each story line glides to its new place; pagers and counts follow. Focus stays on the button that was used, a polite announcement says where the story went, and readers who prefer reduced motion see the lines simply take their place. Time-ordered lists (upcoming, spy) keep their order.

### Categories and following

- The starter database ships digg.one's category tree (news, world news, technology, science, programming, security, software, Linux and Unix, Exponential, images, videos and many more), each with an icon (`diggstats.ini [CategoryCards] Icon[<identifier>]`) and story counts on its card.
- Follow categories and members (`diggcat/follow`, `diggcat/followmember`); a member's followed categories are on "My categories" (`diggcat/my`) and followed members on "People I follow" (`diggcat/people`). `diggstats.ini [Follow] Enabled` switches following on or off.
- OPML: the list of every category's feed at `/diggcat/opml`, ready to import into a feed reader. It needs the `diggcat` module's read policy; the starter database grants it to members, and a site gives it to the Anonymous role to open it to visitors.

### Members and community

- Sign up at `/user/register` and sign in at `/user/login` with a password or a passkey, with optional two-step sign-in. Both are features of the Exponential kernel; two-step sign-in belongs to the web sign-in only, while the REST API uses its own API keys.
- With `[UserSettings] VerifyUserType=email` new accounts confirm their e-mail address, as on digg.one.
- Profiles list each member's submitted and dugg stories.
- Members directory at `/users/members` (`diggstats.ini [Members]`: root node, user class, page address, 30 per page).
- Top users (`/tools/top-users`): members ranked by the stories they submitted and the comments they wrote.
- Private messages between members (ezpm).

### Feeds and sitemaps

- Atom feeds: the site feed `/rss/feed/digg` (front page stories), `/rss/feed/all`, one feed per category (`/rss/feed/<category>`) and per member, all defined under RSS in the administration. Their links use the address the visitor came by, so they need no setting per installation.
- OPML of all category feeds at `/diggcat/opml`.
- `sitemap.xml` at the site root, generated by bcgooglesitemaps.
- Layout sets: every page also exists as a print version (`/layout/set/print/...`), as OPML (`/layout/set/opml/...`) and as an outline (`/layout/set/outline/...`), linked from the footer. robots.txt keeps crawlers away from the outline and OPML views.

### Design

- The same design as digg.one: design `digg` with its header, mega menu of all categories, sidebar, story cards, footer, widgets and pager.
- Light and dark mode on by default: a switch in the header, remembered in the browser; without a stored choice the site follows the system setting. Dark mode covers every page.
- Responsive layouts with a mobile menu, for phones, tablets and desktops.
- Fonts (Open Sans and Roboto) are served with the design (SIL Open Font License 1.1); story images load lazily, page scripts are deferred, and analytics loads after the page.
- Search with the kernel's built-in search engine.

### Developers and bots

- REST API at `/api/digg/v1` for members' own programs: list categories, read the newest stories, submit a story, digg and undigg, with scoped API keys. See "REST API and bots" below.

### Moderation

- "Moderate this story" on every story page: signed-in members report a story with one reason. Enough reports from different members trigger the action configured for the reason most of them chose; moderators get a mail with signed action links. See "Moderation" below.

### Platform features from Exponential 6.0.15

- The administration interface on its own host, with roles and policies, versioning, trash, URL aliases, URL wildcards, workflows and the setup tools.
- The request shield (exp_request_shield), a web application firewall that decides every request before the kernel.
- Exponential Velocity, the built-in application server, as an alternative to Apache, nginx or LiteSpeed.
- Cronjobs, an audit trail, image aliases, caching layers, mail preferences for members, and the full [Exponential documentation](https://doc.exponential.earth) in `doc/`.

## Ranking and promotion rules

Every rule below is read from the templates and classes of sevenx_diggclone and sevenx_digg. Ranking is sorting by a number: each list chooses which stories go in and what it sorts them by. The engine has no karma score, no vote weighting and no gradual decay of a story's score: a digg counts as one, and the only time rule is the age limit of the popular lists.

### Counting diggs

- A digg is an information collection of the story's vote attribute, option 0. An undigg (option 1) takes the member's digg back.
- One member, one digg per story: `DiggVoteService` refuses a second digg from the same voter ("You have already dugg this story.").
- Who may vote: a reader with read access to the story. Visitors who are not signed in may vote when `collect.ini [CollectionSettings] CollectAnonymousData` allows it for the class (digg.one allows it); they are told apart by their session.
- The count of a story is the number of diggs in its basket right now. Lists read the counts of a whole page of stories with one query (the template operator `diggclone_vote_counts`).

### The lists

| List | Address | Which stories | Sorted by |
|---|---|---|---|
| Upcoming | `/all/upcoming` (`/all/(dir)/1`) | every story (story, YouTube, Instagram) | time published, newest first |
| All | `/all` (`/all/(dir)/0`) | every story | diggs, most first; on a tie the newer story first |
| Front page and stories | `/`, `/stories` | stories with at least 3 diggs, published in the last 180 days | diggs, most first |
| Top stories | `/tools/top-stories` | link and YouTube stories with at least 3 diggs, published in the last 180 days | diggs, most first |
| A category | `/c/<category>` | that category's stories, taken 47 per page in order of publication (oldest first) | diggs, most first within the page; on a tie the newer story first |
| Top users | `/tools/top-users` | members | published stories submitted (top submitters) or comments written (top commenters) |
| Spy | `/spy/overview` | diggs | time, newest digg first |

Details:

- Popular means two things at once: at least 3 diggs (`$total_diggs|ge(3)`) and published within the last 15,552,000 seconds, which is 180 days (`$sixMonthsAgo`). A story that passes both is on the front page, `/stories` and top stories; within the list, the most dugg stories come first.
- Making room: a story never loses its diggs. When it is older than 180 days it leaves the popular lists and stays in its category, in All and on its submitter's profile for good.
- On the lists sorted by diggs, `(dir)/1` in the address turns the order around.
- Top users counts, per owner, the published objects of a class (`story` for top submitters, `comment` for top commenters) that have at least one location that is neither hidden nor invisible, in one grouped query (`fetch( 'diggstats', 'top_owners', ... )`, 50 shown). Order: the count, then the newest object, then the owner id, so the ranking is stable. The Anonymous user and the accounts in `diggstats.ini [Rankings] ExcludedUserIDs[]` and `ExcludedGroupNodeIDs[]` (admin and the Administrator users group by default) are left out.
- Spy shows the newest diggs with their story and category. The page polls `/spy/feed/<5-second bucket>`, a public response cached for 5 seconds (`Cache-Control: public, max-age=5`, also as `X-LiteSpeed-Cache-Control`), so every reader sees the same picture.

### A story's journey

1. Submit: a member files a story in a category.
2. Upcoming: it appears at once in its category and at the top of the upcoming list; stories are not reviewed first.
3. Diggs add up: each digg adds one.
4. Popular: with 3 diggs or more while it is younger than 180 days, it joins the front page, `/stories` and top stories, most dugg first.
5. Making room: newer popular stories push older ones down the list, and after 180 days a story leaves the popular lists; it is never lost.

## Moderation

Story moderation is part of sevenx_digg (`diggmoderation` module, `DiggModerationService`, `DiggModerationPolicy`).

- Stories appear at once, without review. The community diggs good stories and reports rule-breaking ones.
- A story's full view includes `design:diggmoderation/form.tpl`. A signed-in member reports the story with one reason; the form posts to `diggmoderation/report` with the form token. Visitors who are not signed in are asked to sign in.
- Reasons (`[ModerationSettings] ReasonList[]`, from the class's `moderation` attribute): spam, inappropriate, off-topic and poor quality.
- One report per member and story, kept in `digg_moderation_report`, apart from the votes. A member cannot report a story of their own.
- When reports from `Threshold` different members (4 as shipped and on digg.one) are open on a story, the reason with the most reports decides (on a tie, the one listed first in `ReasonList`), with the action of its `[Reason_<identifier>]` block:
  - `move`: the story moves under `MoveTargetNodeID` (as shipped: spam, to the site's ads category); it stays on every list.
  - `hide`: the story is hidden until a moderator unhides it (as shipped: inappropriate).
  - `demote`: the story moves under `MoveTargetNodeID` when one is set, otherwise it is only flagged (as shipped: poor quality).
  - `flag`: nothing changes; a moderator decides (as shipped: off-topic).
- While an action is in force, no further action is taken on the story. Every change goes through the kernel's content operations (move, hide, delete to the trash), so workflows, the search index and the caches follow, and the list cache-blocks and a LiteSpeed page cache are refreshed.
- The moderator (`[MailSettings] Receiver`, else `site.ini AdminEmail`) gets a mail for every action and for the first report on a story (`FirstReportMail`): an HTML part with the story card (picture, title, category, submitter, the reports per reason as bars, the action and its time) and a plain-text part.
- The mail's buttons (Revert, Move to category, Hide or Unhide, Delete to trash, Disable submitter, Open in admin) are signed links: HMAC-SHA256 under `[TokenSettings] Secret` over action, node, operation, expiry and a nonce. A link only opens a confirmation page, so a mail scanner that fetches links changes nothing. The operation runs only for a signed-in user with the policy `diggmoderation/act`, when the signature verifies, the link has not expired (`TTL`, 7 days) and it was not used before. Without a secret the mail has no action links.
- The administration view `diggmoderation/list` (policy `diggmoderation/act`) lists the actions with their reports, lets a moderator revert or change them, and shows the stories with open reports below the threshold.
- Member-facing policy, outcomes (removal or hiding, a warning, suspension or closure of an account) and appeals: digg.one's [moderation policy](https://digg.one/about/moderation), shipped in the starter database as an example to review.

## REST API and bots

diggClone welcomes bots that act for a member, with the member's own rights. The member guide with examples in bash, Python, Node.js and PHP is [digg.one/about/rest](https://digg.one/about/rest); the same guide is in the code as [doc/build-your-own-agent.md](https://github.com/se7enxweb/sevenx_diggclone/blob/main/doc/build-your-own-agent.md).

Base address: `https://<site>/api/digg/v1`. Every call sends `Authorization: Bearer <key>`; answers are JSON.

| Method and path | Scope | What it does |
|---|---|---|
| `GET /categories` | `read` | the categories, each with a `canSubmit` flag |
| `GET /stories` | `read` | the newest stories; optional `category`, `limit` (1 to 50, default 20), `offset` |
| `POST /story/submit` | `publish` | submit a story: `title` (3 to 255 characters), `url` (http or https), `category`, `description` (1 to 5000 characters); answers 201 |
| `POST /story/{objectId}/digg` | `vote` | digg a story; digging again changes nothing |
| `POST /story/{objectId}/undigg` | `vote` | take the digg back |

- Errors: 400 invalid fields (with a list of what to fix), 401 missing, wrong, expired or revoked key, 403 missing scope or no access to the category, 404 not found, 405 wrong method, 429 too fast.
- API keys: members create keys on their account page (`/user/edit`, then `/apikey/list`) with a name, the scopes it may use (`read`, `publish`, `vote`) and a lifetime. A key starts with `expk_`, is shown once, and can be revoked at any time; a revoked key answers 401 at once. Only a salted hash of a key is stored.
- The provider is on by default: `settings/override/rest.ini.append.php` registers `ProviderClass[digg]=sevenxDiggRestProvider` and maps the routes to scopes (`RouteScopes[sevenxDiggRestController_submit]=publish`, `..._digg=vote`, `..._undigg=vote`; `Scopes[vote]=contextual/read`). The Member role of the starter database may create keys with the three scopes. To turn the API off, remove the provider line or the policy, then clear the caches. `[Authentication] RequireHTTPS=enabled` keeps the API on HTTPS.
- Code: `classes/rest/sevenxdiggrestprovider.php`, `sevenxdiggrestcontroller.php` and `sevenxdiggrestviewcontroller.php` in sevenx_diggclone.
- Rules for bots, as digg.one states them: go slowly (about one call a second; digg.one answers 429 after about 120 calls a minute from one address, and one key may make at most 120 calls a minute), send a `User-Agent` that names the bot, post only real and useful stories, never spam, and revoke a leaked key at once. A story posted through the API may start as pending until it is approved.
- The kernel's own REST API (`/api/ezp/v1/...`, ezprestapiprovider) is available as well for content reading.

## Requirements

| | Recommended | Also supported |
|---|---|---|
| PHP | 8.5 | 8.0 to 8.4 (the kernel also runs on 7.4) |
| Database | PostgreSQL 13 or later (the dump is tested on PostgreSQL 19) | MariaDB 10.5 or later, MySQL 8; SQLite 3 for a quick local try |
| Web server | Apache 2.4 with mod_rewrite, or Exponential Velocity | nginx, LiteSpeed and OpenLiteSpeed, Caddy, FrankenPHP, IIS |
| Tools | Composer 2 and git | |

- PHP extensions: dom, libxml, mbstring, pcre, json, iconv, reflection, session, spl, simplexml, gd or ImageMagick, curl, openssl, intl, and the database's own (pgsql, mysqli or sqlite3).
- Mail: a local sendmail or an SMTP server, for registration, password and moderation mail.
- Cron or systemd timers for the kernel's cronjobs.
- Disk: about 1.5 GB for the code with all packages (about 1.9 GB after a Composer install from archives), plus room for uploads and caches.
- Exponential supports further databases (Oracle, MongoDB, Microsoft SQL Server); see [database support](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/help/database-support.md).

## Installation

The full guide is the [distribution README](https://github.com/se7enxweb/clone.digg.one#readme); the portal has [Get diggClone](https://clone.digg.one/get-diggclone) (every method, tested) and [Install and build](https://clone.digg.one/install-and-build) (the short path). Replace `example.com`, `/var/www/diggclone` and `www-data` with your own host, directory and PHP user.

### 1. Get the code

```bash
composer create-project se7enxweb/clone.digg.one /var/www/diggclone          # the latest release
composer create-project se7enxweb/clone.digg.one /var/www/diggclone {{packagist:se7enxweb/clone.digg.one}}    # a fixed version
composer create-project se7enxweb/clone.digg.one mysite dev-main --prefer-source --keep-vcs   # main, every package a git clone
git clone https://github.com/se7enxweb/clone.digg.one.git /var/www/diggclone && cd /var/www/diggclone && composer install
```

Run Composer as the site's user, not as root: as root in a script Composer turns plugins off, and without the installer plugin the extensions would not reach the `extension/` folder. `--prefer-source` fetches every package as a git clone (about 12 GB with all history); `--prefer-dist` uses archives (about 1.9 GB). `composer reinstall se7enxweb/sevenx_digg --prefer-source` turns one extension into a git working copy.

### 2. Create the database and load the starter dump

The starter database holds digg.one's category tree, generic about pages, made-up demo stories, comments and votes, the classes, roles and sections, and a search index. It carries no personal data and no keys.

| Engine | Dump |
|---|---|
| PostgreSQL (recommended) | `dba/diggclone.postgresql.sql` (plain SQL for psql; uses the pgcrypto extension) |
| MariaDB / MySQL | `dba/diggclone.mysql.sql` (utf8mb4) |
| SQLite 3 | `dba/diggclone.sqlite`, and its text dump `dba/diggclone.sqlite.sql` |

```bash
psql -h localhost -U diggclone -d diggclone -v ON_ERROR_STOP=1 -f dba/diggclone.postgresql.sql
mysql -u diggclone -p diggclone < dba/diggclone.mysql.sql
```

A database made from these dumps already has the follow and moderation tables. Any other database needs them once: `extension/sevenx_diggclone/sql/{mysql,postgresql}/category_follow.sql` and `member_follow.sql`, `extension/sevenx_digg/sql/digginfocollection-schema.sql` and `diggmoderation-schema.sql` (PostgreSQL versions under `sql/postgresql/`; every statement can run again).

### 3. Database connection

`cp settings/override/site.ini-dist settings/override/site.ini`, then put the database type, server, name, user and password in `[DatabaseSettings]`. The file is in .gitignore, so the password never reaches a commit.

### 4. Host names

In `settings/override/site.ini.append.php` map your two host names to the public site and the administration:

```ini
[SiteAccessSettings]
MatchOrder=host
HostMatchMapItems[]
HostMatchMapItems[]=example.com;clone
HostMatchMapItems[]=edit.example.com;edit
```

Then set `SiteURL`, the site name and the mail addresses in `settings/siteaccess/clone` and `settings/siteaccess/edit`, and the administration host in the request shield's `settings/request-shield/exponential-admin-host.rules`.

### 5. Form-token secret

Give the site its own `[HTMLForms] Secret` (for example from `openssl rand -hex 32`) in `settings/override/site.ini.append.php`.

### 6. Web server

- Apache 2.4: point both host names at the installation directory with `AllowOverride All`; the included `.htaccess` holds the rewrite rules. Run PHP through PHP-FPM.
- Exponential Velocity: `php bin/php/console exp:velocity start --engine=php` for a first look; as a service for production. Velocity does not read `.htaccess` and does not need it.
- nginx: the kernel's example `doc/eng-us/examples/web-servers/nginx.conf`; no diggClone-specific rules are needed.
- LiteSpeed reads the included `.htaccess`; OpenLiteSpeed needs the rules in its virtual host (`litespeed.md`, `openlitespeed-vhost.conf`). With the LiteSpeed page cache, see "Caching" below.
- Short addresses are URL wildcards in the starter database, so they work on every server and on Velocity: `/all/upcoming` and `/all/upcomming` lead to `/all/(dir)/1`, `/news` to `/c/news` (Setup > URL wildcards in the administration; `[URLTranslator] WildcardTranslation=enabled`, the kernel's default). The included `.htaccess` also sends `/all` to `/all/(dir)/0` on Apache and LiteSpeed.

### 7. File permissions

The PHP user writes to `var/` (caches, logs, uploads, the request shield's state) and, on first use, to `settings/override/` (audit keys and the mail-preferences secret the kernel generates):

```bash
chown -R www-data:www-data var settings/override
find var settings/override -type d -exec chmod 2775 {} +
find var settings/override -type f -exec chmod 0664 {} +
```

### 8. Autoloads, caches and a check

```bash
php bin/php/ezpgenerateautoloads.php -e
php bin/php/ezcache.php --clear-all
php bin/php/console exp:upgrade:status     # nothing pending, nothing failed
```

### 9. Cronjobs

See "Cron jobs" below.

### 10. First sign-in

Open `https://edit.example.com/`, sign in as `admin` with the starter password `publish`, and change it at once: `php bin/php/console exp:resetuserpassword -u admin -g -l 24` (`-g` generates a password of the given length and prints it once). Create a personal administrator account and keep `admin` for emergencies.

### First steps after installing

1. Set up mail (`[MailSettings]`: `Transport=sendmail`, or `Transport=SMTP` with server, port, `tls`, user and password; `AdminEmail`, `EmailSender`).
2. Turn on reCAPTCHA with your own keys in `settings/override/recaptcha.ini.append.php` (`[Keys] PublicKey`, `PrivateKey`), then remove the policy `recaptcha/bypass_captcha` from the Anonymous role. It ships off because no keys are set; until then registration and comments are protected by the request shield and the form tokens.
3. Review the request shield in the administration (Setup > Request shield).
4. Remove or replace the demo stories, comments and members: they are ordinary content and user accounts, and the demo members have no usable password.
5. Replace the placeholder legal pages `/about/terms` and `/about/privacy-policy` with your own, reviewed for your jurisdiction, and review `/about/moderation`.
6. Rename the site (see "Theming and rebranding").
7. Analytics, optional: `settings/override/bcwebsitestatistics.ini.append.php`, `[BCWebsiteStatisticsSettings] Urchin=<measurement id>` (ships empty).

## Configuration reference

Each setting goes in `settings/override/<file>` (every siteaccess) or `settings/siteaccess/<siteaccess>/<file>`. Settings that templates read are compiled into them, so after a change clear the INI, template and template-block caches:

```bash
php bin/php/ezcache.php --clear-tag=ini
php bin/php/ezcache.php --clear-tag=template
php bin/php/ezcache.php --clear-id=template-block
```

### site.ini

| Block | Setting | Distribution value | Meaning |
|---|---|---|---|
| `[DatabaseSettings]` | `Server`, `Port`, `User`, `Password`, `Database` | in `settings/override/site.ini` | the database connection |
| `[SiteAccessSettings]` | `MatchOrder`, `HostMatchMapItems[]` | `host`; `clone.digg.one;clone`, `edit.clone.digg.one;edit` | which host serves which siteaccess |
| `[SiteSettings]` | `DefaultAccess`, `SiteList[]` | `clone`; `clone`, `edit` | the default siteaccess |
| `[SiteSettings]` (clone) | `SiteName`, `SiteURL`, `SiteDescription`, `MetaDataArray[]` | diggClone | name, host and metadata of the public site |
| `[SiteSettings]` (clone) | `IndexPage`, `DefaultPage`, `RootNodeDepth` | `/content/view/full/707`, `2` | the front page (the popular stories list) |
| `[SiteAccessSettings]` (clone) | `PathPrefix`, `PathPrefixExclude[]` | `digg`; `media`, `users` | the content folder served at the root |
| `[DesignSettings]` (clone) | `SiteDesign`, `AdditionalSiteDesignList[]` | `digg`; `digg_account`, `ezwebin`, `standard`, `base` | the design stack |
| `[ExtensionSettings]` | `ActiveExtensions[]` | see the file | active extensions |
| `[MailSettings]` | `Transport`, `AdminEmail`, `EmailSender` | `sendmail` | mail |
| `[UserSettings]` | `RegistrationEmail`, `VerifyUserType` | | where registrations are reported; account verification |
| `[HTMLForms]` | `Secret` | set it yourself | the form-token secret |
| `[Session]` | `SessionNameHandler` | `custom` | the kernel's `eZSESSID` session cookie instead of PHP's `PHPSESSID` |
| `[DebugSettings]` | `DebugOutput` | `disabled` | debug output, for development copies only |
| `[TemplateSettings]` | `TemplateCache` | `enabled` | template compilation cache |

### diggbrand.ini (sevenx_diggclone, since 1.1.15)

`[BrandSettings]`, override in `settings/override/diggbrand.ini.append.php`. The extension's defaults are digg.one's own output; the distribution sets the diggClone brand.

| Setting | Extension default | Distribution | Meaning |
|---|---|---|---|
| `Name` | `digg.one` | `diggClone` | the site's name in running text: footer copyright, search page, introduction box, sign-up page, API keys box |
| `ShortName` | `digg` | `diggClone` | "about ...", "New Stories on ...", "E-mail from ..." |
| `WhatsTitle` | `What's Digg?` | `What's diggClone?` | the heading of the introduction box |
| `FooterTagline` | `Digg [Sigma]` | `diggClone` | the words before "Powered by diggClone and Exponential" |
| `LogoType` | `image` | `wordmark` | `image` draws `LogoImage`; `wordmark` draws the diggClone mark in the accent color with `WordmarkText` |
| `LogoImage`, `LogoImageWidth`, `LogoImageHeight`, `LogoAlt` | `digg-transparent.webp`, 1508, 622, `digg [Sigma]` | unused | an image logo from a design's images folder |
| `WordmarkText` | `diggClone` | `diggClone` | the text of the wordmark (also as a file: `design/digg/images/diggclone-wordmark.svg`) |
| `Accent` | `default` | `default` | `default` (digg's blues), `green`, `teal`, `orange`, `purple` or `red`, each for light and dark mode; written into `html[data-digg-accent]` |

### digg.ini

`[DiggSettings]` in `settings/override/digg.ini.append.php`: `CategoryNodeID` (687), `AllNodeID` (277), `StoriesNodeID` (707), `TopStoriesNodeID` (709), `MenuRootNodeID` (710). The node ids match the starter database.

### sevenx_digg.ini

`[VoteSettings]` in `settings/override/sevenx_digg.ini.append.php`:

| Setting | Shipped | Meaning |
|---|---|---|
| `FrontPageNodeID`, `CategoriesNodeID` | empty (digg.one: 707, 687) | where a vote leads back to and where the count links; empty means "/" and the story's votes page |
| `NoticeURL` | empty | where "undigg" leads without JavaScript (empty: "#") |
| `AjaxVote` | `enabled` | vote without a page reload |
| `LiteSpeedPurge` | `enabled` | after a vote, send `X-LiteSpeed-Purge` for the pages that show it |
| `LiteSpeedPurgePaths[]` | empty (digg.one: `/stories`, `/tools/top-stories`, `/c`, `/all/(dir)/0`, `/all/(dir)/1`) | listing pages to purge as well after a vote or a moderation action; exact paths, no query strings |
| `LiteSpeedPurgeTags[]` | empty | tags to purge as well (`tag=<name>`), for responses that carry `X-LiteSpeed-Tag` |

### diggstats.ini (sevenx_diggclone)

| Block | Settings | Meaning |
|---|---|---|
| `[CategoryCards]` | `RootNodeID` (687), `StoryClasses[]` (story, youtube_video, instagram_video), `CommentClass` (comment), `DefaultIcon`, `Icon[<category>]` | the category cards, what counts as a story, and the icons |
| `[Members]` | `RootNodeID` (12), `UserClass` (user), `PageURL` (`/users/members`), `PageLimit` (30) | the members directory |
| `[Rankings]` | `ExcludedUserIDs[]` (14), `ExcludedGroupNodeIDs[]` (13) | accounts left out of top users |
| `[Follow]` | `Enabled` (true) | following categories and members |

### diggmoderation.ini (sevenx_digg)

| Block | Settings (shipped) | Meaning |
|---|---|---|
| `[ModerationSettings]` | `Moderation` (enabled), `Threshold` (4), `ReasonList[]` (spam, inappropriate, offtopic, poorquality), `ClassList[]` (story, youtube_video, instagram_video), `ReasonAttribute` (moderation), `LiteSpeedPurge` (enabled) | what can be reported, for which reasons, and when an action runs |
| `[MailSettings]` | `Receiver`, `FirstReportMail` (enabled), `SiteURL`, `AdminURL` | the moderator's mail |
| `[TokenSettings]` | `Secret`, `TTL` (604800, 7 days) | signing of the action links |
| `[Reason_<id>]` | `Name`, `Action` (move, hide, demote, flag), `MoveTargetNodeID` | what a reason does |
| `[MoveSettings]` | `CategoriesNodeID`, `CategoryClassList[]` (folder, category) | the categories offered when moving a story |

The secret belongs only in `settings/override/diggmoderation.ini.append.php`.

### Other files in settings/override

- `recaptcha.ini.append.php`: `[Keys] PublicKey`, `PrivateKey`; `[Display] Theme`; `[PublishSettings] NewObjectsOnly`.
- `bcgooglesitemaps.ini.append.php`: `[BCGoogleSitemapSettings] SitemapRootNodeID`, `Protocol`, `Filename`.
- `bcwebsitestatistics.ini.append.php`: `[BCWebsiteStatisticsSettings] Urchin` (analytics id).
- `design.ini.append.php`, `ezjscore.ini.append.php`: the stylesheets and scripts of the design, packed by ezjscore with the file time in their names.
- `rest.ini.append.php`: REST providers, authentication and API key scopes.
- `content.ini.append.php`, `collect.ini.append.php`: content and information collection (votes, forms; `CollectAnonymousData`).
- `viewcache.ini.append.php`: smart view-cache clearing.
- `ezxml.ini.append.php`, `ezoe_attributes.ini.append.php`: rich text.
- `image.ini.append.php`, `i18n.ini.append.php`, `menu.ini.append.php`: images, character set, administration menu.

## Cron jobs

The kernel's cronjobs index content, publish and unpublish on schedule, send notifications, refresh feeds and clean up. The example crontab is `exponential.cron`:

```bash
# as the PHP user (crontab -u www-data -e)
35 6 * * *         cd /var/www/diggclone && php runcronjobs.php -q 2>&1
20 5 * * 1         cd /var/www/diggclone && php runcronjobs.php -q infrequent 2>&1
0,15,30,45 * * * * cd /var/www/diggclone && php runcronjobs.php -q frequent 2>&1
```

With systemd timers, one templated service runs a part (`diggclone-cron@.service`, `ExecStart=/usr/bin/php runcronjobs.php -q %i`, `User=www-data`, `WorkingDirectory=/var/www/diggclone`), with `diggclone-cron@frequent.timer` (`OnCalendar=*:0/15`) and `diggclone-cron@infrequent.timer` (`OnCalendar=Mon *-*-* 05:20`); the main set has its own `diggclone-cron-main.service` and `.timer` (`OnCalendar=*-*-* 06:35`), all `Persistent=true`. The administration shows what runs under Setup > Cronjobs, and `php runcronjobs.php --list` lists the parts.

## Caching

diggClone keeps pages fast for signed-in members too, and never shows one member's data to another.

- Template cache and view cache are enabled. Full views are kept in the view cache per set of roles: 5 minutes for visitors who are not signed in, an hour for signed-in readers (`cache_ttl` set in the list templates).
- Story lists, story pages and the header are kept in cache-blocks keyed on the reader's roles and signed-in state, never on the member, and on `fetch( 'contextual', 'vote_version' )`, a version that every vote raises; category pages also key on `fetch( 'diggstats', 'version' )`.
- What differs per member is filled in after the cache: the page carries markers, and the template operator `diggclone_page_state` fits every vote widget to the reader (one query for the page) and fills in the member's own header links. The pagelayout applies it to the header and the module result, outside every cache-block. `php tests/page-state.php` checks the markers without a database.
- A vote refreshes what shows it: the story's view caches, the vote version the lists' cache-blocks are keyed on, and the member pages (`DiggVoteService::afterVote`).
- LiteSpeed (LSCache): with `LiteSpeedPurge=enabled` (the default in sevenx_digg.ini and diggmoderation.ini), a vote or a moderation action sends `X-LiteSpeed-Purge` for the story, its parents, the front page, the votes page and the member pages, plus `LiteSpeedPurgePaths[]` and `LiteSpeedPurgeTags[]`, and after a move the story's old address. A page cache in LiteSpeed is set up in `.htaccess`: digg.one keeps a page only for its own host, only for GET or HEAD without a query string, only for visitors without any cookie other than analytics ones and the kernel's session cookie after sign-out, never for module views that differ per visitor or start a session (user, notification, ezjscore, spy, rss, contextual, edit and the like); a request that may belong to somebody never looks a stored page up. digg.one keeps the front page and listings 10 minutes, member and print pages 24 hours and the rest an hour. The kernel's guide is [litespeed-page-cache.conf](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/examples/web-servers/litespeed-page-cache.conf).
- Exponential Velocity keeps the application loaded between requests and has its own response cache ([Velocity engines](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/bc/6.0/velocity-engines.md)).
- Static cache is disabled (`StaticCache=disabled`): a community site changes with every vote.
- Stylesheets and scripts are packed by ezjscore with their modification time in the file name, so browsers fetch a changed file at once; after a stylesheet change clear the template-block cache.
- Enable OPcache in PHP with enough memory for the kernel and the extensions.

## Request shield

exp_request_shield is a filter in front of the site. It decides every request before the kernel starts, for a few microseconds per request, under Apache or nginx with PHP-FPM and under Velocity, before the HTTP cache's early exit, so cached pages are protected too. The distribution installs it in enforce mode, switched on with one line in `config.php`, with rules in `settings/request-shield/` (`request-shield.rules` includes `exponential.rules` for the public site and `exponential-admin-host.rules` for the administration host).

What it does as installed:

- Scanner requests (`/wp-login.php`, `/.env`, backup archives) and internal files (`settings/`, `var/.../cache`, `*.tpl`) answer 404 before the kernel starts.
- System views such as `/content/view/full/2` and administration modules answer 404 on the public site; pages are reached by their address.
- A POST to a page that takes no form answers 405; a form posted from another website 403.
- The sign-in, registration and password forms get a short browser check first; contact forms, comments and newsletter sign-up once per half hour; more than 10 searches or 120 pages a minute, or 3000 image aliases a minute, get the browser check.
- SQL, script or path attacks in the query or headers answer 403; an unknown host name 404; networks on Spamhaus DROP and abuse.ch Feodo 403.
- Google, Bing and AI crawlers verified by their published addresses are welcome and never get the browser check.
- The installation's own requests (the preloader, address checks after an upgrade) are signed (`X-Exp-Self`, an HMAC) and pass.

The administration has Setup > Request shield: Pause, Enforce, Monitor and Off switches, a dashboard of decisions per hour and the rules that decided most, the log by period and decision, and the rule files with a compile check. Every decision names its rule. To pause it at once, create `var/request-shield/PAUSED`. The library's command line is `bin/request-shield check|test|trace|replay|show`. Repository: [exp_request_shield](https://github.com/se7enxweb/exp_request_shield).

## Security checklist

- The `admin` password is changed and administrators sign in with personal accounts.
- `[HTMLForms] Secret` and the diggmoderation `[TokenSettings] Secret` are your own random values.
- reCAPTCHA keys are set for registration and comments.
- `settings/override/site.ini` (the database password) is readable only by the PHP user and kept out of git.
- HTTPS on both hosts, HTTP redirected; the REST API requires HTTPS.
- `[DebugSettings] DebugOutput=disabled`, as shipped.
- The request shield is in enforce mode, as shipped, and you have looked at its dashboard.
- Only `index.php` and the entry points the rewrite rules allow are reachable; the included `.htaccess` answers 404 for dot files and for PHP files below the root.
- The administration host is protected further where possible (an IP allow list or HTTP authentication in front of it).
- Mail works (register a test account) and the cronjobs run.
- Every form, including the digg form for signed-in members, carries a signed form token, so a vote or an edit cannot be forged from another site. Bots act as their member, with that member's permissions only.
- The kernel's [security hardening guide](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/help/security-hardening.md) covers the rest.

Backups: the database (`pg_dump`, or `mysqldump --single-transaction --routines --triggers`) and the files that are not in git (`var/site/storage`, `settings/override`, `settings/siteaccess`, `settings/request-shield`, your own design). Keep copies off the server and test a restore now and then.

## Theming and rebranding

Rebrand in three places, then clear the INI, template and template-block caches:

1. `settings/override/diggbrand.ini.append.php`: `Name`, `ShortName`, `WhatsTitle`, `FooterTagline`, `WordmarkText` and `Accent`; for an image logo `LogoType=image` with `LogoImage`, `LogoImageWidth`, `LogoImageHeight` and `LogoAlt`.
2. `settings/siteaccess/clone/site.ini.append.php`: `[SiteSettings] SiteName`, `SiteURL`, `SiteDescription`, `MetaDataArray[...]`.
3. Content in the administration: the welcome text above the story list (the stories list's short description), the about pages, the legal pages and the category descriptions.

Your own design: keep the shared design untouched so it stays upgradable with Composer, and put changes in a design of your own placed first in the list:

```ini
# settings/siteaccess/clone/site.ini.append.php
[DesignSettings]
SiteDesign=mysite_theme
AdditionalSiteDesignList[]
AdditionalSiteDesignList[]=digg
AdditionalSiteDesignList[]=digg_account
AdditionalSiteDesignList[]=ezwebin
AdditionalSiteDesignList[]=standard
AdditionalSiteDesignList[]=base
```

A template in `design/mysite_theme/templates/` with the same path as one in sevenx_diggclone's `design/digg/templates/` replaces it; a new template path needs the template-override cache cleared.

Stylesheets and scripts: `settings/override/design.ini.append.php` lists the design's main files (`[StylesheetSettings] CSSFileList[]`, `[JavaScriptSettings] JavaScriptList[]`) and `settings/siteaccess/clone/design.ini.append.php` the digg design's own (`FrontendCSSFileList[]`, `FrontendJavaScriptList[]`: digg_theme.css, digg_widgets.css, digg_category_cards.css, digg_top_users.css, digg_comments.css, digg_lightbox.css with their scripts). Add your file at the end and put it in your design's `stylesheets/` folder. Keep templates free of inline styles; CSS belongs in the design's stylesheets.

Colors and dark mode: beyond `Accent`, the digg design reads design tokens: `--dg-*` (page, surface, ink, links, the toggle) in `digg_theme.css`, `--dw-*` in `digg_widgets.css`, `--dc-*` in `digg_category_cards.css`, and `--digg-vote-status-bg` and `--digg-vote-status-fg` for the vote notice (`digg_vote.css`). The mode is `html[data-digg-theme]` = `light` or `dark`:

```css
:root { --dg-link: #b00020; }
html[data-digg-theme="dark"] { --dg-link: #ff8a80; }
```

Category icons: `diggstats.ini [CategoryCards] Icon[<category identifier>]=<file>`; add your own images in your design's `images` folder.

The network shows what the theming reaches: digg.one, ./SlashNews and Hacker News Delta each run diggClone with their own look.

## Upgrading with xne

Upgrade a diggClone installation with [xne](https://github.com/se7enxweb/xne) (Exponential Network), the upgrade tool for Exponential installations. It detects the installation, plans the upgrade, makes a verified backup of the database and of every file that will change, applies the upgrade (kernel, extensions, database steps, autoloads, caches), checks the result, and rolls everything back by itself when a step fails.

```bash
# install once per server, at the newest release tag
sudo git clone https://github.com/se7enxweb/xne.git /opt/xne
cd /opt/xne && sudo git checkout "$(git tag -l 'v*' --sort=version:refname | tail -1)"
sudo ./install.sh --apply

xne detect  --root=/var/www/diggclone
xne traps   --root=/var/www/diggclone
xne plan    --root=/var/www/diggclone --json
xne upgrade --root=/var/www/diggclone --dry-run
xne upgrade --root=/var/www/diggclone
xne upgrade --root=/var/www/diggclone --package=se7enxweb/sevenx_diggclone:<version>   # one extension
xne backups  --root=/var/www/diggclone
xne rollback --root=/var/www/diggclone <backup id> --dry-run
xne rollback --root=/var/www/diggclone <backup id>
```

After an upgrade, `php bin/php/console exp:upgrade:status` shows what the kernel applied; the kernel's [update guide](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/UPDATE.md) explains the steps xne runs. Without xne: from git, `git pull` (or a newer tag), `composer install`, then `php bin/php/ezcache.php --clear-all`; from Composer only, `composer update` and the caches.

## Troubleshooting

- A blank page or an error 500: read `var/log/error.log` and `var/site/log/`. Most often the database connection in `settings/override/site.ini`, or the autoloads: run `php bin/php/ezpgenerateautoloads.php -e` and clear the caches.
- "Fatal error: Class ... not found": regenerate the autoloads, then `php bin/php/console exp:checkclasses` lists classes that cannot load.
- The wrong siteaccess answers: compare `HostMatchMapItems[]` with the host name the browser sends, then `php bin/php/ezcache.php --clear-tag=ini`.
- Every content page is a 404: the `PathPrefix=digg` of the public siteaccess needs the `digg` folder of the starter database; if it was renamed, change `PathPrefix`.
- A settings change has no effect: clear the INI cache (`--clear-tag=ini`); settings read by templates also need `--clear-tag=template` and `--clear-id=template-block`.
- A stylesheet change has no effect: clear the template-block cache and reload the browser without its cache.
- Votes do not count: the vote form must post with its form token (`[HTMLForms] Secret` set, ezformtoken active), and the request shield must not refuse the post (its dashboard shows refusals). Visitors who are not signed in can only vote when `CollectAnonymousData` allows it.
- An old vote count on a list behind LiteSpeed: `LiteSpeedPurge=enabled` and the listing addresses in `LiteSpeedPurgePaths[]`.
- Registration mail does not arrive: check `[MailSettings]`, the server's mail log, and that `EmailSender` is an address the server may send as.
- The follow buttons or moderation fail: the extension tables are missing (a database not made from the included dumps); create them from the `sql/` folders of sevenx_diggclone and sevenx_digg.
- "Permission denied" in `var/`: the PHP user must own `var/` and `settings/override/`.
- The administration answers 404 for `/content/view/full/2` or `/setup/...`: the request shield does not know the administration host yet; set it in `settings/request-shield/exponential-admin-host.rules`.
- The request shield blocks something it should not: create `var/request-shield/PAUSED` to pause it at once, then read its log and its troubleshooting guide.
- Moderation mail has no action buttons: `[TokenSettings] Secret` is empty.

Useful commands:

```bash
php bin/php/console exp:upgrade:status          # kernel and database steps
php bin/php/console exp:checkclasses            # classes that cannot be loaded
php bin/php/ezcache.php --clear-all             # every cache
php runcronjobs.php --list                      # cronjob parts
php extension/sevenx_digg/tests/run.php         # vote and moderation tests, no database needed
php extension/sevenx_diggclone/tests/page-state.php
```

## FAQ

- Is diggClone the same software as digg.one? Yes. digg.one runs the same kernel and the same shared design and extensions; the distribution adds site settings, brand settings and a clean starter database so a copy runs out of the box with its own name.
- Is the distribution the clone.digg.one website? No. The repository se7enxweb/clone.digg.one is the distribution; the site clone.digg.one is a section of digg.one's own installation that presents the project.
- Which database should I use? PostgreSQL is recommended, and demo.digg.one runs on it. MariaDB and MySQL are fully supported. SQLite is for a quick local try.
- Can I rename the categories or build my own category tree? Yes, categories are content. If you replace the root nodes, update `digg.ini [DiggSettings]` and `diggstats.ini [CategoryCards] RootNodeID`.
- How do I turn off registration? Remove the Anonymous role's `user/register` policy, or protect `/user/register` in the web server.
- Can visitors who are not signed in digg? When `collect.ini CollectAnonymousData` is enabled for the story classes, yes, once per session; otherwise they are asked to sign in.
- Does voting work without JavaScript? Yes; the vote form is posted and the page reloads.
- How does a story reach the front page? With at least 3 diggs while it is younger than 180 days; the front page is sorted by diggs.
- Can I add story types? Yes: a class with the "Digg SE" vote attribute, listed in `[CategoryCards] StoryClasses[]` and `[ModerationSettings] ClassList[]`.
- Where is the administration? On the `edit` host. Sign in as `admin` and change its password first.
- Is there a demo? [demo.digg.one](https://demo.digg.one) runs the distribution as installed, rebuilt every night, with registration off and a public account with the Editor role (user name `demo`, password `diggclone-demo`) for the editing interface at demo.digg.one/edit. Everything changed there is gone after the next rebuild; do not enter real personal data.
- Can one installation run several sites? Yes, as digg.one and this portal do: each siteaccess has its host, design and part of the content tree.
- How do I get help? Open an issue or a discussion on [GitHub](https://github.com/se7enxweb/clone.digg.one/issues); for the platform see the [Exponential documentation](https://doc.exponential.earth).

## Glossary

- Digg: one member's vote for a story; undigg takes it back.
- Story: a submitted link, text post, image, YouTube video or Instagram post, filed in one category.
- Upcoming: the list of every story, newest first, where voting starts.
- Popular: stories with at least 3 diggs, younger than 180 days: the front page, `/stories` and top stories.
- Spy: the live page of the newest diggs.
- Category card: a category's tile on `/c`, with icon, activity figures, follow button and feed.
- Digg SE / ezdiggboxoption: the vote datatype of sevenx_digg.
- DiggVoteService: the one class that decides, stores and publishes every vote, from the form post and the AJAX vote alike.
- Vote version: a number every vote raises; list cache-blocks are keyed on it.
- Page state: the per-member parts (vote buttons, header links) filled in after the cache by `diggclone_page_state`.
- Siteaccess: a set of site settings chosen by host name; one installation can serve several.
- Design list: the ordered designs a siteaccess falls back through when it looks for a template.
- Path prefix: the content folder a siteaccess serves at the root of its host.
- Information collection: the kernel's way of storing what readers submit through a content object; votes are information collections.
- Form token: the signed token ezformtoken adds to every form.
- Request shield: exp_request_shield, the firewall that decides requests before the kernel.
- LSCache: LiteSpeed's page cache; diggClone purges it after votes and moderation actions.
- Velocity: Exponential's built-in application server.
- xne: Exponential Network, the upgrade tool.
- Threshold: the number of different members' open reports that triggers a moderation action (4).

## Releases

- Every package is tagged on GitHub and published on Packagist; a published version is never changed or moved, and a fix always ships as the next version. The distribution's composer.json names the versions it needs.
- sevenx_diggclone {{packagist:se7enxweb/sevenx_diggclone}}: its [CHANGELOG](https://github.com/se7enxweb/sevenx_diggclone/blob/main/CHANGELOG.md) begins with 1.1.34 (2026-12-12): pages of the digg design are fast for signed-in members and never show one member's data to another (the `diggclone_vote_counts` and `diggclone_page_state` operators; cache-blocks per set of roles; full views kept per set of roles, an hour signed in and 5 minutes anonymous; YouTube on click from youtube-nocookie.com, lazy images, deferred scripts; Open Sans and Roboto served with the design). Earlier releases are described in their [GitHub release notes](https://github.com/se7enxweb/sevenx_diggclone/releases); the brand settings arrived in 1.1.15.
- sevenx_digg {{packagist:se7enxweb/sevenx_digg}}: its [CHANGELOG](https://github.com/se7enxweb/sevenx_digg/blob/main/CHANGELOG.md) covers 1.1.4 (the "digg it" link for visitors), 1.1.5 (voting without a page reload, `DiggVoteService`, LiteSpeed purge, the `dugg` operator, tests), 1.1.7 (story moderation with signed one-time links and the `diggmoderation/list` view), 1.1.8 (purge of listing pages and tags), 1.1.9 (PostgreSQL table definitions, case-insensitive sign-in on case-sensitive engines) and 1.1.10 (kernel overrides of eZContentObjectTreeNode and eZUser following Exponential main).
- The distribution se7enxweb/clone.digg.one {{packagist:se7enxweb/clone.digg.one}}: [releases](https://github.com/se7enxweb/clone.digg.one/releases); demo.digg.one runs the current release.
- Tests: `php tests/run.php` in sevenx_digg (vote option, purge header and answer, the ezjscore function, moderation threshold, majority reason and actions, signing, expiry and single use of moderation links) and `php tests/page-state.php` in sevenx_diggclone run without kernel or database; `tests/postgresql-schema.php` in both checks the PostgreSQL schema on a test database. CI runs them on PHP 8.0 to 8.5.

## Contributing

- Report bugs and ask for features in the issues of the repository it concerns: [the distribution](https://github.com/se7enxweb/clone.digg.one/issues), [the design and site extension](https://github.com/se7enxweb/sevenx_diggclone/issues), [voting and moderation](https://github.com/se7enxweb/sevenx_digg/issues).
- Questions, ideas and show-and-tell of your own sites: [discussions](https://github.com/se7enxweb/clone.digg.one/discussions).
- Pull requests against main: fork, branch, make the change, describe what it does and why. Site settings and design choices go to the distribution, lists and the design to sevenx_diggclone, voting and moderation to sevenx_digg, the platform to the kernel. The project's guide is [CONTRIBUTING.md](https://github.com/se7enxweb/clone.digg.one/blob/main/CONTRIBUTING.md).
- Commit messages start with `Added:`, `Updated:`, `Removed:` or `Renamed:` and say what changed and why.
- Get git working copies of the extensions in an installation with `composer install --prefer-source`, or one package with `composer reinstall se7enxweb/<package> --prefer-source`.
- Security issues are reported privately, as each repository's SECURITY.md describes, never in a public issue.
- A star on GitHub helps others find the project.

## License and credits

- diggClone, sevenx_diggclone, sevenx_digg, exp_request_shield and Exponential 6.0.15 are free software under the GNU General Public License, version 2 or (at your option) any later version (GPL-2.0-or-later). Run them for any purpose, study and change them, and share copies and changed versions under the same license. Full text: the LICENSE file of each repository and [gnu.org](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html).
- The license covers the software. The name and logo of digg.one and the stories and comments its members post belong to their owners (member content on digg.one is shared under CC BY-SA 4.0). The starter database contains only made-up sample content without personal data.
- diggClone is developed and maintained by 7x ([se7enx.com](https://se7enx.com)), a platform provider for free and open source software, who also run digg.one. It is built on [Exponential](https://exponential.earth) (formerly eZ Publish), developed by 7x and the Exponential Foundation. Its idea of a community that decides what rises to the top is inspired by the original digg.
- The footer's OPML icon is adapted from "OPML icon" by Ken Rossi, The OPML Icon Project (CC BY-SA 3.0); the printer and outline icons are Bootstrap Icons (MIT). Open Sans and Roboto are under the SIL Open Font License 1.1.

## The diggClone network

- [digg.one](https://digg.one/): Digg [Sigma], the social news and networking site for everyone. Its readers' file: [digg.one/llms.txt](https://digg.one/llms.txt).
- [slashnews.earth](https://slashnews.earth/): ./SlashNews, news and networking for tech professionals; its project portal is [project.slashnews.earth](https://project.slashnews.earth/).
- [hackernewsdelta.com](https://hackernewsdelta.com/): Hacker News Delta, social news and bookmarking for tech professionals ([hackernewsdelta.com/llms.txt](https://hackernewsdelta.com/llms.txt)); its project portal is [clone.hackernewsdelta.com](https://clone.hackernewsdelta.com/) ([llms.txt](https://clone.hackernewsdelta.com/llms.txt)).
- [demo.digg.one](https://demo.digg.one): the public demo of the distribution.

## Optional

- [Distribution README](https://github.com/se7enxweb/clone.digg.one#readme): the complete installation and operations guide.
- [sevenx_diggclone README](https://github.com/se7enxweb/sevenx_diggclone#readme) and [sevenx_digg README](https://github.com/se7enxweb/sevenx_digg#readme).
- [Build your own agent](https://github.com/se7enxweb/sevenx_diggclone/blob/main/doc/build-your-own-agent.md): the REST guide in the code.
- [How digg.one works](https://digg.one/about/algorithm): the ranking explained step by step with pictures.
- [digg.one REST API](https://digg.one/about/rest), [moderation policy](https://digg.one/about/moderation), [open source](https://digg.one/about/open-source).
- [Exponential documentation](https://doc.exponential.earth) and [exponential.earth](https://exponential.earth).
- [Exponential roadmap](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/help/project/roadmap.md).
- [Clustering overview](https://github.com/se7enxweb/clone.digg.one/blob/main/doc/eng-us/features/6.0/clustering-overview.md): one site on several servers.
- [exp_request_shield](https://github.com/se7enxweb/exp_request_shield) and [xne](https://github.com/se7enxweb/xne).

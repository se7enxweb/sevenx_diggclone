# digg.one

> digg.one (Digg [Sigma]) is a community news site: members submit links and stories, digg (vote for) the ones they like and talk about them in the comments. The members decide what rises to the front page, not an editor. Reading needs no account; joining is free. digg.one runs on diggClone, free software built on Exponential.

This file is for language models and the people who use them: what digg.one is, how its sections and lists work, how stories, digging, comments, moderation and membership work, which feeds and programming interfaces it offers, its policies, and how to cite or link it. It describes the site from its public pages. For the software that runs it, see [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt).

- Generated: {{date}}, from the site's public pages (by `bin/php/llmstxt.php` of sevenx_diggclone, template `doc/llms/digg.one.md`).
- Address: https://digg.one/ (www.digg.one redirects here).
- Contact: the [contact page](https://digg.one/contact) or info@digg.one; site bugs: the [bug report form](https://digg.one/contact/bug-report).

## Key pages

- [Front page](https://digg.one/): the popular stories, most dugg first.
- [About digg.one](https://digg.one/about): who, what, when, where and why in a few lines.
- [Introductions](https://digg.one/about/introductions): accounts, stories, votes, feeds and everything else on one page.
- [How digg.one works](https://digg.one/about/algorithm): how a story travels from submit to the front page and why the lists are in their order, with pictures.
- [Categories](https://digg.one/c): every category as a card with its activity.
- [Upcoming](https://digg.one/all/upcoming): every story, newest first; voting starts here.
- [Stories](https://digg.one/stories), [All](https://digg.one/all), [Top stories](https://digg.one/tools/top-stories), [Top users](https://digg.one/tools/top-users), [Digg spy](https://digg.one/spy/overview), [Members](https://digg.one/users/members), [Tools](https://digg.one/tools).
- [Build your own bot](https://digg.one/about/rest): the REST API for members.
- [Moderation policy](https://digg.one/about/moderation), [Terms of service](https://digg.one/about/terms), [Privacy policy](https://digg.one/about/privacy-policy), [License](https://digg.one/about/license).
- [Open source](https://digg.one/about/open-source) and [Credits](https://digg.one/about/credits).

## What digg.one is

digg.one is a news site that its members run together. Members share links and stories, digg the ones they like, and discuss them. There is no editor deciding what is important: stories appear as soon as they are submitted, and the community's diggs decide which of them reach the front page. digg.one carries forward the idea of the original digg, where the members decide which stories reach the front page, as free software under the GNU GPL.

The site's full name is "Digg - The social news and networking website for everyone"; it is also called Digg [Sigma]. It is run by 7x ([se7enx.com](https://se7enx.com)) as an independent site at its own address, digg.one; the story of where the idea came from is on the [credits page](https://digg.one/about/credits).

## Sections and lists

Each list chooses which stories go in and what it sorts them by. Ranking on digg.one is sorting by the number of diggs; there is no hidden score, no weighting of votes and no gradual decay.

| List | Address | Which stories | Order |
|---|---|---|---|
| Front page and Stories | [digg.one](https://digg.one/), [/stories](https://digg.one/stories) | stories with at least 3 diggs, published in the last 180 days | most diggs first |
| Top stories | [/tools/top-stories](https://digg.one/tools/top-stories) | link and video stories with at least 3 diggs, published in the last 180 days | most diggs first |
| Upcoming | [/all/upcoming](https://digg.one/all/upcoming) | every story | newest first |
| All | [/all](https://digg.one/all) | every story | most diggs first |
| A category | [/c/&lt;category&gt;](https://digg.one/c) | that category's stories | most diggs first within each page |
| Top users | [/tools/top-users](https://digg.one/tools/top-users) | members | stories submitted (top submitters) or comments written (top commenters) |
| Digg spy | [/spy/overview](https://digg.one/spy/overview) | the newest diggs | newest first, updating itself every few seconds |

- Popular means liked and still new: a story needs 3 or more diggs and must be younger than 180 days to be on the front page, `/stories` and top stories. Older stories keep their diggs and make room for newer ones; they stay in their category, in All and on their submitter's profile for good.
- On the lists sorted by diggs, a digg re-sorts the list in place: the story glides to its new position, and a short announcement says where it went.
- Top users counts each member's published stories and comments; the site's own system accounts are left out.
- Spy is the same for every reader: a window onto what the community is digging right now.

## Categories

Every story belongs to one category. The category page [digg.one/c](https://digg.one/c) shows each category as a card with its description, its numbers of stories, diggs and comments, the members active in the last 30 days, its latest story and the top story of the week, an Atom feed and a Follow button. Some categories are reserved: in news, only the digg crew can submit at this time. The site has {{category-count:https://digg.one/c}} categories:

{{categories:https://digg.one/c}}

Short addresses: `/news` leads to [/c/news](https://digg.one/c/news).

## Stories

- A story is a link to an article, a text story, an image, a YouTube video or an Instagram post. They all work the same way.
- A story has a title, a link, a short description, a category, its submitter, the time it was shared, its digg count and its comments. Its page shows the source domain of the link.
- To submit, open a [category](https://digg.one/c) and use the "submit story" menu. Pick the category that fits best, so the people who follow that topic find it.
- If a story is already on the site, digg the original instead of submitting it again.
- New stories appear right away in their category and at the top of the [upcoming list](https://digg.one/all/upcoming); nobody reviews them first.
- Story addresses are readable: `https://digg.one/c/<category>/<story-title-in-words>`, for example [digg.one/c/news/the-digg-one-api-is-live](https://digg.one/c/news/the-digg-one-api-is-live).
- YouTube videos play when they are clicked, from youtube-nocookie.com; story images load as the reader scrolls.

## Digging

- A digg is one member saying "this is worth reading". Click "digg it" on a story; the count goes up by one and the button changes to "UnDigg it".
- One person, one digg per story: digging a story you already dugg changes nothing, and "UnDigg it" takes your digg back.
- The digg count is the number of diggs a story has right now. It shows on the story, in the lists and on spy.
- Visitors who are not signed in can digg too, once per browser session; a member's diggs are listed on their profile.
- With JavaScript the vote happens without a page reload; without JavaScript the vote form is posted and the page reloads, so digging always works.
- Digg what you really like: the lists are only as good as the diggs that build them.

## Comments

- Every story has comments below it, in threads. On the story page they are collapsed and open with one click; a link to `#comments` or to a single comment opens them.
- Signed-in members comment. Talk about the story, not about people, and be kind.
- Comment counts show on every story line and on the category cards; top commenters are ranked on [top users](https://digg.one/tools/top-users).

## Moderation and community rules

Stories are not reviewed before they appear. The community keeps the site useful by digging good stories so they rise and by reporting stories that break the rules. The full policy is the [moderation policy](https://digg.one/about/moderation).

- Every story page has a "Moderate this story" link. Signed-in members pick one reason: spam (advertising, link farms, the same story again and again), off topic, poor quality (broken links, misleading titles, no real content) or inappropriate.
- One report per member and story; nobody can report their own story. A single report does not hide a story.
- When four different members have reported a story, the reason most of them chose decides what happens: spam moves the story to the ads category, inappropriate hides it until a moderator looks at it, poor quality demotes it, and off topic flags it for a moderator. Moderators are notified and can revert or change every action.
- The rules: be respectful (no personal attacks, harassment, hate speech or threats); stay relevant and digg the original instead of submitting a duplicate; respect privacy (no one else's personal information without permission); follow the law (no illegal content, copyright infringement, malware or phishing); no adult or graphic content; no misinformation.
- What can happen: removal or hiding of a story or comment, a warning, or suspension or closure of an account for repeated or serious violations.
- Appeals: the [contact page](https://digg.one/contact) or info@digg.one.

## Membership

- Reading the site needs no account. To submit, comment, follow, report and use the API, [join](https://digg.one/user/register); new accounts confirm their e-mail address.
- [Sign in](https://digg.one/user/login) with a password or a passkey. Two-step sign-in can be turned on in the account settings. "Remember me" keeps you signed in on that device for up to 360 days or until you sign out.
- Your member page lists the stories you submitted and the stories you dugg; everyone's profile is in the [members directory](https://digg.one/users/members). Member profiles have their own Atom feed.
- Follow categories with the Follow button on their cards ("My categories" lists them with their newest stories) and follow members from their cards in the members directory ("People I follow").
- E-mail alerts for new content are under [notification settings](https://digg.one/notification/settings).
- You must be at least 13 years old (or the minimum age where you live), with a parent's or guardian's consent under 18.
- To have an account closed or to get a copy of your data, use the [contact page](https://digg.one/contact).

## Feeds, sitemap and other formats

- Atom feed of the front page stories: [digg.one/rss/feed/digg](https://digg.one/rss/feed/digg).
- Every story: [digg.one/rss/feed/all](https://digg.one/rss/feed/all).
- One feed per category: `https://digg.one/rss/feed/<category>`, for example [digg.one/rss/feed/news](https://digg.one/rss/feed/news); the Atom button on each category card links to it. Member profiles have feed buttons too.
- Every category's feed in one OPML file for a feed reader: [digg.one/diggcat/opml](https://digg.one/diggcat/opml).
- Sitemap for search engines: [digg.one/sitemap.xml](https://digg.one/sitemap.xml); a browsable [site map](https://digg.one/content/view/sitemap/2) and [search](https://digg.one/content/search) are under [Tools](https://digg.one/tools).
- Every page has a print version (`https://digg.one/layout/set/print/<address>`), linked from the footer.
- Light and dark mode: a switch in the header; without a choice the site follows the system setting.

## REST API for bots

Members may write small programs ("bots" or "agents") that use digg.one with their own account and rights; a program can never do more than its member. The guide with copy-ready examples in bash, Python, Node.js and PHP is [Build your own bot for digg.one](https://digg.one/about/rest).

- Base address: `https://digg.one/api/digg/v1`; every call sends `Authorization: Bearer <key>`; answers are JSON.
- `GET /categories` (scope `read`): the categories, with whether you may submit to each.
- `GET /stories` (scope `read`): the newest stories; `category`, `limit` (1 to 50, normally 20) and `offset` are optional.
- `POST /story/submit` (scope `publish`): `title` (3 to 255 characters), `url` (http or https), `category`, `description` (1 to 5000 characters); answers 201. A posted story starts as pending until it is approved.
- `POST /story/<objectId>/digg` and `POST /story/<objectId>/undigg` (scope `vote`).
- Keys: make them on your account page ([/user/edit](https://digg.one/user/edit)) and manage them at [/apikey/list](https://digg.one/apikey/list): a name, the scopes, a lifetime; up to 10 keys; a key starts with `expk_`, is shown once, and can be revoked at once. Keep it in an environment variable, never in code or on a web page.
- Errors: 400 (what to fix is listed), 401 (key wrong, revoked or expired), 403 (no access to the category or scope), 404, 405, 429 (too fast).
- Be a good bot: about one call a second; after about 120 calls in a minute from one address, or 120 calls a minute with one key, you get 429 for a while. Send a `User-Agent` that names the bot, post only real and useful stories, and revoke a leaked key at once.
- Other automated access, such as scrapers or bots that drive the web pages, needs written permission (see the terms).

## Policies

- [Terms of service](https://digg.one/about/terms): who can use the site, your account, how you may use the site, your content, ending use, no warranty, limitation of liability, governing law (State of Washington, USA). Last updated November 29, 2026.
- [Privacy policy](https://digg.one/about/privacy-policy): what is stored and why. Passwords are stored only as hashes; passkeys only as public keys; an API key only as a salted hash. Server logs and the request shield (a small firewall that may ask a browser to complete a short check) record requests; Google Analytics, Google AdSense, embedded YouTube and Instagram players are third parties with their own policies. digg.one does not sell personal information.
- [Moderation policy](https://digg.one/about/moderation): flags, rules, outcomes and appeals.
- [License](https://digg.one/about/license): everything members post (stories, images, comments, diggs and undiggs) is shared under the Creative Commons Attribution-ShareAlike 4.0 International license (CC BY-SA 4.0). Linked pages on other websites keep their own copyright and license. The software is free software under the GNU GPL, version 2 or later.

## How to cite or link digg.one

- Link to a story by its own address on digg.one (`https://digg.one/c/<category>/<story>`), and to a category by `https://digg.one/c/<category>`. Use https://digg.one as the host name.
- Member content is CC BY-SA 4.0: when you reuse it, credit the member and digg.one, link to the story and to the [license](https://creativecommons.org/licenses/by-sa/4.0/), say what you changed, and share adaptations under the same license.
- A story usually points to an article elsewhere: cite that original source for its content, and digg.one for the story, its digg count and its discussion.
- Digg counts and list positions change with every vote; give the date when you quote them.
- Name the site "digg.one" (or "Digg [Sigma] at digg.one"); the software is "diggClone".

## The software behind digg.one

digg.one runs on diggClone, the free and open source social news engine: the Exponential 6.0.15 content management platform with the extensions sevenx_diggclone (design, lists, members, REST API) and sevenx_digg (votes, moderation). Anyone can run a copy of their own.

- Project portal: [clone.digg.one](https://clone.digg.one), with its own file for language models: [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt).
- Public demo, rebuilt every night: [demo.digg.one](https://demo.digg.one).
- Code: [se7enxweb/clone.digg.one](https://github.com/se7enxweb/clone.digg.one), [se7enxweb/sevenx_diggclone](https://github.com/se7enxweb/sevenx_diggclone), [se7enxweb/sevenx_digg](https://github.com/se7enxweb/sevenx_digg).
- Sister communities on the same software: [./SlashNews](https://slashnews.earth/) and [Hacker News Delta](https://hackernewsdelta.com/).

## Optional

- [Open source at digg.one](https://digg.one/about/open-source): the software stack and its repositories.
- [Credits](https://digg.one/about/credits): where the idea came from.
- [Exponential](https://exponential.earth): the platform.

# Hacker News Delta

> Hacker News Delta (HND, hackernewsdelta.com) is a social news and social bookmarking site for tech professionals: members submit links, Ask HND questions and Show HND projects, vote stories up with points and discuss them. The community decides what reaches the front page through its votes and moderation. Reading needs no account; joining is free. The site runs on diggClone, free software built on Exponential.

This file is for language models and the people who use them: what Hacker News Delta is, its sections, how stories, voting, comments and membership work, its feeds and programming interface, its policies, and how to cite or link it. It describes the site from its public pages. For the software, see [clone.hackernewsdelta.com/llms.txt](https://clone.hackernewsdelta.com/llms.txt) (the Hacker News Delta edition) and [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt) (the diggClone engine it is built on).

- Generated: {{date}}, from the site's public pages (by `bin/php/llmstxt.php` of sevenx_diggclone, template `doc/llms/hackernewsdelta.com.md`).
- Address: https://hackernewsdelta.com/
- Contact: info@hackernewsdelta.com, the [contact page](https://hackernewsdelta.com/about/contact) and its [bug report form](https://hackernewsdelta.com/about/contact/bug-report); security reports: security@se7enx.com.

## Key pages

- [Front page](https://hackernewsdelta.com/): the stories the community voted up, numbered, with their points.
- [About](https://hackernewsdelta.com/about): what HND is and what "Delta" means.
- [FAQ](https://hackernewsdelta.com/about/faq), with [general questions](https://hackernewsdelta.com/about/faq/general), [guidelines](https://hackernewsdelta.com/about/faq/guidelines), [moderation](https://hackernewsdelta.com/about/faq/moderation), [RSS feeds](https://hackernewsdelta.com/about/faq/rss-feeds), [REST](https://hackernewsdelta.com/about/faq/rest), [license](https://hackernewsdelta.com/about/faq/license), [open source](https://hackernewsdelta.com/about/faq/open-source), [security](https://hackernewsdelta.com/about/faq/security) and [credits](https://hackernewsdelta.com/about/faq/credits).
- [Legal](https://hackernewsdelta.com/about/legal): privacy policy, terms of use and trademarks.
- [Lists](https://hackernewsdelta.com/lists): every view of the site in one table.
- [Categories](https://hackernewsdelta.com/c), [Ask HND](https://hackernewsdelta.com/ask), [Show HND](https://hackernewsdelta.com/show), [Comments](https://hackernewsdelta.com/comments), [Past](https://hackernewsdelta.com/past), [Tools](https://hackernewsdelta.com/tools), [Members](https://hackernewsdelta.com/users/members).

## What Hacker News Delta is

Hacker News Delta is a community-driven discussion platform focused on technology, science, startups and intellectually curious content, in the tradition of the Hacker News style of social news. It prioritizes thoughtful discourse over engagement metrics. Everyone is free to register, read, vote and submit news.

"Delta" stands for the place where convergence occurs: the fan-shaped land at the mouth of a river, the communications code word, the fourth letter of the Greek alphabet. For HND it is where ideas meet and grow downstream across the internet.

HND is an open website project by 7x. It runs diggClone, the social news engine of digg.one, with its own Hacker News style design. Its sister sites are [digg.one](https://digg.one/) and [./SlashNews](https://slashnews.earth/).

## Sections and lists

From the site's [lists page](https://hackernewsdelta.com/lists):

| View | Address | What it shows |
|---|---|---|
| front | [/](https://hackernewsdelta.com/) | the front page: stories voted up by the community |
| highlights | [/all/(dir)/0](https://hackernewsdelta.com/all/%28dir%29/0) | particularly popular stories from over the years, most points first |
| past | [/past](https://hackernewsdelta.com/past) | front page submissions from the past |
| shownew | [/all/upcoming](https://hackernewsdelta.com/all/upcoming) | new submissions, where voting starts |
| showhnd | [/show](https://hackernewsdelta.com/show) | the newest Show HND posts |
| asknew | [/ask](https://hackernewsdelta.com/ask) | the newest Ask HND posts |
| bestcomments | [/comments](https://hackernewsdelta.com/comments) | highest-voted recent comments |
| top-users | [/tools/top-users](https://hackernewsdelta.com/tools/top-users) | members with the most stories submitted |
| users | [/users/members](https://hackernewsdelta.com/users/members) | all members of the site |
| tag-cloud | [/content/view/tagcloud/2](https://hackernewsdelta.com/content/view/tagcloud/2) | a high-level view of the site's content by tag |
| sitemap | [/content/view/sitemap/2](https://hackernewsdelta.com/content/view/sitemap/2) | the structure of the site |

How the front page is made, from the site's templates: it takes the newest submissions, 35 per page, keeps the stories with at least 3 points, and shows them with the most points first. A point is one member's vote; there is no hidden score. On every list sorted by points, `(dir)/1` in the address turns the order around.

[Tools](https://hackernewsdelta.com/tools) gathers the site map, search, the tag cloud, password recovery, your drafts, e-mail alerts, top users, the members list and your content dashboard.

## Categories

Every story belongs to one category; submitting starts from a category page. Some categories are reserved: in news, only the HND crew can submit at this time; jobs is for recruiters' postings; images takes uploaded images. The site has {{category-count:https://hackernewsdelta.com/c}} categories:

{{categories:https://hackernewsdelta.com/c}}

Short address: `/news` leads to [/c/news](https://hackernewsdelta.com/c/news).

## Stories and voting

- A story is a link with a title and a description, filed in a category; it can also be a YouTube video or an Instagram post. Every story line shows its number, the source domain, its points, who submitted it and when, its category, a report link and its comments.
- Ask HND and Show HND posts are stories too, collected on [/ask](https://hackernewsdelta.com/ask) and [/show](https://hackernewsdelta.com/show).
- To submit: [sign up](https://hackernewsdelta.com/user/register), [sign in](https://hackernewsdelta.com/user/login), open a [category](https://hackernewsdelta.com/c) and submit your story. It appears in the upcoming list, where voting begins.
- Voting: the digg control on each story adds your vote, and undigg takes it back. One vote per member per story; each vote is one point.
- Story addresses are readable: `https://hackernewsdelta.com/c/<category>/<story-title-in-words>`.

What to submit, from the [guidelines](https://hackernewsdelta.com/about/faq/guidelines):

- Content that intellectually engages a technically curious audience: original research, thoughtful essays, technical deep dives, firsthand experience reports. It need not be about startups or programming, but it should reward careful reading.
- Not: sensational news, celebrity coverage, sports or crime stories unless they illustrate a genuinely novel technical, social or economic phenomenon; pure entertainment, outrage-driven content and low-effort listicles.
- Link directly to the original source, with a descriptive, neutral title. Disclose your affiliation when you submit your own work.
- Check whether an item was already posted; explain in the comments when a new submission adds a materially different angle.
- Show-and-tell posts are welcome with technical detail and lessons learned, not just promotion.
- Vote on whether a submission contributes to thoughtful discussion, not on whether you agree with it.

## Comments

- Signed-in members comment below every story; the [comments view](https://hackernewsdelta.com/comments) gathers the highest-voted recent comments.
- Comments should advance understanding: ask clarifying questions, provide evidence, share relevant experience. Critique ideas, not people; respond to the strongest version of an argument; disengage rather than escalate.
- Good questions are specific, show prior effort and explain why the question is interesting.

## Moderation and community rules

The [moderation policy](https://hackernewsdelta.com/about/faq/moderation) (effective 2026-01-18) applies to everyone:

- Be respectful: no personal attacks, harassment, hate speech or derogatory comments.
- Post relevant content: on-topic news, links and discussion; no spam, misleading links or irrelevant material.
- Respect privacy: no personal information about others without permission, no doxing; respect intellectual property.
- Follow the law. Prohibited: hate speech or discrimination, violent or harmful content, spam and misinformation, adult or explicit content, illegal content including copyright infringement and piracy.
- Report content with the report link on every story; the moderation team reviews reports.
- Enforcement: warnings, temporary suspension, permanent bans for repeated or severe violations, and removal of content. Moderation favors long-term community quality over short-term engagement.
- Appeals: info@hackernewsdelta.com.

## Membership

- Reading is open to everyone. Registration is free and needed to submit, vote, comment and track your stories.
- Your member page (`https://hackernewsdelta.com/users/members/<your-username>`) lists your submissions; usernames, submissions, comments and activity scores are public by design.
- E-mail alerts for new content, your drafts and your content dashboard are under [Tools](https://hackernewsdelta.com/tools).
- Passwords are stored with one-way cryptographic hashing. Cookies are used only for sign-in, session continuity and basic preferences, never for advertising or cross-site tracking.

## Feeds and data access

- RSS feeds (from the [feeds FAQ](https://hackernewsdelta.com/about/faq/rss-feeds)): the front page [hackernewsdelta.com/rss/feed/main](https://hackernewsdelta.com/rss/feed/main), every story [hackernewsdelta.com/rss/feed/all](https://hackernewsdelta.com/rss/feed/all), the categories `https://hackernewsdelta.com/rss/feed/c`, one feed per category (`https://hackernewsdelta.com/rss/feed/<category>`, for example [rss/feed/apple](https://hackernewsdelta.com/rss/feed/apple)) and one per member's submissions (`https://hackernewsdelta.com/rss/feed/user-submitted-<username>`).
- Sitemap for search engines: [hackernewsdelta.com/sitemap.xml](https://hackernewsdelta.com/sitemap.xml).
- Every page has a print version (`https://hackernewsdelta.com/layout/set/print/<address>`).
- REST API: HND offers the Exponential REST API (version 1) for reading content, such as content lists under `/api/ezp/v1/content/node/<node>/list/...`. Access uses a personal OAuth2 token: members in good standing request one through the [contact form](https://hackernewsdelta.com/about/contact/contact-form). See the [REST FAQ](https://hackernewsdelta.com/about/faq/rest).

## Policies

- [Privacy policy](https://hackernewsdelta.com/about/legal/privacy-policy) (January 18, 2026): HND collects as little personal information as possible (a username and e-mail address, what you post, and technical data such as IP addresses and request headers for security and abuse prevention); personal information is not sold, rented or shared for commercial purposes; removing an account may anonymize personal identifiers without removing public contributions.
- [Terms of use](https://hackernewsdelta.com/about/legal/terms) (January 18, 2026): a public forum for sharing and discussing links, ideas and technical topics; users are responsible for what they submit; HND may remove content or restrict accounts to maintain community quality; the service is provided as is.
- Trademarks: marks on HND belong to their owners; HND's own marks may be used to refer to the site in news, commentary and education, not to suggest endorsement.
- [Content license](https://hackernewsdelta.com/about/faq/license): all content on HackerNewsDelta.com (stories, images, comments, votes and unvotes) is licensed under the Creative Commons Attribution-ShareAlike 4.0 International license (CC BY-SA 4.0).
- Software license: the code is free software under the GNU GPL, version 2 or later ([open source](https://hackernewsdelta.com/about/faq/open-source)).

## How to cite or link Hacker News Delta

- Link to a story by its own address (`https://hackernewsdelta.com/c/<category>/<story>`) and to a category by `https://hackernewsdelta.com/c/<category>`; use https://hackernewsdelta.com as the host name.
- Content is CC BY-SA 4.0: credit the member and Hacker News Delta, link to the story and to the [license](https://creativecommons.org/licenses/by-sa/4.0/), say what you changed, and share adaptations under the same license.
- Cite the linked original for an article's content, and HND for the story, its points and its discussion. Points and list positions change with every vote; give the date when you quote them.
- Name the site "Hacker News Delta" (short: HND) at hackernewsdelta.com.

## The software behind Hacker News Delta

Hacker News Delta runs diggClone, the free and open source social news engine of digg.one, on the Exponential content management platform, with the Hacker News Delta design extension.

- Project portal: [clone.hackernewsdelta.com](https://clone.hackernewsdelta.com/), with its file for language models: [clone.hackernewsdelta.com/llms.txt](https://clone.hackernewsdelta.com/llms.txt).
- The engine: [clone.digg.one/llms.txt](https://clone.digg.one/llms.txt).
- Code: [se7enxweb/clone.hackerNewsDelta.com](https://github.com/se7enxweb/clone.hackerNewsDelta.com) (the full website) and [se7enxweb/sevenx_hackerNewsDelta](https://github.com/se7enxweb/sevenx_hackerNewsDelta) (the design).

## Optional

- [About](https://hackernewsdelta.com/about) and [credits](https://hackernewsdelta.com/about/faq/credits).
- [Security](https://hackernewsdelta.com/about/faq/security): responsible disclosure to security@se7enx.com.
- [digg.one](https://digg.one/) and [digg.one/llms.txt](https://digg.one/llms.txt): the sister site on the same engine.

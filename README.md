7x DiggClone
======================

This extension is a simple eZ Publish Platform (Legacy) kernel datatype (based on ezoption default datatype) to provide a simple feature it allows for the default options required for boolean voting using the eZ Publish core Information Collection System where everything is created upon content node creation and then voting can begin. Very Flexible Implementation!

With this kernel datatype override installed and enabled you can finally use this as a object attribute for displaying a vote and vote count features on the webpage.

This is helpful and useful for distinguishing website from others with just the default information collection system as the engine. More features planned.


Version
=======

* The current version of 7x DiggClone is 1.1.0

* Last Major update: September 25, 2024


Copyright
=========

* 7x DiggClone is copyright 1999 - 2024 7x

* See: [COPYRIGHT.md](COPYRIGHT.md) for more information on the terms of the copyright and license


License
=======

7x DiggClone is licensed under the GNU General Public License.

The complete license agreement is included in the [LICENSE](LICENSE.md) file.

7x DiggClone is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 2 of the License or at your
option a later version.

7x DiggClone is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

The GNU GPL gives you the right to use, modify and redistribute
7x DiggClone under certain conditions. The GNU GPL license
is distributed with the software, see the file LICENSE.

It is also available at [http://www.gnu.org/licenses/gpl.txt](http://www.gnu.org/licenses/gpl.txt)

You should have received a copy of the GNU General Public License
along with 7x DiggClone in LICENSE.

If not, see [http://www.gnu.org/licenses/](http://www.gnu.org/licenses/).

Using 7x DiggClone under the terms of the GNU GPL is free (as in freedom).

For more information or questions please contact: license@se7enx.com


Requirements
============

The following requirements exists for using 7x DiggClone extension:


### eZ Publish version

* Make sure you use eZ Publish version 5.x (required) or higher.

* Designed and tested with eZ Publish Legacy 5.99alpha1


### PHP version

* Make sure you have PHP 8.x or higher.


Features
========

This solution provides the following features:

* Default Design Extension Based Design Solution Providing User Website GUI

* Other future features (like our digg spy implemenetation)


### Dependencies

* This solution depends on eZ Publish Legacy only and does not require class override feature of eZ Publish.


Installation
============

### Bundle Installation via Composer

Run the following command from your project root to install the bundle:

    bash$ composer require se7enxweb/sevenx_diggclone dev-main;


### Extension Activation

Optional. Activate this extension by adding the following to your `settings/override/site.ini.append.php`:

    [ExtensionSettings]
    # <snip existing active extensions list />
    ActiveExtensions[]=sevenx_diggclone


Note: Design is enabled by ini settings per siteaccess design setting [DesignSettings] SiteDesign=digg and loaded by convention automatically.


### Database tables

Members follow categories and members: create the two tables once, `sql/mysql/category_follow.sql` and
`sql/mysql/member_follow.sql` (MySQL/MariaDB) or `sql/postgresql/category_follow.sql` and
`sql/postgresql/member_follow.sql` (PostgreSQL; the statements the kernel's eZDbSchema generates from the MySQL ones,
each can run again). `DIGG_TEST_PGSQL='{...}' php tests/postgresql-schema.php` checks the PostgreSQL files on a test
database.


### Clear the caches

Optional. Clear eZ Publish Platform / eZ Publish Legacy caches (Required).

    php ./bin/php/ezcache.php --clear-all;


### Pages shared by members with the same roles

The digg design keeps its story lists, story pages and header in cache-blocks keyed on the reader's roles and
signed-in state, never on the member. What differs per member is written as markers and filled in for the reader on
every request by two template operators (`autoloads/`, `classes/diggclonepagestate.php`):

- `$nodes|diggclone_vote_counts` gives object id => digg count for a whole story list with one query;
- `$html|diggclone_page_state` keeps, for every vote widget (`content/datatype/collect/ezdiggboxoption.tpl`), the form
  that fits the reader (one query for the page), and fills in the member's own header links. The pagelayout applies it
  to the header and to the module result, outside every cache-block.

Full views are kept in the view cache per set of roles: 5 minutes for anonymous readers, an hour for signed-in ones
(a vote clears them). `php tests/page-state.php`
checks the markers without a database.


Usage
=====

The solution is configured to work virtually by default once properly installed.

Note: Once installed. Clear caches and configure the site user and admin siteaccesses to more closely meet your own unique needs and desires for custom features.


Brand settings
==============

Since 1.1.15 the brand of the digg design comes from `settings/diggbrand.ini`, `[BrandSettings]`. The defaults are
digg.one's own output, so digg.one looks the same after an upgrade; a site of its own overrides them in
`settings/override/diggbrand.ini.append.php` (or in its siteaccess):

    <?php /* #?ini charset="utf-8"?
    [BrandSettings]
    Name=diggClone
    ShortName=diggClone
    WhatsTitle=What's diggClone?
    FooterTagline=diggClone
    LogoType=wordmark
    WordmarkText=diggClone
    Accent=teal
    */ ?>

* `Name`: the site's name in running text (footer copyright, search page, the introduction box, "<Name> today",
  the sign-up page's mailing list, the API keys box). Default `digg.one`.
* `ShortName`: "about <ShortName>", "New Stories on <ShortName>", "E-mail from <ShortName>". Default `digg`.
* `WhatsTitle`: the heading of the introduction box. Default `What's Digg?`.
* `FooterTagline`: the words before "Powered by diggClone and Exponential". Default `Digg [Sigma]`.
* `LogoType`: `image` (default) draws `LogoImage` from the design's images with `LogoImageWidth`,
  `LogoImageHeight` and `LogoAlt` (defaults: digg.one's logo, `digg-transparent.webp`, 1508 x 622,
  `digg [Sigma]`); `wordmark` draws the neutral diggClone wordmark (`templates/parts/digg_wordmark.tpl`, a mark in
  the accent colour and `WordmarkText`, default `diggClone`). The same wordmark as a file:
  `design/digg/images/diggclone-wordmark.svg`.
* `Accent`: `default` (digg.one's blues), `green`, `teal`, `orange`, `purple` or `red`. The page layout writes it
  into `html[data-digg-accent]`; `stylesheets/digg_theme.css` holds each palette for light and dark mode (links,
  focus, buttons, headings).

`ezini()` values are compiled into the templates: after a change clear the INI, template and template-block caches:

    php bin/php/ezcache.php --clear-tag=ini
    php bin/php/ezcache.php --clear-tag=template
    php bin/php/ezcache.php --clear-id=template-block

The links of the shared templates (header menu, categories sidebar, footer, introduction box) are site-relative
since 1.1.15, so a copy of the design on another host links to its own pages.


llms.txt files
==============

`bin/php/llmstxt.php` builds the [llms.txt](https://llmstxt.org) files of the diggClone sites from the Markdown
templates in `doc/llms/` (one per host: `clone.digg.one.md` for the software, `digg.one.md` for the news site, and the
Hacker News Delta site and project portal). It needs neither the kernel nor a database: it fills in today's date, the
newest Packagist versions (`{{packagist:vendor/name}}`) and a site's categories from its public category page
(`{{categories:https://host/c}}`, `{{category-count:...}}`), then checks the result (llms.txt shape, absolute links, no
internal host names, server paths, IP addresses or secrets, "Exponential" for the product) and writes it only when
every check passes:

    php extension/sevenx_diggclone/bin/php/llmstxt.php --list
    php extension/sevenx_diggclone/bin/php/llmstxt.php --template=extension/sevenx_diggclone/doc/llms/digg.one.md \
        --output=llms/digg.one.txt
    php extension/sevenx_diggclone/bin/php/llmstxt.php --check=llms/digg.one.txt

Each host serves only its own file at `/llms.txt`, as `text/plain; charset=utf-8`, with host-specific rewrite rules
in the site's `.htaccess` (Apache and LiteSpeed read it):

    # llms.txt: each host its own file (llms/<host>.txt); every other host of this docroot answers 404
    RewriteCond %{HTTP_HOST} ^(example\.com)$ [NC]
    RewriteRule ^llms\.txt$ llms/%1.txt [L]
    RewriteRule ^llms\.txt$ - [R=404,L]
    RewriteCond %{HTTP_HOST}@$1 ^([^@]+)@\1$ [NC]
    RewriteRule ^llms/([^/]+)\.txt$ - [L]
    RewriteRule ^llms/ - [R=404,L]

and `llms/.htaccess` holding the type and cache headers:

    AddType text/plain .txt
    AddDefaultCharset utf-8
    <IfModule mod_headers.c>
    Header set Cache-Control "public, max-age=3600"
    Header merge Vary Host
    Header set X-Content-Type-Options nosniff
    </IfModule>

Put these rules before the page cache rules and before the final `RewriteRule .* index.php`. A static file is never
kept by LiteSpeed's page cache, and the file name carries the host, so one host's file cannot be handed to another.

A site served by Exponential Velocity or nginx does not read `.htaccess`: there the host's own nginx server block
serves the file (Plesk: the site's additional nginx directives, `vhost_nginx.conf`):

    location = /llms.txt {
        types { }
        default_type "text/plain; charset=utf-8";
        alias "/path/to/site/llms/example.com.txt";
        add_header Cache-Control "public, max-age=3600" always;
        add_header Vary Host always;
        add_header X-Content-Type-Options nosniff always;
    }
    location ^~ /llms/ {
        return 404;
    }


Troubleshooting
===============

### Read the FAQ

Some problems are more common than others. The most common ones are listed in the the [doc/FAQ.md](doc/FAQ.md)


### Support

If you have find any problems not handled by this document or the FAQ you can contact 7x through the support system: [https://se7enx.com/contact](https://se7enx.com/contact)

**Official status:** Official Community Project for Exponential 6. Usable with Exponential 6 after review; not yet in the App Store.

Credits
-------

* The OPML icon of the footer's "this page in other formats" row (design/digg/images/icons/opml-icon-mono.svg) is
  adapted from "OPML icon" by Ken Rossi, The OPML Icon Project, via Wikimedia Commons, licensed
  [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/); see design/digg/images/icons/README-opml-icon.txt.
* The printer and outline icons next to it are [Bootstrap Icons](https://icons.getbootstrap.com/) "printer" and
  "list-nested" (MIT License).

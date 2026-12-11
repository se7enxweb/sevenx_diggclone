{* The sitemap of digg.one, content/view/sitemap/2 (owner request 2026-12-10, refactored in three waves): the site's
   sections (the children of the site's front node, 710) as groups, each with its pages; the categories from the same
   source as /c (fetch( 'diggstats', 'category_cards' ), every category with its story count, no query of its own);
   the sections without pages of their own together as "Start here". Every link the earlier sitemap had is kept.
   Styles: stylesheets/digg_theme.css (.digg-sitemap). *}
{* Wave 3: the page is one cache-block per figures version and login state (the sections, their pages and the
   categories cost seven small list fetches and no query of their own for the categories); a jump list to the groups
   and a filter box (javascript/digg_category_cards.js, shown only with JavaScript) over every link of the page. *}
{* Nodes the sitemap leaves out (owner approval 2026-12-11), as a section and as a page inside one: menu.ini
   [SitemapSettings] HiddenNodeIDs[] of the siteaccess, e.g. a public test folder. Empty unless a site sets it; the
   extension sets no value on purpose (its settings would override the siteaccess's). The page is one cache-block, so
   a changed list shows after a template-block cache clear. *}
{cache-block keys=array( 'digg-sitemap', fetch( 'diggstats', 'version' ), fetch( 'user', 'current_user' ).is_logged_in ) expiry=3600}
{def $sm_limit=100
     $sm_sections=fetch( 'content', 'list', hash( 'parent_node_id', 710,
                                                  'limit', $sm_limit,
                                                  'offset', $view_parameters.offset,
                                                  'sort_by', $node.sort_array,
                                                  'class_filter_type', 'exclude',
                                                  'class_filter_array', array( 'comment' ) ) )
     $sm_categories=fetch( 'diggstats', 'category_cards' )
     $sm_url=''
     $sm_pages=array()
     $sm_start=array()
     $sm_groups=array()
     $sm_page_count=0
     $sm_hidden=cond( ezini_hasvariable( 'SitemapSettings', 'HiddenNodeIDs', 'menu.ini' ), ezini( 'SitemapSettings', 'HiddenNodeIDs', 'menu.ini' ), array() )
     $sm_shown=0
     $sm_kept=array()}
{foreach $sm_sections as $sm_section}
    {if $sm_hidden|contains( $sm_section.node_id|wash )}{continue}{/if}
    {set $sm_shown=$sm_shown|inc}
    {set $sm_url=cond( $sm_section.class_identifier|eq( 'link' ), $sm_section.data_map.location.content, $sm_section.url_alias )}
    {if $sm_section.node_id|eq( 687 )}
        {set $sm_groups=$sm_groups|append( hash( 'node', $sm_section, 'url', $sm_url, 'categories', true(), 'pages', array() ) )
             $sm_page_count=$sm_page_count|sum( $sm_categories|count )}
    {else}
        {set $sm_pages=fetch( 'content', 'list', hash( 'parent_node_id', $sm_section.node_id, 'limit', $sm_limit, 'sort_by', $sm_section.sort_array ) )
             $sm_kept=array()}
        {foreach $sm_pages as $sm_page}{if $sm_hidden|contains( $sm_page.node_id|wash )|not}{set $sm_kept=$sm_kept|append( $sm_page )}{/if}{/foreach}
        {set $sm_pages=$sm_kept}
        {if $sm_pages|count}
            {set $sm_groups=$sm_groups|append( hash( 'node', $sm_section, 'url', $sm_url, 'categories', false(), 'pages', $sm_pages ) )
                 $sm_page_count=$sm_page_count|sum( $sm_pages|count )}
        {else}
            {set $sm_start=$sm_start|append( hash( 'node', $sm_section, 'url', $sm_url ) )}
        {/if}
    {/if}
{/foreach}
<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-sitemap digg-sitemap digg-widgets">
    <header class="digg-widget digg-sitemap-head">
        <div class="digg-widget-header">
            <h1 class="digg-widget-title">{"Sitemap"|i18n("design/ezwebin/view/sitemap")}</h1>
            <p class="digg-widget-meta">{$sm_shown} sections, {$sm_page_count} pages and categories.</p>
        </div>
        <div class="digg-widget-body digg-sitemap-tools">
            <nav class="digg-sitemap-jump" aria-label="Jump to a section">
                <ul>
                    {if $sm_start|count}<li><a href="#sm-start">Start here</a></li>{/if}
                    {foreach $sm_groups as $sm_group}<li><a href="#sm-{$sm_group.node.node_id}">{$sm_group.node.name|wash}</a></li>{/foreach}
                </ul>
            </nav>
            <form class="digg-sitemap-filter" role="search" hidden data-sm-filter-form>
                <label class="digg-sitemap-filter-label" for="sm-filter-input">Filter the sitemap</label>
                <input class="digg-sitemap-filter-input" id="sm-filter-input" type="search" autocomplete="off" placeholder="Type a name, e.g. rest" aria-describedby="sm-filter-status" data-sm-filter-input />
                <p class="digg-sitemap-filter-status" id="sm-filter-status" role="status" aria-live="polite" data-sm-filter-status></p>
            </form>
        </div>
    </header>

    <div class="digg-sitemap-groups" data-sm-groups>
    {if $sm_start|count}
        <section class="digg-widget digg-sitemap-group" aria-labelledby="sm-start" data-sm-group>
            <div class="digg-widget-header"><h2 class="digg-widget-title digg-sitemap-title" id="sm-start">Start here <span class="digg-sitemap-count">{$sm_start|count}</span></h2></div>
            <ul class="digg-widget-body digg-sitemap-list">
            {foreach $sm_start as $sm_item}
                <li><a href={$sm_item.url|ezurl}>{$sm_item.node.name|wash}</a></li>
            {/foreach}
            </ul>
        </section>
    {/if}
    {foreach $sm_groups as $sm_group}
        <section class="digg-widget digg-sitemap-group{if $sm_group.categories} digg-sitemap-group--wide{/if}" aria-labelledby="sm-{$sm_group.node.node_id}" data-sm-group>
            <div class="digg-widget-header"><h2 class="digg-widget-title digg-sitemap-title" id="sm-{$sm_group.node.node_id}"><a href={$sm_group.url|ezurl}>{$sm_group.node.name|wash}</a> <span class="digg-sitemap-count">{if $sm_group.categories}{$sm_categories|count}{else}{$sm_group.pages|count}{/if}</span></h2></div>
            {if $sm_group.categories}
            <ul class="digg-widget-body digg-sitemap-list digg-sitemap-list--columns">
            {foreach $sm_categories as $sm_category}
                <li><a href={$sm_category.url|ezurl}>{$sm_category.name|wash}</a>{if $sm_category.stories|gt( 0 )} <span class="digg-sitemap-note">{$sm_category.stories}<span class="digg-widget-sr"> stor{if $sm_category.stories|eq( 1 )}y{else}ies{/if}</span></span>{/if}</li>
            {/foreach}
            </ul>
            {else}
            <ul class="digg-widget-body digg-sitemap-list">
            {foreach $sm_group.pages as $sm_page}
                <li><a href={$sm_page.url_alias|ezurl}>{$sm_page.name|wash}</a></li>
            {/foreach}
            </ul>
            {/if}
        </section>
    {/foreach}
    </div>
    <p class="digg-sitemap-none" hidden data-sm-none>Nothing in the sitemap matches.</p>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>
{undef $sm_hidden $sm_shown $sm_kept $sm_limit $sm_sections $sm_categories $sm_url $sm_pages $sm_start $sm_groups $sm_page_count}
{/cache-block}

{* /c, the categories of digg.one (owner request 2026-12-09): one card per category with its figures, in the editor's
   order (priority), the empty categories dimmed at the end; a filter box (javascript/digg_category_cards.js; without
   JavaScript the page is a plain list). In the layout of /tools/top-stories as widgets (parts/digg_layout_open.tpl).

   Figures: fetch( 'diggstats', ... ) (classes/sevenxdiggclonestats.php), rebuilt after activity, at most every few
   minutes. The page is not view-cached (a member's follow buttons are on it); the cards are one cache-block per
   figures version, signed in or not and set of followed categories.
   Override: siteaccess digg override.ini [full_category_root_folder] (object 721, node 687). *}
{set-block scope=root variable=cache_ttl}0{/set-block}
{def $dc_user=fetch( 'user', 'current_user' )
     $dc_signed_in=$dc_user.is_logged_in
     $dc_follow_enabled=eq( ezini( 'Follow', 'Enabled', 'diggstats.ini' ), 'true' )
     $dc_followed=array()
     $dc_version=fetch( 'diggstats', 'version' )}
{if and( $dc_follow_enabled, $dc_signed_in )}{set $dc_followed=fetch( 'diggstats', 'followed', hash( 'user_id', $dc_user.contentobject_id ) )}{/if}

{include uri='design:parts/digg_layout_open.tpl' sidebar_node=$node dark=true()}

{cache-block keys=array( 'dc-cards', $dc_version, $dc_signed_in, $dc_followed|implode( ',' ) ) ignore_content_expiry}
{def $dc_cards=fetch( 'diggstats', 'category_cards' )
     $dc_site=fetch( 'diggstats', 'site' )
     $dc_active=0}
{foreach $dc_cards as $dc_card}{if $dc_card.empty|not}{set $dc_active=$dc_active|inc}{/if}{/foreach}
<section class="digg-widget digg-widget-category dc-page-head" aria-labelledby="select-a-category-first">
    <header class="digg-widget-header">
        <h1 class="digg-widget-title" id="select-a-category-first">Categories</h1>
        <p class="digg-widget-meta">{$dc_cards|count} categories, {$dc_active} with stories. {$dc_site.stories} stories in all, {$dc_site.stories_week} this week; {$dc_site.active_members_week} members active this week.</p>
    </header>
    <div class="digg-widget-body dc-tools">
        <p class="dc-intro">Pick a category to read its stories, or to submit one: a story always goes into a category.</p>
        <form class="dc-filter" role="search" action={$node.url_alias|ezurl} method="get" hidden data-dc-filter-form>
            <label class="dc-filter-label" for="dc-filter-input">Filter categories</label>
            <input class="dc-filter-input" id="dc-filter-input" type="search" name="filter" autocomplete="off" placeholder="Type a name, e.g. linux" aria-describedby="dc-filter-status" />
            <p class="dc-filter-status" id="dc-filter-status" role="status" aria-live="polite"></p>
        </form>
        {if $dc_follow_enabled}
        <ul class="dc-links">
            {if $dc_signed_in}<li><a href={'diggcat/my'|ezurl}>My categories{if $dc_followed|count} ({$dc_followed|count}){/if}</a></li>{/if}
            <li><a href={'diggcat/opml'|ezurl} type="text/x-opml">All category feeds (OPML)</a></li>
        </ul>
        {/if}
    </div>
</section>

<section class="dc-cards" aria-label="Categories">
    <ol class="dc-grid" data-dc-grid>
    {foreach $dc_cards as $dc_card}
        {include uri='design:parts/digg_category_card.tpl' category=$dc_card signed_in=$dc_signed_in follow_enabled=$dc_follow_enabled followed=$dc_followed|contains( $dc_card.node_id )}
    {/foreach}
    </ol>
    <p class="dc-none" hidden data-dc-none>No category matches. <a href={$node.url_alias|ezurl}>Show all</a></p>
</section>
{undef $dc_cards $dc_site $dc_active}
{/cache-block}

{include uri='design:parts/digg_layout_close.tpl'}
{undef $dc_user $dc_signed_in $dc_follow_enabled $dc_followed $dc_version}

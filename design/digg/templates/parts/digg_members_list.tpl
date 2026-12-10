{* The member directory's widgets: head with sort tabs and the find form, the member cards and the pages
   (owner request 2026-12-10). Included by full/members.tpl, inside a cache-block unless a filter is given.
     {include uri='design:parts/digg_members_list.tpl' node=$node sort='active' filter='' offset=0 limit=30 signed_in=false()} *}
{def $dm_titles=hash( 'active', 'Most active', 'newest', 'Newest', 'stories', 'Most stories', 'name', 'A–Z' )
     $dm_order=hash( 'active', 'most active first', 'newest', 'newest first', 'stories', 'most stories first', 'name', 'by name' )
     $dm=fetch( 'diggstats', 'members', hash( 'sort', $sort, 'filter', $filter, 'offset', $offset, 'limit', $limit ) )
     $dm_site=fetch( 'diggstats', 'site' )
     $dm_base=$node.url_alias
     $dm_keep=''
     $dm_here=''}
{if $dm.filter}{set $dm_keep=concat( '/(filter)/', $dm.filter )}{/if}
{set $dm_here=concat( '/', $dm_base, cond( $dm.sort|eq( 'active' ), '', concat( '/(sort)/', $dm.sort ) ), $dm_keep, cond( $dm.offset|gt( 0 ), concat( '/(offset)/', $dm.offset ), '' ) )}
<section class="digg-widget dm-page-head" aria-labelledby="dm-title">
    <header class="digg-widget-header">
        <h1 class="digg-widget-title" id="dm-title">{$node.name|wash}</h1>
        <p class="digg-widget-meta">{$dm.all} members; {$dm_site.members} have shared stories and {$dm_site.active_members_week} were active this week. Open a profile to see what someone shares.</p>
    </header>
    <div class="digg-widget-body dm-tools">
        <nav aria-label="Sort members">
            <ul class="dm-sorts">
            {foreach $dm_titles as $dm_key => $dm_title}
                <li><a class="dm-sort" href={concat( $dm_base, cond( $dm_key|eq( 'active' ), '', concat( '/(sort)/', $dm_key ) ), $dm_keep )|ezurl}{if $dm_key|eq( $dm.sort )} aria-current="page"{/if}>{$dm_title}</a></li>
            {/foreach}
            </ul>
        </nav>
        <form class="dm-find" method="post" action={'diggcat/members'|ezurl} role="search" data-dm-filter-form>
            <label class="dm-find-label" for="dm-find-input">Find a member</label>
            <div class="dm-find-row">
                <input class="digg-search-input dm-find-input" id="dm-find-input" type="search" name="MemberFilter" value="{$dm.words|wash}" maxlength="40" autocomplete="off" placeholder="Type a name" aria-describedby="dm-find-status" data-dm-filter-input />
                <input type="hidden" name="MemberSort" value="{$dm.sort|wash}" />
                <button class="digg-search-submit" type="submit" name="FindButton" value="Find">Find</button>
                {if $dm.filter}<button class="digg-search-submit dm-find-clear" type="submit" name="ClearFilter" value="Show all">Show all</button>{/if}
            </div>
            <p class="dm-find-status" id="dm-find-status" role="status" aria-live="polite" data-dm-filter-status></p>
        </form>
        {if $signed_in}<ul class="dc-links"><li><a href={'diggcat/people'|ezurl}>People I follow</a></li></ul>{/if}
    </div>
</section>

<section class="dc-cards dm-cards" aria-labelledby="dm-summary">
    <p class="dm-summary" id="dm-summary">{if $dm.filter}<strong>{$dm.total}</strong> {if $dm.total|eq( 1 )}member matches{else}members match{/if} &ldquo;{$dm.words|wash}&rdquo;, {$dm_order[$dm.sort]}.{else}<strong>{$dm.all}</strong> members, {$dm_order[$dm.sort]}.{/if}</p>
    {if $dm.items|count}
    <ol class="dc-grid dm-grid" data-dm-grid>
    {foreach $dm.items as $dm_member}
        {include uri='design:parts/digg_member_card.tpl' member=$dm_member signed_in=$signed_in followed=false() back=$dm_here}
    {/foreach}
    </ol>
    <p class="dm-none" hidden data-dm-none>No member on this page matches yet. Press Find to look through all {$dm.all} members.</p>
    {elseif $dm.filter}
    <p class="dm-none">Nobody here goes by &ldquo;{$dm.words|wash}&rdquo; yet. Try a shorter part of the name, or <a href={concat( $dm_base, cond( $dm.sort|eq( 'active' ), '', concat( '/(sort)/', $dm.sort ) ) )|ezurl}>browse all {$dm.all} members</a>.</p>
    {else}
    <p class="dm-none">This page is past the last member. <a href={$dm_base|ezurl}>Start from the first page</a>.</p>
    {/if}
    {include uri='design:parts/digg_pagination.tpl' page_uri=$dm_base item_count=$dm.total item_limit=$dm.limit
             view_parameters=hash( 'offset', $dm.offset, 'sort', cond( $dm.sort|eq( 'active' ), '', $dm.sort ), 'filter', $dm.filter )
             label='Member pages' unit='members'}
</section>
{undef $dm_titles $dm_order $dm $dm_site $dm_base $dm_keep $dm_here}

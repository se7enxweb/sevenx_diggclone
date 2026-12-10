{* Top users (/tools/top-users, object 757) - full view.
   Two rankings of members, counted by fetch( 'diggstats', ... ) in one grouped query each (sevenx_diggclone,
   classes/sevenxdiggclonetopownersfunctioncollection.php): published stories and published comments per owner,
   anonymous excluded, hidden content excluded. Look: stylesheets/digg_top_users.css; tabs: javascript/digg_top_users.js
   (without the script both lists show one below the other, reachable through the anchor links). *}
{set-block scope=root variable=cache_ttl}3600{/set-block}
<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">
<div class="content-view-full">
    <div class="class-category">
       {include uri='design:parts/page_nav_sidebar.tpl' current_node=$node}
{cache-block keys=array( 'digg-top-users', 3 ) expiry=1800 subtree_expiry=687}
{def $lists = array( hash( 'id', 'top-submitters', 'class', 'story', 'title', 'Top submitters', 'unit', 'story', 'units', 'stories', 'empty', 'No stories yet.' ),
                     hash( 'id', 'top-commenters', 'class', 'comment', 'title', 'Top commenters', 'unit', 'comment', 'units', 'comments', 'empty', 'No comments yet.' ) )
     $limit = 50
     $summary = false()
     $items = array()
     $initial = ''}
        <section class="digg-top-users" data-digg-top-users>
            <header class="digg-top-users-head">
                <h1>{$node.name|wash()}</h1>
                <p class="digg-top-users-lead">The members who submit and discuss the most on digg.one. Counts include published, visible stories and comments.</p>
            </header>
            <nav class="digg-top-users-tabs" aria-label="Rankings">
                <ul role="list">
                {foreach $lists as $list}
                    <li><a class="digg-top-users-tab" href="#{$list.id}" data-digg-tab="{$list.id}">{$list.title}</a></li>
                {/foreach}
                </ul>
            </nav>
            {foreach $lists as $list}
            {set $summary = fetch( 'diggstats', 'top_owners_summary', hash( 'class_identifier', $list.class ) )
                 $items = fetch( 'diggstats', 'top_owners', hash( 'class_identifier', $list.class, 'limit', $limit ) )}
            <section class="digg-top-users-panel" id="{$list.id}" data-digg-panel="{$list.id}" aria-labelledby="{$list.id}-title">
                <h2 id="{$list.id}-title">{$list.title}</h2>
                <p class="digg-top-users-summary">{$summary.objects} {cond( $summary.objects|eq( 1 ), $list.unit, $list.units )} by {$summary.owners} {cond( $summary.owners|eq( 1 ), 'member', 'members' )}{if $summary.owners|gt( $limit )}, top {$limit} shown{/if}</p>
                {if $items|count}
                <ol class="digg-top-users-list" role="list">
                {foreach $items as $item}
                    {set $initial = $item.name|trim|extract_left( 1 )|upcase}
                    <li class="digg-top-users-card{if $item.rank|le( 3 )} is-top is-top-{$item.rank}{/if}" data-owner="{$item.owner_id}" data-count="{$item.count}">
                        <span class="digg-top-users-rank" aria-label="Rank {$item.rank}">{$item.rank}</span>
                        {if and( $item.node, $item.node.data_map.image.has_content )}
                        <img class="digg-top-users-avatar" src={$item.node.data_map.image.content['small'].url|ezroot} alt="" width="48" height="48" loading="lazy" decoding="async" />
                        {else}
                        <span class="digg-top-users-avatar is-initials" aria-hidden="true">{if $initial}{$initial|wash()}{else}?{/if}</span>
                        {/if}
                        <span class="digg-top-users-who">
                            {if $item.node}
                            <a class="digg-top-users-name" href={$item.node.url_alias|ezurl}>{$item.name|wash()}</a>
                            {else}
                            <span class="digg-top-users-name">{$item.name|wash()}</span>
                            {/if}
                            <span class="digg-top-users-last">last {$list.unit} <time datetime="{$item.last_published|datetime( 'custom', '%Y-%m-%d' )}">{$item.last_published|l10n( 'shortdate' )}</time></span>
                        </span>
                        <span class="digg-top-users-count"><strong>{$item.count}</strong> {cond( $item.count|eq( 1 ), $list.unit, $list.units )}</span>
                    </li>
                {/foreach}
                </ol>
                {else}
                <p class="digg-top-users-empty">{$list.empty}</p>
                {/if}
            </section>
            {/foreach}
        </section>
{undef $lists $limit $summary $items $initial}
{/cache-block}
    </div>
</div>
</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>

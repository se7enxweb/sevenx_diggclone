{* Top users (/tools/top-users, object 757) - full view.
   Two rankings of members, counted by fetch( 'diggstats', ... ) in one grouped query each (sevenx_diggclone,
   classes/sevenxdiggclonetopownersfunctioncollection.php): published stories and published comments per owner,
   anonymous excluded, hidden content excluded. The first three of each ranking stand on a podium, the rest follow as
   cards; a bar shows each count against the leader's. Look: stylesheets/digg_top_users.css; tabs:
   javascript/digg_top_users.js (without the script both lists show one below the other, reachable by the anchors). *}
{set-block scope=root variable=cache_ttl}3600{/set-block}
<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">
<div class="content-view-full">
    <div class="class-category">
       {include uri='design:parts/page_nav_sidebar.tpl' current_node=$node}
{cache-block keys=array( 'digg-top-users', 5 ) expiry=1800 subtree_expiry=687}
{def $lists = array( hash( 'id', 'top-submitters', 'class', 'story', 'title', 'Top submitters', 'short', 'Submitters', 'unit', 'story', 'units', 'stories', 'empty', 'No stories yet.' ),
                     hash( 'id', 'top-commenters', 'class', 'comment', 'title', 'Top commenters', 'short', 'Commenters', 'unit', 'comment', 'units', 'comments', 'empty', 'No comments yet.' ) )
     $limit = 50
     $recent = currentdate()|sub( 2592000 )
     $data = array()
     $items = array()
     $leader = 1
     $initial = ''}
{foreach $lists as $list}
    {set $data = $data|append( hash( 'list', $list,
                                     'summary', fetch( 'diggstats', 'top_owners_summary', hash( 'class_identifier', $list.class ) ),
                                     'items', fetch( 'diggstats', 'top_owners', hash( 'class_identifier', $list.class, 'limit', $limit ) ) ) )}
{/foreach}
        <section class="digg-top-users" data-digg-top-users>
            <header class="digg-top-users-head">
                <h1>{$node.name|wash()}</h1>
                <p class="digg-top-users-lead">The members who submit and discuss the most on digg.one. Counts include published, visible stories and comments; a green dot marks activity in the last 30 days.</p>
            </header>
            <nav class="digg-top-users-tabs" aria-label="Rankings">
                <ul role="list">
                {foreach $data as $d}
                    <li><a class="digg-top-users-tab" href="#{$d.list.id}" data-digg-tab="{$d.list.id}"><span class="digg-top-users-tab-label"><span class="digg-top-users-tab-top">Top </span>{$d.list.short|downcase}</span> <span class="digg-top-users-tab-count">{$d.summary.owners}<span class="digg-top-users-sr"> members</span></span></a></li>
                {/foreach}
                </ul>
            </nav>
            {foreach $data as $d}
            {set $items = $d.items
                 $leader = cond( $items|count, $items[0].count, 1 )}
            <section class="digg-top-users-panel" id="{$d.list.id}" data-digg-panel="{$d.list.id}" aria-labelledby="{$d.list.id}-title">
                <div class="digg-top-users-panel-head">
                    <h2 id="{$d.list.id}-title">{$d.list.title}</h2>
                    <p class="digg-top-users-summary"><strong>{$d.summary.objects}</strong> {cond( $d.summary.objects|eq( 1 ), $d.list.unit, $d.list.units )} by <strong>{$d.summary.owners}</strong> {cond( $d.summary.owners|eq( 1 ), 'member', 'members' )}{if $d.summary.owners|gt( $limit )}, top {$limit} shown{/if}</p>
                </div>
                {if $items|count}
                {foreach $items as $index => $item}
                {if $index|eq( 0 )}<ol class="digg-top-users-podium" role="list">{/if}
                {if $index|eq( 3 )}</ol><ol class="digg-top-users-list" role="list" start="4">{/if}
                    {set $initial = $item.name|trim|extract_left( 1 )|upcase}
                    <li class="digg-top-users-card{if $index|lt( 3 )} is-podium is-rank-{$item.rank}{/if}" data-owner="{$item.owner_id}" data-count="{$item.count}">
                        <span class="digg-top-users-rank"><span class="digg-top-users-sr">Rank </span>{$item.rank}</span>
                        <span class="digg-top-users-face">
                        {if and( $item.node, $item.node.data_map.image.has_content )}
                            <img class="digg-top-users-avatar" src={$item.node.data_map.image.content['small'].url|ezroot} alt="" width="56" height="56" loading="lazy" decoding="async" />
                        {else}
                            <span class="digg-top-users-avatar is-initials" aria-hidden="true">{if $initial}{$initial|wash()}{else}?{/if}</span>
                        {/if}
                        {if $item.last_published|gt( $recent )}<span class="digg-top-users-active" title="Active in the last 30 days"><span class="digg-top-users-sr">active in the last 30 days</span></span>{/if}
                        </span>
                        <span class="digg-top-users-who">
                            {if $item.node}
                            <a class="digg-top-users-name" href={$item.node.url_alias|ezurl}>{$item.name|wash()}</a>
                            {else}
                            <span class="digg-top-users-name">{$item.name|wash()}</span>
                            {/if}
                            <span class="digg-top-users-last">last {$d.list.unit} <time datetime="{$item.last_published|datetime( 'custom', '%Y-%m-%d' )}">{$item.last_published|l10n( 'shortdate' )}</time></span>
                        </span>
                        <span class="digg-top-users-count"><strong>{$item.count}</strong> {cond( $item.count|eq( 1 ), $d.list.unit, $d.list.units )}</span>
                        <meter class="digg-top-users-share" min="0" max="{$leader}" value="{$item.count}" aria-hidden="true">{$item.count}</meter>
                    </li>
                {/foreach}
                </ol>
                {else}
                <p class="digg-top-users-empty">{$d.list.empty}</p>
                {/if}
            </section>
            {/foreach}
        </section>
{undef $lists $limit $recent $data $items $leader $initial}
{/cache-block}
    </div>
</div>
</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>

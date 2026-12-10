{* One member card of /users/members (owner request 2026-12-10): avatar (initials without a picture), name, rank among
   submitters, member since, stories, diggs given and received, comments, top categories, last activity and the
   profile link, followers and the Follow button (2026-12-10). Public profile facts only. Everything comes from
   fetch( 'diggstats', 'members' ), one page at once.
     {include uri='design:parts/digg_member_card.tpl' member=$member signed_in=false() followed=false() back='/users/members'}
   Shell and figures: stylesheets/digg_category_cards.css (.dc-card, .dc-stats); the rest: digg_widgets.css (.dm-*). *}
{def $mc=$member}
<li class="dc-card dm-card{if $mc.categories|count} dc-accent-{$mc.categories[0].accent}{/if}" id="member-{$mc.id}" data-dm-filter="{$mc.name|downcase|wash}">
    <article class="dc-card-inner" aria-labelledby="dm-name-{$mc.id}">
        <header class="dm-card-head">
            <a class="dm-avatar-link" href={$mc.url|ezurl} tabindex="-1" aria-hidden="true">{if $mc.image}<img class="dc-avatar dm-avatar" src={$mc.image|ezroot} alt="" width="56" height="56" loading="lazy" decoding="async" />{else}<span class="dc-avatar dm-avatar dc-avatar--t{$mc.tone}">{$mc.initial|wash}</span>{/if}</a>
            <div class="dm-who">
                <h2 class="dm-name" id="dm-name-{$mc.id}"><a href={$mc.url|ezurl}>{$mc.name|wash}</a></h2>
                <p class="dm-since">Member since <time datetime="{$mc.since|datetime( 'custom', '%Y-%m-%d' )}">{$mc.since|datetime( 'custom', '%M %Y' )}</time>{if $mc.rank|gt( 0 )}<a class="dc-rank" href={'tools/top-users'|ezurl} title="Rank among submitters by stories">#{$mc.rank}</a>{/if}</p>
            </div>
        </header>
        <dl class="dc-stats">
            <div class="dc-stat"><dt>Stories</dt><dd>{$mc.stories}</dd></div>
            <div class="dc-stat"><dt>Comments</dt><dd>{$mc.comments}</dd></div>
            <div class="dc-stat"><dt>Diggs given</dt><dd>{$mc.diggs_given}</dd></div>
            <div class="dc-stat"><dt>Diggs received</dt><dd>{$mc.diggs_received}</dd></div>
        </dl>
        {if $mc.categories|count}
        <ul class="dm-cats" aria-label="Top categories of {$mc.name|wash}">
            {foreach $mc.categories as $cat}
            <li><a class="dc-member-cat dc-accent-{$cat.accent}" href={$cat.url|ezurl}><img class="dc-member-cat-icon" src={concat( 'categories/', $cat.icon )|ezimage} alt="" width="20" height="20" loading="lazy" decoding="async" />{$cat.name|wash} <span class="dc-count">{$cat.count}</span></a></li>
            {/foreach}
        </ul>
        {/if}
        <footer class="dc-card-foot">
            {if $mc.last_active|gt( 0 )}<span class="dc-last">Active {include uri='design:parts/digg_ago.tpl' time=$mc.last_active}</span>{else}<span class="dc-last">Joined {include uri='design:parts/digg_ago.tpl' time=$mc.since}</span>{/if}
            <span class="dm-followers" data-dm-followers="{$mc.id}">{$mc.followers} follower{if $mc.followers|ne( 1 )}s{/if}</span>
            <span class="dc-actions">
                {include uri='design:parts/digg_member_follow_button.tpl' member_id=$mc.id name=$mc.name signed_in=$signed_in followed=$followed back=$back}
                <a class="dc-button" href={$mc.url|ezurl}>View profile<span class="dc-sr"> of {$mc.name|wash}</span></a>
            </span>
        </footer>
    </article>
</li>
{undef $mc}

{* The figures of one category at the top of its page (owner request 2026-12-09): trend, stories (and this week),
   diggs, comments, active members with their avatars, the 30-day sparkline and the last activity; the same figures as
   its card on /c (fetch( 'diggstats', 'category' ), classes/sevenxdiggclonestats.php).
     {include uri='design:parts/digg_category_stats.tpl' node_id=$node.node_id} *}
{def $c=fetch( 'diggstats', 'category', hash( 'node_id', $node_id ) )
     $trend_label=hash( 'hot', 'Hot', 'rising', 'Rising', 'quiet', 'Quiet' )}
{if $c}
<div class="dc-head-stats dc-accent-{$c.accent}">
    <div class="dc-head-row">
        <img class="dc-icon dc-head-icon" src={concat( 'categories/', $c.icon )|ezimage} alt="" width="40" height="40" decoding="async" />
        {if $c.empty|not}<span class="dc-badge dc-badge--{$c.trend}" title="{$c.this_week} stories, diggs and comments in the last 7 days, {$c.last_week} in the 7 before">{$trend_label[$c.trend]}</span>{/if}
        {if $c.last_activity}<span class="dc-last">Active {include uri='design:parts/digg_ago.tpl' time=$c.last_activity}</span>{/if}
        {if $c.followers|gt( 0 )}<span class="dc-followers">{$c.followers} follower{if $c.followers|ne( 1 )}s{/if}</span>{/if}
    </div>
    <dl class="dc-stats dc-stats--wide">
        <div class="dc-stat"><dt>Stories</dt><dd>{$c.stories}{if $c.stories_week|gt( 0 )} <span class="dc-stat-new">+{$c.stories_week} this week</span>{/if}</dd></div>
        <div class="dc-stat"><dt>Diggs</dt><dd>{$c.diggs}</dd></div>
        <div class="dc-stat"><dt>Comments</dt><dd>{$c.comments}</dd></div>
        <div class="dc-stat"><dt>Members</dt><dd>{$c.members_30} <span class="dc-stat-note">active, 30 days</span></dd></div>
    </dl>
    <div class="dc-head-row">
        <figure class="dc-spark-figure">
            <svg class="dc-spark" viewBox="0 0 120 32" width="120" height="32" role="img" aria-label="Last 30 days: {$c.spark.stories} stor{if $c.spark.stories|eq( 1 )}y{else}ies{/if} (bars), {$c.spark.diggs} digg{if $c.spark.diggs|ne( 1 )}s{/if} (line)" focusable="false"><path class="dc-spark-base" d="M0 31.5h120" />{if $c.spark.bars}<path class="dc-spark-bars" d="{$c.spark.bars}" />{/if}<polyline class="dc-spark-line" points="{$c.spark.line}" /></svg>
            <figcaption class="dc-spark-caption">30 days: <span class="dc-key dc-key--bars">{$c.spark.stories} stor{if $c.spark.stories|eq( 1 )}y{else}ies{/if}</span> <span class="dc-key dc-key--line">{$c.spark.diggs} digg{if $c.spark.diggs|ne( 1 )}s{/if}</span></figcaption>
        </figure>
        {if $c.avatars|count}
        <ul class="dc-avatars" aria-label="Most active members, last 30 days">
            {foreach $c.avatars as $person}
            <li><a href={$person.url|ezurl} title="{$person.name|wash}">{if $person.image}<img class="dc-avatar" src={$person.image|ezroot} alt="{$person.name|wash}" width="28" height="28" loading="lazy" decoding="async" />{else}<span class="dc-avatar dc-avatar--t{$person.tone}" aria-hidden="true">{$person.initial|wash}</span><span class="dc-sr">{$person.name|wash}</span>{/if}</a></li>
            {/foreach}
        </ul>
        {/if}
    </div>
</div>
{/if}
{undef $c $trend_label}

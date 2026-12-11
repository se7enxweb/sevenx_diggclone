{* One category card of /c (owner request 2026-12-09): icon and accent, name, trend badge, description, figures,
   30-day sparkline, active members, latest and top story of the week, three newest stories with their diggs, every
   item of the category (closed list), feed and follow. All figures come from fetch( 'diggstats', 'category_cards' ) (classes/sevenxdiggclonestats.php).
     {include uri='design:parts/digg_category_card.tpl' category=$category signed_in=true() followed=false()}
   Styles: stylesheets/digg_category_cards.css; filter and "ago": javascript/digg_category_cards.js. *}
{def $c=$category
     $c_back='/c'
     $trend_label=hash( 'hot', 'Hot', 'rising', 'Rising', 'quiet', 'Quiet' )}
{if is_set( $back )}{set $c_back=$back}{/if}
<li class="dc-card dc-accent-{$c.accent}{if $c.empty} dc-card--empty{/if}" data-node-id="{$c.node_id}" id="cat-{$c.slug|wash}" data-dc-filter="{concat( $c.name, ' ', $c.slug, ' ', $c.description )|downcase|wash}">
    <article class="dc-card-inner" aria-labelledby="dc-title-{$c.node_id}">
        <header class="dc-card-head">
            <a class="dc-icon-link" href={$c.url|ezurl} tabindex="-1" aria-hidden="true"><img class="dc-icon" src={concat( 'categories/', $c.icon )|ezimage} alt="" width="48" height="48" loading="lazy" decoding="async" /></a>
            <div class="dc-card-titles">
                <h2 class="dc-card-title" id="dc-title-{$c.node_id}"><a href={$c.url|ezurl}>{$c.name|wash}</a></h2>
                {if $c.empty|not}<span class="dc-badge dc-badge--{$c.trend}" title="{$c.this_week} stories, diggs and comments in the last 7 days, {$c.last_week} in the 7 before">{$trend_label[$c.trend]}</span>{/if}
            </div>
        </header>
        {if $c.description}<p class="dc-card-desc">{$c.description|wash}</p>{/if}

        {if $c.empty}
        <p class="dc-card-empty-note">No stories here yet.</p>
        {if $signed_in}
        <form class="dc-submit-form" method="post" action={'content/action'|ezurl}>
            <input type="hidden" name="ContentNodeID" value="{$c.node_id}" />
            <input type="hidden" name="ContentObjectID" value="{$c.object_id}" />
            <input type="hidden" name="NodeID" value="{$c.node_id}" />
            {* the images category takes images (class 31), the others stories (47), as the submit menu (menu/dropdown.tpl) *}
            <input type="hidden" name="ClassID" value="{if $c.node_id|eq( 828 )}31{else}47{/if}" />
            <button type="submit" name="NewButton" value="Submit" class="dc-button dc-button--primary">Be the first to submit</button>
        </form>
        {else}
        <p class="dc-card-empty-note"><a class="dc-button dc-button--primary" href={'user/login'|ezurl}>Be the first to submit</a></p>
        {/if}
        {else}
        <dl class="dc-stats">
            <div class="dc-stat"><dt>Stories</dt><dd>{$c.stories}{if $c.stories_week|gt( 0 )} <span class="dc-stat-new">+{$c.stories_week} this week</span>{/if}</dd></div>
            <div class="dc-stat"><dt>Diggs</dt><dd>{$c.diggs}</dd></div>
            <div class="dc-stat"><dt>Comments</dt><dd>{$c.comments}</dd></div>
            <div class="dc-stat"><dt>Members</dt><dd>{$c.members_30} <span class="dc-stat-note">active, 30 days</span></dd></div>
        </dl>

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

        <div class="dc-highlights">
            {if $c.latest}
            <p class="dc-highlight"><span class="dc-highlight-label">Latest</span> <a href={$c.latest.url|ezurl}>{$c.latest.name|wash}</a> {include uri='design:parts/digg_ago.tpl' time=$c.latest.published}</p>
            {/if}
            {if $c.top_week}
            <p class="dc-highlight"><span class="dc-highlight-label">Top this week</span> <a href={$c.top_week.url|ezurl}>{$c.top_week.name|wash}</a> <span class="dc-count">{$c.top_week.diggs} digg{if $c.top_week.diggs|ne( 1 )}s{/if}</span></p>
            {/if}
        </div>

        {if $c.previews|count}
        <ol class="dc-previews" aria-label="Newest stories in {$c.name|wash}">
            {foreach $c.previews as $story}
            <li><a href={$story.url|ezurl}>{$story.name|wash}</a> <span class="dc-count" title="{$story.diggs} diggs, {$story.comments} comments">{$story.diggs}</span></li>
            {/foreach}
        </ol>
        {/if}
        {/if}

        {* every item of the category, newest first (owner request 2026-12-10): closed by default; the filter searches
           them and opens the list of a category that matches only through its items *}
        {if $c.item_count|gt( 0 )}
        <details class="dc-items" data-dc-items>
            <summary class="dc-items-summary">All {$c.item_count} item{if $c.item_count|ne( 1 )}s{/if} in {$c.name|wash}</summary>
            <ol class="dc-item-list">
                {foreach $c.items as $item}
                <li data-dc-item="{$item.name|downcase|wash}"><a href={$item.url|ezurl}>{$item.name|wash}</a></li>
                {/foreach}
            </ol>
        </details>
        {/if}

        <footer class="dc-card-foot">
            {if $c.last_activity}<span class="dc-last">Active {include uri='design:parts/digg_ago.tpl' time=$c.last_activity}</span>{/if}
            {if $c.followers|gt( 0 )}<span class="dc-followers">{$c.followers} follower{if $c.followers|ne( 1 )}s{/if}</span>{/if}
            <span class="dc-actions">
                {if $c.feed}<a class="dc-feed" href={$c.feed|ezurl} title="Atom feed of {$c.name|wash}" type="application/atom+xml"><span class="dc-feed-icon" aria-hidden="true"></span>Atom</a>{/if}
                {if is_set( $follow_enabled )}{if $follow_enabled}{include uri='design:parts/digg_follow_button.tpl' category=$c signed_in=$signed_in followed=$followed back=$c_back}{/if}{/if}
            </span>
        </footer>
    </article>
</li>
{undef $c $c_back $trend_label}

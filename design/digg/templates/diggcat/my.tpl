{* diggcat/my (owner request 2026-12-09): the categories the member follows, as the cards of /c, and their newest
   stories. Variables from modules/diggcat/my.php: $categories (figures of sevenxDiggCloneStats), $stories (newest
   first, up to three per category), $followed (node ids). *}
{include uri='design:parts/digg_layout_open.tpl' dark=true()}

<section class="digg-widget digg-widget-category dc-page-head" aria-labelledby="dc-my-title">
    <header class="digg-widget-header">
        <h1 class="digg-widget-title" id="dc-my-title">My categories</h1>
        <p class="digg-widget-meta">{if $categories|count}You follow {$categories|count} categor{if $categories|count|eq( 1 )}y{else}ies{/if}.{else}You follow no category yet.{/if}</p>
    </header>
    <div class="digg-widget-body dc-tools">
        <ul class="dc-links">
            <li><a href={'c'|ezurl}>All categories</a></li>
            <li><a href={'diggcat/opml'|ezurl} type="text/x-opml">All category feeds (OPML)</a></li>
        </ul>
    </div>
</section>

{if $stories|count}
<section class="digg-widget dc-my-stories" aria-labelledby="dc-my-stories-title">
    <header class="digg-widget-header"><h2 class="digg-widget-title" id="dc-my-stories-title">Newest in your categories</h2></header>
    <div class="digg-widget-body">
        <ol class="dc-previews dc-my-list">
        {foreach $stories as $story}
            <li><span class="dc-my-story"><a href={$story.url|ezurl}>{$story.name|wash}</a> <span class="dc-my-meta"><a class="dc-my-cat dc-accent-{$story.category.accent}" href={$story.category.url|ezurl}>{$story.category.name|wash}</a> {include uri='design:parts/digg_ago.tpl' time=$story.published}</span></span> <span class="dc-count" title="{$story.diggs} diggs, {$story.comments} comments">{$story.diggs}</span></li>
        {/foreach}
        </ol>
    </div>
</section>
{/if}

<section class="dc-cards" aria-label="Followed categories" data-dc-my>
    {if $categories|count}
    <ol class="dc-grid" data-dc-grid>
    {foreach $categories as $category}
        {include uri='design:parts/digg_category_card.tpl' category=$category signed_in=true() follow_enabled=true() followed=true() back='/diggcat/my'}
    {/foreach}
    </ol>
    {else}
    <p class="dc-none">Pick categories on <a href={'c'|ezurl}>the categories page</a> with their Follow buttons; their newest stories then show here.</p>
    {/if}
</section>

{include uri='design:parts/digg_layout_close.tpl'}

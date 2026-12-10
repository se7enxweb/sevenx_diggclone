{* digg spy's one list (digg/overview.tpl, owner request 2026-12-09): the votes, the most recently cast first, each a
   card (parts/digg_spy_card.tpl, rendered by sevenxDiggCloneSpyFeed and passed in as HTML), with the live controls on
   the first page. The controls stay hidden without script; javascript/digg_spy.js shows them, polls
   /spy/feed/<5 s bucket> at the chosen rate (Off, 5, 10, 30, 60 s), puts new cards on top and announces them in
   the status line (aria-live polite). Styles: stylesheets/digg_widgets.css. *}
<section class="digg-widget digg-widget-activity" aria-labelledby="digg-spy-activity-title">
    <header class="digg-widget-header">
        <h2 class="digg-widget-title" id="digg-spy-activity-title">{'Recent diggs'|i18n( 'design/digg/spy/overview' )}</h2>
        <p class="digg-widget-meta">{'Who dugg what, the latest votes first.'|i18n( 'design/digg/spy/overview' )}</p>
    </header>
    {if $view_parameters.offset|int|eq( 0 )}
    <div class="digg-widget-body digg-spy-live" id="digg-spy-live" data-feed="{'/spy/feed'|ezurl( 'no' )}" data-version="{$activity_version}" hidden>
        <label class="digg-spy-live-label" for="digg-spy-rate">{'Live updates'|i18n( 'design/digg/spy/overview' )}</label>
        <select class="digg-search-select digg-spy-rate" id="digg-spy-rate">
            <option value="0">{'Off'|i18n( 'design/digg/spy/overview' )}</option>
            <option value="5">{'every 5 seconds'|i18n( 'design/digg/spy/overview' )}</option>
            <option value="10">{'every 10 seconds'|i18n( 'design/digg/spy/overview' )}</option>
            <option value="30">{'every 30 seconds'|i18n( 'design/digg/spy/overview' )}</option>
            <option value="60">{'every minute'|i18n( 'design/digg/spy/overview' )}</option>
        </select>
        <button type="button" class="digg-spy-button digg-spy-pause" aria-pressed="false">{'Pause'|i18n( 'design/digg/spy/overview' )}</button>
        <button type="button" class="digg-spy-button digg-spy-new" hidden></button>
        <span class="digg-spy-status" role="status" aria-live="polite"></span>
    </div>
    {/if}
    {if $activity|count}
    <ol class="digg-widget-body digg-spy-feed" role="list">
    {foreach $activity as $entry}
        {$entry.card}
    {/foreach}
    </ol>
    {else}
    <div class="digg-widget-body">
        <p>{'There are no objects that have collected any information.'|i18n( 'design/admin/infocollector/overview' )}</p>
    </div>
    {/if}
    {if $activity_total|gt( $limit )}
    <div class="digg-widget-footer">
    {include name=navigator
             uri='design:navigator/google.tpl'
             page_uri='/spy/overview'
             item_count=$activity_total
             view_parameters=$view_parameters
             item_limit=$limit}
    </div>
    {/if}
</section>

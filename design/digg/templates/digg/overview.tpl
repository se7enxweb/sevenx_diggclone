{* spy/overview (design digg): digg spy in the layout of /tools/top-stories (full/topstories.tpl): the What's Digg box,
   then the categories sidebar (parts/page_nav_sidebar.tpl) beside a column of widgets: the spy heading with the
   items-per-page choice (user preference admin_infocollector_list_limit, as before) and one list of the votes, the
   most recently cast first, each with its voter and its story, live updated (parts/digg_spy_activity.tpl,
   parts/digg_spy_card.tpl, javascript/digg_spy.js), paged by the (offset) view parameter.
   Data: modules/spy/overview.php, spyfeed.php. Styles: stylesheets/digg_widgets.css (design.ini FrontendCSSFileList). *}
{let number_of_items=min( ezpreference( 'admin_infocollector_list_limit' ), 3)|choose( 10, 10, 25, 50 )}
{def $digg_sidebar_node=fetch( 'content', 'node', hash( 'node_id', ezini( 'NodeSettings', 'RootNode', 'content.ini' ) ) )}

{include uri='design:parts/whats_digg_sidebar.tpl'}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-category digg-widgets-page">

        {include uri='design:parts/page_nav_sidebar.tpl' current_node=$digg_sidebar_node}

        <div class="content-view-children float-break digg-widgets">

            <section class="digg-widget digg-widget-spy" aria-labelledby="digg-spy-title">
                <header class="digg-widget-header">
                    {* 'Digg spy (%object_count)'|i18n *}
                    <h1 class="digg-widget-title" id="digg-spy-title">{"Digg Spy : See what's happening on Digg Today!"|i18n( 'design/digg/spy/overview' )|wash}</h1>
                    <p class="digg-widget-meta">{'Every digg as it happens: who dugg which story.'|i18n( 'design/digg/spy/overview' )}</p>
                </header>
{if $activity|count}
                <div class="digg-widget-body digg-widget-toolbar">
                    <span class="digg-widget-toolbar-label">{'Votes per page'|i18n( 'design/digg/spy/overview' )}</span>
                    <p class="table-preferences digg-widget-choice">
                    {switch match=$number_of_items}
                    {case match=25}
                    <a href={'/user/preferences/set/admin_infocollector_list_limit/1'|ezurl}>10</a>
                    <span class="current">25</span>
                    <a href={'/user/preferences/set/admin_infocollector_list_limit/3'|ezurl}>50</a>
                    {/case}

                    {case match=50}
                    <a href={'/user/preferences/set/admin_infocollector_list_limit/1'|ezurl}>10</a>
                    <a href={'/user/preferences/set/admin_infocollector_list_limit/2'|ezurl}>25</a>
                    <span class="current">50</span>
                    {/case}

                    {case}
                    <span class="current">10</span>
                    <a href={'/user/preferences/set/admin_infocollector_list_limit/2'|ezurl}>25</a>
                    <a href={'/user/preferences/set/admin_infocollector_list_limit/3'|ezurl}>50</a>
                    {/case}
                    {/switch}
                    </p>
                </div>
{/if}
            </section>

            {include uri='design:parts/digg_spy_activity.tpl'}
        </div>
    </div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>

{undef $digg_sidebar_node}
{/let}

{* content/search (design digg): the search page in the layout of /tools/top-stories (full/topstories.tpl): the What's
   Digg box, then the categories sidebar (parts/page_nav_sidebar.tpl) beside a column of widgets: the search box, the
   results (count, line views, pages by the (offset) view parameter) or, when nothing matched, tips and places to browse.
   The search itself is unchanged: SearchText by GET (the search module reads it), offset as a view parameter.
   Styles: stylesheets/digg_widgets.css (design.ini FrontendCSSFileList). *}
{let search=false()}
{section show=$use_template_search}
    {set page_limit=10}
    {set search=fetch(content,search,
                      hash(text,$search_text,
                           section_id,$search_section_id,
                           subtree_array,$search_subtree_array,
                           sort_by,array('modified',false()),
                           offset,$view_parameters.offset,
                           limit,$page_limit))}
    {set search_result=$search['SearchResult']}
    {set search_count=$search['SearchCount']}
    {set stop_word_array=$search['StopWordArray']}
    {set search_data=$search}
{/section}
{def $digg_sidebar_node=fetch( 'content', 'node', hash( 'node_id', ezini( 'NodeSettings', 'RootNode', 'content.ini' ) ) )
     $digg_search_query=$search_text|trim
     $digg_search_first=$view_parameters.offset|int|sum( 1 )
     $digg_search_last=min( $view_parameters.offset|int|sum( $page_limit ), $search_count )}

{include uri='design:parts/whats_digg_sidebar.tpl'}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-category digg-widgets-page">

        {include uri='design:parts/page_nav_sidebar.tpl' current_node=$digg_sidebar_node}

        <div class="content-view-children float-break digg-widgets">

            <section class="digg-widget digg-widget-search" aria-labelledby="digg-search-title">
                <header class="digg-widget-header">
                    <h1 class="digg-widget-title" id="digg-search-title">{"Search"|i18n("design/ezwebin/content/search")}</h1>
                    <p class="digg-widget-meta">{"Find stories, videos, comments and members on %name."|i18n("design/digg/content/search",, hash( '%name', ezini( 'BrandSettings', 'Name', 'diggbrand.ini' ) ))|wash}</p>
                </header>
                <div class="digg-widget-body">
                    <form class="digg-search-form" action={"/content/search/"|ezurl} method="get" role="search">
                        <label class="digg-widget-sr" for="Search">{"Search"|i18n("design/ezwebin/content/search")}</label>
                        <div class="digg-search-form-row">
                            <input class="digg-search-input" type="search" size="20" name="SearchText" id="Search" value="{$search_text|wash}" placeholder="{'Search %name'|i18n('design/digg/content/search',, hash( '%name', ezini( 'BrandSettings', 'Name', 'diggbrand.ini' ) ))|wash}" />
                            <input class="digg-search-submit" name="SearchButton" type="submit" value="{'Search'|i18n('design/ezwebin/content/search')}" />
                        </div>
                    </form>
                    {let adv_url=concat('/content/advancedsearch/',$search_text|count_chars()|gt(0)|choose('',concat('?SearchText=',$search_text|urlencode)))|ezurl}
                    <p class="digg-widget-note">{"For more options try the %1Advanced search%2"|i18n("design/ezwebin/content/search","The parameters are link start and end tags.",array(concat("<a href=",$adv_url,">"),"</a>"))}</p>
                    {/let}
                    {section show=$stop_word_array}
                    <p class="digg-widget-note">
                        {"The following words were excluded from the search:"|i18n("design/ezwebin/content/search")}
                        {section name=StopWord loop=$stop_word_array}
                            {$StopWord:item.word|wash}
                            {delimiter}, {/delimiter}
                        {/section}
                    </p>
                    {/section}
                </div>
            </section>

{if $search_count|gt( 0 )}
            <section class="digg-widget digg-widget-results" aria-labelledby="digg-search-results-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-search-results-title">{'Search for "%1" returned %2 matches'|i18n("design/ezwebin/content/search",,array($search_text|wash,$search_count))}</h2>
                    {if $digg_search_first|le( $digg_search_last )}
                    <p class="digg-widget-meta">{'Showing %1 to %2 of %3'|i18n('design/digg/content/search',,array($digg_search_first,$digg_search_last,$search_count))}</p>
                    {/if}
                </header>
                {* the results stay outside the search form: each carries its own digg vote form *}
                <div class="digg-widget-body digg-widget-items">
                {section name=SearchResult loop=$search_result show=$search_result sequence=array(bglight,bgdark)}
                    {node_view_gui view=line sequence=$:sequence use_url_translation=$use_url_translation content_node=$:item}
                {/section}
                </div>
                <div class="digg-widget-footer">
                {include name=Navigator
                         uri='design:navigator/google.tpl'
                         page_uri='/content/search'
                         page_uri_suffix=concat('?SearchText=',$search_text|urlencode,$search_timestamp|gt(0)|choose('',concat('&SearchTimestamp=',$search_timestamp)))
                         item_count=$search_count
                         view_parameters=$view_parameters
                         item_limit=$page_limit}
                </div>
            </section>
{elseif $digg_search_query|eq( '' )}
            <section class="digg-widget digg-widget-empty" aria-labelledby="digg-search-empty-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-search-empty-title">{'What are you looking for?'|i18n('design/digg/content/search')}</h2>
                </header>
                <div class="digg-widget-body">
                    <p>{'Type a word or two in the search box above, or start from one of these:'|i18n('design/digg/content/search')}</p>
                    {include uri='design:parts/digg_search_browse_links.tpl'}
                </div>
            </section>
{else}
            <section class="digg-widget digg-widget-noresults" aria-labelledby="digg-search-noresults-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-search-noresults-title">{'No results were found when searching for "%1".'|i18n("design/ezwebin/content/search",,array($search_text|wash))}</h2>
                </header>
                <div class="digg-widget-body">
                    <p class="digg-widget-subtitle">{'Search tips'|i18n('design/ezwebin/content/search')}</p>
                    <ul class="digg-widget-tips">
                        <li>{'Check spelling of keywords.'|i18n('design/ezwebin/content/search')}</li>
                        <li>{'Try changing some keywords (eg, "car" instead of "cars").'|i18n('design/ezwebin/content/search')}</li>
                        <li>{'Try searching with less specific keywords.'|i18n('design/ezwebin/content/search')}</li>
                        <li>{'Reduce number of keywords to get more results.'|i18n('design/ezwebin/content/search')}</li>
                    </ul>
                    <p class="digg-widget-subtitle">{'Or browse the stories:'|i18n('design/digg/content/search')}</p>
                    {include uri='design:parts/digg_search_browse_links.tpl'}
                </div>
            </section>
{/if}

        </div>
    </div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>

{undef $digg_sidebar_node $digg_search_query $digg_search_first $digg_search_last}
{/let}

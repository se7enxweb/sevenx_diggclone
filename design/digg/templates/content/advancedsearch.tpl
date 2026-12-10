{* content/advancedsearch (design digg): the advanced search in the layout of /tools/top-stories, like content/search.tpl:
   the What's Digg box, then the categories sidebar (parts/page_nav_sidebar.tpl) beside a column of widgets: the
   advanced search form (all words, exact phrase, published, per page, the subtree kept as hidden fields), then the
   results (count, "Showing x to y of n", line views, pages by the (offset) view parameter with the form's own GET
   parameters as suffix, as the module needs them), no matches (tips and places to browse) or, before a search, an
   empty state. Fetch, filters and parameters are those of ezwebin's content/advancedsearch.tpl, unchanged.
   Styles: stylesheets/digg_widgets.css (design.ini FrontendCSSFileList). *}
{def $search=false()}
{if $use_template_search}
    {set $page_limit=10}
    {switch match=$search_page_limit}
    {case match=1}
        {set $page_limit=5}
    {/case}
    {case match=2}
        {set $page_limit=10}
    {/case}
    {case match=3}
        {set $page_limit=20}
    {/case}
    {case match=4}
        {set $page_limit=30}
    {/case}
    {case match=5}
        {set $page_limit=50}
    {/case}
    {/switch}
    {set $search=fetch(content,search,
                      hash(text,$search_text,
                           section_id,$search_section_id,
                           subtree_array,$search_sub_tree,
                           class_id,$search_contentclass_id,
                           class_attribute_id,$search_contentclass_attribute_id,
                           offset,$view_parameters.offset,
                           publish_date,$search_date,
                           limit,$page_limit))}
    {set $search_result=$search['SearchResult']}
    {set $search_count=$search['SearchCount']}
    {set $stop_word_array=$search['StopWordArray']}
    {set $search_data=$search}
{/if}
{def $digg_sidebar_node=fetch( 'content', 'node', hash( 'node_id', ezini( 'NodeSettings', 'RootNode', 'content.ini' ) ) )
     $digg_search_done=or( $search_text, eq( ezini( 'SearchSettings', 'AllowEmptySearch', 'site.ini' ), 'enabled' ) )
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

            <section class="digg-widget digg-widget-search digg-widget-advanced" aria-labelledby="digg-advsearch-title">
                <header class="digg-widget-header">
                    <h1 class="digg-widget-title" id="digg-advsearch-title">{'Advanced search'|i18n( 'design/ezwebin/content/advancedsearch' )}</h1>
                    <p class="digg-widget-meta">{'Narrow the search by words, an exact phrase and when it was published.'|i18n( 'design/digg/content/advancedsearch' )}</p>
                </header>
                <div class="digg-widget-body">
                    <form class="digg-search-form digg-advsearch-form" action={"/content/advancedsearch/"|ezurl} method="get" role="search">
                        <div class="digg-advsearch-field">
                            <label class="digg-advsearch-label" for="digg-advsearch-all">{'Search all the words'|i18n( 'design/ezwebin/content/advancedsearch' )}</label>
                            <input class="digg-search-input" id="digg-advsearch-all" type="search" size="40" name="SearchText" value="{$full_search_text|wash}" />
                        </div>
                        <div class="digg-advsearch-field">
                            <label class="digg-advsearch-label" for="digg-advsearch-phrase">{'Search the exact phrase'|i18n( 'design/ezwebin/content/advancedsearch' )}</label>
                            <input class="digg-search-input" id="digg-advsearch-phrase" type="text" size="40" name="PhraseSearchText" value="{$phrase_search_text|wash}" />
                        </div>
                        <div class="digg-advsearch-row">
                            <div class="digg-advsearch-field">
                                <label class="digg-advsearch-label" for="digg-advsearch-date">{'Published'|i18n( 'design/ezwebin/content/advancedsearch' )}</label>
                                <select class="digg-search-select" id="digg-advsearch-date" name="SearchDate">
                                <option value="-1" {if eq( $search_date, '-1' )}selected="selected"{/if}>{'Any time'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="1" {if eq( $search_date, '1' )}selected="selected"{/if}>{'Last day'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="2" {if eq( $search_date, '2' )}selected="selected"{/if}>{'Last week'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="3" {if eq( $search_date, '3' )}selected="selected"{/if}>{'Last month'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="4" {if eq( $search_date, '4' )}selected="selected"{/if}>{'Last three months'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="5" {if eq( $search_date, '5' )}selected="selected"{/if}>{'Last year'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                </select>
                            </div>
                            {if $use_template_search}
                            <div class="digg-advsearch-field">
                                <label class="digg-advsearch-label" for="digg-advsearch-limit">{'Display per page'|i18n( 'design/ezwebin/content/advancedsearch' )}</label>
                                <select class="digg-search-select" id="digg-advsearch-limit" name="SearchPageLimit">
                                <option value="1" {if eq( $search_page_limit,1 )}selected="selected"{/if}>{'5 items'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="2" {if or( array( 1, 2, 3, 4, 5 )|contains( $search_page_limit )|not, eq( $search_page_limit, 2 ) )}selected="selected"{/if}>{'10 items'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="3" {if eq( $search_page_limit, 3 )}selected="selected"{/if}>{'20 items'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="4" {if eq( $search_page_limit, 4 )}selected="selected"{/if}>{'30 items'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                <option value="5" {if eq( $search_page_limit, 5 )}selected="selected"{/if}>{'50 items'|i18n( 'design/ezwebin/content/advancedsearch' )}</option>
                                </select>
                            </div>
                            {/if}
                        </div>
                        {foreach $search_sub_tree as $sub_tree}
                        <input type="hidden" name="SubTreeArray[]" value="{$sub_tree}" />
                        {/foreach}
                        <div class="digg-advsearch-actions">
                            <input class="digg-search-submit" type="submit" name="SearchButton" value="{'Search'|i18n( 'design/ezwebin/content/advancedsearch' )}" />
                            <a class="digg-advsearch-simple" href={'/content/search'|ezurl}>{'Simple search'|i18n( 'design/digg/content/advancedsearch' )}</a>
                        </div>
                    </form>
                    {if $stop_word_array}
                    <p class="digg-widget-note">
                        {'The following words were excluded from the search:'|i18n( 'design/ezwebin/content/search' )}
                        {foreach $stop_word_array as $stop_word}{$stop_word.word|wash}{delimiter}, {/delimiter}{/foreach}
                    </p>
                    {/if}
                </div>
            </section>

{if and( $digg_search_done, $search_count|gt( 0 ) )}
            <section class="digg-widget digg-widget-results" aria-labelledby="digg-advsearch-results-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-advsearch-results-title">{'Search for "%1" returned %2 matches'|i18n( 'design/ezwebin/content/advancedsearch',,array( $search_text|wash, $search_count ) )}</h2>
                    {if $digg_search_first|le( $digg_search_last )}
                    <p class="digg-widget-meta">{'Showing %1 to %2 of %3'|i18n( 'design/digg/content/search',,array( $digg_search_first, $digg_search_last, $search_count ) )}</p>
                    {/if}
                </header>
                {* the results stay outside the search form: each carries its own digg vote form *}
                <div class="digg-widget-body digg-widget-items">
                {foreach $search_result as $element}
                    {node_view_gui view=line content_node=$element}
                {/foreach}
                </div>
                <div class="digg-widget-footer">
                {include name=navigator
                         uri='design:navigator/google.tpl'
                         page_uri='/content/advancedsearch'
                         page_uri_suffix=concat('?SearchText=',$search_text|urlencode,'&PhraseSearchText=',$phrase_search_text|urlencode,'&SearchContentClassID=',$search_contentclass_id,'&SearchContentClassAttributeID=',$search_contentclass_attribute_id,'&SearchSectionID=',$search_section_id,$search_timestamp|gt(0)|choose('',concat('&SearchTimestamp=',$search_timestamp)),$search_sub_tree|gt(0)|choose( '', concat( '&', 'SubTreeArray[]'|urlencode, '=', $search_sub_tree|implode( concat( '&', 'SubTreeArray[]'|urlencode, '=' ) ) ) ),'&SearchDate=',$search_date,'&SearchPageLimit=',$search_page_limit)
                         item_count=$search_count
                         view_parameters=$view_parameters
                         item_limit=$page_limit}
                </div>
            </section>
{elseif $digg_search_done}
            <section class="digg-widget digg-widget-noresults" aria-labelledby="digg-advsearch-noresults-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-advsearch-noresults-title">{'No results were found when searching for "%1"'|i18n( 'design/ezwebin/content/advancedsearch', , array( $search_text|wash ) )}</h2>
                </header>
                <div class="digg-widget-body">
                    <p class="digg-widget-subtitle">{'Search tips'|i18n( 'design/ezwebin/content/search' )}</p>
                    <ul class="digg-widget-tips">
                        <li>{'Check spelling of keywords.'|i18n( 'design/ezwebin/content/search' )}</li>
                        <li>{'Try changing some keywords (eg, "car" instead of "cars").'|i18n( 'design/ezwebin/content/search' )}</li>
                        <li>{'Try searching with less specific keywords.'|i18n( 'design/ezwebin/content/search' )}</li>
                        <li>{'Reduce number of keywords to get more results.'|i18n( 'design/ezwebin/content/search' )}</li>
                        <li>{'Widen the published time or clear the exact phrase.'|i18n( 'design/digg/content/advancedsearch' )}</li>
                    </ul>
                    <p class="digg-widget-subtitle">{'Or browse the stories:'|i18n( 'design/digg/content/search' )}</p>
                    {include uri='design:parts/digg_search_browse_links.tpl'}
                </div>
            </section>
{else}
            <section class="digg-widget digg-widget-empty" aria-labelledby="digg-advsearch-empty-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-advsearch-empty-title">{'What are you looking for?'|i18n( 'design/digg/content/search' )}</h2>
                </header>
                <div class="digg-widget-body">
                    <p>{'Fill in the words or the exact phrase above, choose a time, or start from one of these:'|i18n( 'design/digg/content/advancedsearch' )}</p>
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

{undef $search $digg_sidebar_node $digg_search_done $digg_search_first $digg_search_last}

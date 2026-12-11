{* Category - Full view. In the layout of /tools/top-stories as widgets (owner request 2026-12-09): the category
   header (name, feed, description) and the story list with its pager ((offset) view parameter), beside the
   categories sidebar (parts/digg_layout_open.tpl, parts/digg_layout_close.tpl; the pagelayout shows the What's Digg
   box on category pages). Fetches and sorting as before. The header shows the category's figures
   (parts/digg_category_stats.tpl; the cache-block is keyed on their version too) and the page has a dark mode
   (owner request 2026-12-09). *}

{set-block scope=root variable=cache_ttl}3600{/set-block}

{def $fetch_limit = 460
     $page_limit = 47
     $classes = array( 'category', 'folder', )
     $children = array()
     $childrenNodes = array()
     $children_count = ''
     $total_count=0
     $total_diggs=0}

{if gt( $node.depth, '3')}
  {set $classes=array( 'story', 'youtube_video', 'instagram_video' )}
{/if}

{if and( $node.class_identifier|eq( 'category' ) )}
  {set $classes=array( 'story', 'youtube_video', 'instagram_video' )}
{/if}

{def $parent_node_id=$node.node_id}
{if $node.node_id|eq( 687 )}
{set $parent_node_id=687}
{elseif $node.node_id|eq( 277 )}
{set $parent_node_id=687}
{elseif $node.node_id|eq( 709 )}
{set $parent_node_id=687}
{elseif $node.node_id|eq( 707 )}
{set $parent_node_id=687}
{/if}
{* $parent_node_id *}
{* $classes.0|attribute(show,1) *}
{* set $children=fetch( 'content', 'list', hash( 'parent_node_id', $node.node_id,
                                                 'offset', $view_parameters.offset,
                                                 'class_filter_type', 'exclude',
                                                 'class_filter_array', $classes,
						 'sort_by', array( array( 'priority', false() ),
						                   array( 'attribute', false(), 382 ) ),
                                                 'limit', $fetch_limit ) ) *}

{cache-block keys=array( $node.node_id, $view_parameters.offset|int, $view_parameters.dir, $page_limit, $classes|implode(','), fetch( 'user', 'current_user' ).contentobject_id, fetch( 'contextual', 'vote_version' ), fetch( 'diggstats', 'version' ) ) cache_ttl=3600}

{set $children=fetch( 'content', 'tree', hash( 'parent_node_id', $parent_node_id,
                                               'offset', $view_parameters.offset,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
                                               'sort_by', array( array( 'published', true() ) ),
                                               'limit', $page_limit ) )
     $children_count=fetch( content, 'tree_count', hash( 'parent_node_id', $parent_node_id,
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}
{* $children_count|attribute(show,1) *}

{foreach $children as $index => $child}
    {* <b>{$index}</b>
    {$child.data_map.diggs|attribute(show,1)}<Br> *}
     {set $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $child.data_map.diggs.id ) )
          $total_diggs=$total_count[0]}
     {set $total_diggs=$total_diggs|int}
     {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child.node_id, $child ) )}
     {* $total_diggs|attribute(show,1)}<hr> *}
     {if $index|eq($fetch_limit)}{break}{/if}
{/foreach}

{set $childrenNodes=$childrenNodes|arsort}
{set $childrenNodes=$childrenNodes|array_values}

{* $childrenNodes[0]|attribute(show,1) *}

{* include uri='design:parts/page_header_google_ads.tpl' *}
{include uri='design:parts/digg_layout_open.tpl' sidebar_node=$node whats=$node.class_identifier|ne( 'category' )}

<section class="digg-widget digg-widget-category" aria-labelledby="digg-category-title">
    <header class="digg-widget-header">
        <h1 class="digg-widget-title" id="digg-category-title">{$node.name|wash}</h1>
            {def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
                 $rssfeed = $rssfeedlist.0
                 $has_rssfeed = is_object( $rssfeed )}
    
            {if $has_rssfeed}
                 {def $rssfeed_uri = $rssfeed.access_url
                      $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
                 $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
                 <div id="rssBanner">
                     <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}"><img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" /></a>
                 </div>
            {/if}
    </header>
    <div class="digg-widget-body">
        {* the category's figures (owner request 2026-12-09), as its card on /c *}
        {if $node.class_identifier|eq( 'category' )}{include uri='design:parts/digg_category_stats.tpl' node_id=$node.node_id}{/if}
        {if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if $node.object.data_map.short_description.has_content}
            <div class="attribute-short">
              {attribute_view_gui attribute=$node.data_map.short_description}
            </div>
    	{else}
    	<div class="attribute-short">
              <p>Welcome to Digg [Sigma] social networking news website where the news is user submitted and moderated. Start voting for your favorite stories on <a href="/all" target="_self">/all</a>/<a href="/all/upcoming" target="_self">upcoming</a></p>
            </div>
            {/if}
         {/if}
    
         {if $node.object.data_map.description.has_content}
           <div class="attribute-long">
            {attribute_view_gui attribute=$node.data_map.description}
           </div>
         {/if}
    </div>
</section>

{if $node.object.data_map.show_children.data_int}
{* the list's own heading, for screen readers and the page outline (1.1.5): without it the OPML outline took the
   first story's title as the title of the whole list *}
<section class="digg-widget digg-widget-stories" aria-labelledby="digg-stories-title"{if gt( $node.depth, '3' )} data-digg-order="diggs" data-digg-order-region="list" data-digg-order-url={concat( 'layout/set/digg_order/', $node.url_alias, cond( $view_parameters.offset|int|gt( 0 ), concat( '/(offset)/', $view_parameters.offset|int ), '' ) )|ezurl}{/if}>
    <h2 class="digg-widget-sr" id="digg-stories-title" data-anchor="off">Stories</h2>
    <div class="digg-widget-footer">
    {include name=navigator
             uri='design:navigator/google.tpl'
             page_uri=$node.url_alias
             item_count=$children_count
             view_parameters=$view_parameters
             item_limit=$page_limit}
    </div>
    <div class="digg-widget-body digg-widget-items">
         {if gt( $node.depth, '3')}
         {if $children_count}
         {foreach $childrenNodes as $child}
           {cache-block keys=array( $child[2].node_id, fetch( 'user', 'current_user' ).contentobject_id, fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $child[2].data_map.diggs.id ) )[0]|int, dugg( $child[2].object.id, fetch( 'user', 'current_user' ).contentobject_id ) )}
           {node_view_gui view=line content_node=$child[2] current_node=$node}
           {delimiter}
               {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
           {/delimiter}
  	 {/cache-block}
         {/foreach}
         {else}
          No stories here yet, login and <a onclick="{if $node.depth|gt(2)}document.getElementById('btn-submit').click(); return false;{else}{/if}" href="{if $node.depth|gt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}">submit a story</a> to the "{$node.name|wash}" category of digg.
         {/if}
         {else}
           {if $children_count}
             {foreach $children as $child}
               {cache-block keys=array( $child.node_id, fetch( 'user', 'current_user' ).contentobject_id, fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $child.data_map.diggs.id ) )[0]|int, dugg( $child.object.id, fetch( 'user', 'current_user' ).contentobject_id ) )}
               {node_view_gui view=line content_node=$child current_node=$node}
  	     {/cache-block}
               {delimiter}
                 {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
               {/delimiter}
             {/foreach}
         {/if}
         {/if}
    </div>
    <div class="digg-widget-footer">
    {include name=navigator
             uri='design:navigator/google.tpl'
             page_uri=$node.url_alias
             item_count=$children_count
             view_parameters=$view_parameters
             item_limit=$page_limit}
    </div>
</section>
{/if}

{include uri='design:parts/digg_layout_close.tpl'}
{/cache-block}

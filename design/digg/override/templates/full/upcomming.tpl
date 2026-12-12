{* view cache per set of roles: the page holds no member's data (the pagelayout fills in the reader's header links and
   vote buttons after the cache), so signed-in readers share it like anonymous ones; a vote clears it (sevenx_digg).
   Anonymous readers' copy is kept 5 minutes, signed-in readers' an hour (set before the cache-block, so a cached list sets it too) *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}3600{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}
{cache-block keys=array( $node.node_id, $module_result.uri, $view_parameters.offset|int, $view_parameters.dir, concat( fetch( 'user', 'current_user' ).role_id_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).is_logged_in|choose( 'a', 'm' ) ), fetch( 'contextual', 'vote_version' ) ) cache_ttl=1800}
{* Category - Upcoming View Template - Full view *}


{def $childNodes = array()}
{def $fetch_limit = 460
     $page_limit = 800
     $page_limit_navigator = 6
     $classes = array( 'story', 'youtube_video', 'instagram_video' )
     $children = array()
     $childrenNodes = array()
     $children_count = ''
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.node_id

}
                 
{if gt( $node.depth, '3')}
   {set $classes=array( 'story', 'youtube_video' )}
{/if}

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
      						 'sort_by', array( 'attribute', false(), 382 ),
                                                 'limit', $fetch_limit ) )*}

{set $children_count=fetch( content, 'tree_count', hash( 'parent_node_id', $parent_node_id,
                                                           'class_filter_type', 'include',
                                                           'class_filter_array', $classes ) )}
{set $children=fetch( 'content', 'tree', hash( 'parent_node_id', $parent_node_id,
                                               'offset', 0,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
					       'sort_by', array( array( 'published', true() ) ),
                                               'limit', $children_count ) )}
{* $children_count|attribute(show,1) *}

{* every vote count of the list in one query (sevenx_diggclone) *}
{def $dc_counts=$children|diggclone_vote_counts}
{foreach $children as $index => $child}
    {* <b>{$index}</b> *}
     {set $total_diggs=first_set( $dc_counts[$child.contentobject_id], 0 )}
     {set $total_diggs=$total_diggs|int}
    {if $view_parameters.dir|eq(1)}
        {set $childrenNodes=$childrenNodes|append( array( $child.object.published, $child.node_id, $child ) )}
    {else}
        {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child.node_id, $child ) )}
    {/if}
{/foreach}

{set $childrenNodes=$childrenNodes|arsort}
{set $childrenNodes=$childrenNodes|array_values}
{set $children_count=$childrenNodes|count}
{* $children_count|attribute(show,1) *}

{* include uri='design:parts/page_header_google_ads.tpl' *}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-category">

{* <b> {if $node.depth|gt(2)}submit{else}nosubmit-{$node.depth}{/if} </b><hr /> *}
{* <div class="attribute-header">
            <h1>{attribute_view_gui attribute=$node.data_map.name}</h1>
        </div> *}

        {include uri='design:parts/page_nav_sidebar.tpl' current_node=$node}

        <div class="category-atom-feed">
        {* def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
             $rssfeed = $rssfeedlist.0
             $has_rssfeed = is_object( $rssfeed ) *}
        {* if $has_rssfeed}
             {def $rssfeed_uri = $rssfeed.access_url
                  $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
             $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
             <div id="rssBanner">
                 <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}"><img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" /></a>
             </div>
        {/if *}

        {def $rssfeed_uri = 'all'
             $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
             $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
             <div id="rssBanner">
               <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}"><img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" /></a>
             </div>

	{if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if $node.object.data_map.short_description.has_content}
                <div class="attribute-short">
                    {attribute_view_gui attribute=$node.data_map.short_description}
                </div>
            {/if}
        {/if}

        {if $node.object.data_map.description.has_content}
            <div class="attribute-long">
                {attribute_view_gui attribute=$node.data_map.description}
            </div>
        {/if}

        {if $node.object.data_map.show_children.data_int}
	{* a list ordered by diggs: javascript/digg_list_order.js puts it in the server's order after a vote *}
	<div class="content-view-children float-break"{if $view_parameters.dir|ne( 1 )} data-digg-order="diggs" data-digg-order-region="list" data-digg-order-url={concat( 'layout/set/digg_order/', $node.url_alias, cond( $view_parameters.offset|int|gt( 0 ), concat( '/(offset)/', $view_parameters.offset|int ), '' ) )|ezurl}{/if}>
    	  <div class="direction-control">Direction: {*<a href={concat($node.url_alias,'/(dir)/1')|ezurl}>down</a> and <a href={concat($node.url_alias,'/(dir)/0')|ezurl}>up</a>
          <a href={concat($node.url_alias,'/(dir)/1')|ezurl}>upcoming</a> *}
          <a href={concat('/all/upcoming')|ezurl}>upcoming</a> and <a href={concat($node.url_alias,'/(dir)/0')|ezurl}>top</a> or go back to read the <a href={"/"|ezurl()}>home page</a></div>

	  {include name=navigator
              uri='design:navigator/google.tpl'
              page_uri=$node.url_alias
              item_count=$children_count
              view_parameters=$view_parameters
              item_limit=$page_limit_navigator}

    {if gt( $node.depth, '1')}
    {if $children_count}
    {def $pagedChildren=$childrenNodes|extract($view_parameters.offset|int, $page_limit_navigator)}
    {foreach $pagedChildren as $child}
         {node_view_gui view=line content_node=$child[2] current_node=$node diggs=first_set( $dc_counts[$child[2].contentobject_id], 0 )}
         {delimiter}
             {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
         {/delimiter}
    {/foreach}
    {/if}
    {else}
      {if $children_count}
    {foreach $children as $child}
         {node_view_gui view=line content_node=$child current_node=$node diggs=first_set( $dc_counts[$child.contentobject_id], 0 )}
         {delimiter}
             {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
         {/delimiter}
    {/foreach}
       {/if}
    {/if}
    
    </div>
    
    <div class="notice-more">
     Looking for more? Try submitting a new story to digg's <a href="/c">categories</a> section which will apear in the <a href="/all/upcoming">upcoming</a> section for voting to begin!
    </div>

{*
  <div class="content-view-children gallery-items-main">
   {foreach $children as $child }
      {node_view_gui view='line' content_node=$child}
   {/foreach}
  </div>
*}
     <div class="digg-order-pager" data-digg-order-region="pager">
     {include name=navigator
              uri='design:navigator/google.tpl'
              page_uri=$node.url_alias
              item_count=$children_count
              view_parameters=$view_parameters
              item_limit=$page_limit_navigator}
     </div>

        {/if}
    </div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>

{/cache-block}

{* view cache per set of roles: the page holds no member's data (the pagelayout fills in the reader's header links and
   vote buttons after the cache), so signed-in readers share it like anonymous ones; a vote clears it (sevenx_digg).
   Anonymous readers' copy is kept 5 minutes, signed-in readers' an hour (set before the cache-block, so a cached list sets it too) *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}3600{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}
{cache-block keys=array( $node.node_id, $module_result.uri, $view_parameters.offset|int, $view_parameters.dir, concat( fetch( 'user', 'current_user' ).role_id_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).is_logged_in|choose( 'a', 'm' ) ), fetch( 'contextual', 'vote_version' ), fetch( 'diggstats', 'version' ) ) cache_ttl=1800}
{* Category - Upcoming View Template - Full view *}


{def $fetch_limit = 160
     $page_limit = 6
     $page_limit_navigator = 6
     $classes = array( 'story', 'youtube_video', 'instagram_video' )
     $children = array()
     $childrenNodes = array()
     $childNodes = array()
     $children_count = ''
     $childrenNodesFinal = array()
     $child=false()
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.node_id
     $start=0
     $startOffset=0
     $counterFinal=0
     $sixMonthsAgo = currentdate()|datetime( 'custom', '%U' )|sub(15552000)
}

{if $view_parameters.offset}
  {if $view_parameters.offset|eq( 6 )}
    {* winner! your offset by 0 *}
    {set $start=0}
    {set $startOffset=12}
  {else}
    {* winner! your offset by {$view_parameters.offset} *}
    {set $start=$view_parameters.offset}
    {set $startOffset=$view_parameters.offset|sum( 6 )}
  {/if}
{/if}

{* $view_parameters|attribute(show,1) *}

{if gt( $node.depth, '3')}
   {set $classes=array( 'story', 'youtube_video', 'instagram_video' )}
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


{def $startDateTimestamp=currentdate()|sub(604800)|sub(604800)|sub(604800)|sub(604800)
     $endDateTimestamp=currentdate()}

{*
    $parent_node_id
    $classes.0|attribute(show,1)
					    array( 'attribute' false(), 382 ),
                                                          array( 'priority', false() ),
                                                 'offset', $view_parameters.offset,
*}
{* set $children=fetch( 'content', 'list', hash( 'parent_node_id', $node.node_id,
                                                 'class_filter_type', 'exclude',
                                                 'class_filter_array', $classes,
      						 'sort_by', array( 'attribute', false(), 382 ),
                                                 'limit', $fetch_limit ) ) *}

{* $start - *}
{* $startOffset *}
{set $children_count=fetch( content, 'tree_count', hash( 'parent_node_id', $parent_node_id,
                                                           'class_filter_type', 'include',
                                                           'class_filter_array', $classes ) )}
{set $children=fetch( 'content', 'tree', hash( 'parent_node_id', $parent_node_id,
                                               'offset', $startOffset,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
					       'sort_by', array( 
                                                          array( 'published', false() ) ),
                                               'limit', $children_count ) )
}{*

     $children_count=fetch( content, 'tree_count', hash( 'parent_node_id', $parent_node_id,
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}



$children_count|attribute(show,1) *}

<div hidden>debug-sixMonthsAgo: {$sixMonthsAgo}</div>
{* every vote count of the list in one query (sevenx_diggclone) *}
{def $dc_counts=$children|diggclone_vote_counts}
{foreach $children as $index => $child}
    {* <b>{$index}</b> *}
    {set $total_diggs=first_set( $dc_counts[$child.contentobject_id], 0 )}
    {if $total_diggs|ge(3)}
        {if $child.object.published|ge($sixMonthsAgo)}
            {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child ) )}
        {/if}
    {/if}

    {*if $index|eq($fetch_limit)}{break}{/if *}
{/foreach}

{if $view_parameters.dir|eq(1)}
    {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)|reverse}
{else}
    {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)}
{/if}

{set $children_count=$childrenNodes|count}

{*$childrenNodes|attribute(show,1) *}

{for $start to $childrenNodes|count as $index}
        {if $view_parameters.offset}
          {if $view_parameters.offset|is_integer|not}
	    {* $counterFinal *}
            {set $child=$childrenNodes[$counterFinal]
	         $childrenNodesFinal=$childrenNodesFinal|append( array( $child[$counterFinal].0, $child ) )}
		 {* $child|attribute(show,1) *}
	  {/if}
	{else}
	    {if $index|le($page_limit_navigator)}
	        {* $counterFinal *}
                {set $child=$childrenNodes[$counterFinal]
	             $childrenNodesFinal=$childrenNodesFinal|append( array( $child[$counterFinal].0, $child ) )}
            {/if}
 	{/if}
        {set $counterFinal=$counterFinal|sum(1)}
{/for}

{if $view_parameters.dir|eq(1)}
    {set $childrenNodesFinal=$childrenNodesFinal|arsort(SORT_NUMERIC)|reverse|array_values}
{else}
    {set $childrenNodesFinal=$childrenNodesFinal|arsort(SORT_NUMERIC)|array_values}
{/if}

{* $childrenNodesFinal|attribute(show,2) *}

{* $childrenNodesFinal[0]|attribute(show,1})
{$childrenNodesFinal[0][1]|attribute(show,1) *}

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

        {include uri='design:parts/page_nav_sidebar.tpl' current_node=$node site_stats=true()}

	{if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if $node.object.data_map.short_description.has_content}
                {include uri='design:parts/digg_intro.tpl' attribute=$node.data_map.short_description id=$node.node_id}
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
    	  {* <div class="direction-control">Direction: *}
	  {*
	     <a href={concat($node.url_alias,'/(dir)/1')|ezurl}>down</a> and <a href={concat($node.url_alias,'/(dir)/0')|ezurl}>up</a>
	  *}
	  {*
	          <a href={concat($node.url_alias,'/(dir)/1')|ezurl}>upcoming</a> and <a href={concat($node.url_alias,'/(dir)/0')|ezurl}>top</a></div> *}

	  {include name=navigator
              uri='design:navigator/google.tpl'
              page_uri=""
              item_count=$children_count|sum(-3)
              view_parameters=$view_parameters
              item_limit=$page_limit_navigator}


           {if gt( $node.depth, '1')}
                {if $children_count}
	           {* $childrenNodesFinal[0]|attribute(show,2) *}
                   {if $childrenNodesFinal|count}{for 0 to $childrenNodesFinal|count|dec as $index}
		        {* foreach $childrenNodesFinal as $index => $child *}
                          {set $child=$childrenNodesFinal[$index]}
                          {* $childrenNodesFinal[$index][1][1]|attribute(show,1) *}

			  {if $index|le($page_limit_navigator)}
			    {if and( $view_parameters.offset|ge( 12 ), $childrenNodesFinal[$index][1][0]|ge(3) )}
			      {if is_object( $childrenNodesFinal[$index][1][1] )}{node_view_gui view=line content_node=$childrenNodesFinal[$index][1][1] current_node=$node diggs=first_set( $dc_counts[$childrenNodesFinal[$index][1][1].contentobject_id], 0 )}{/if}
			    {else}
			      {if is_object( $childrenNodesFinal[$index][1][1] )}{node_view_gui view=line content_node=$childrenNodesFinal[$index][1][1] current_node=$node diggs=first_set( $dc_counts[$childrenNodesFinal[$index][1][1].contentobject_id], 0 )}{/if}
			    {/if}
			  {/if}

		      {* if and( $index|lt( $page_limit_navigator ), $childrenNodesFinal[$index][1][0]|gt(3)) *}
                          {* $index|attribute(show,1) *}
                        {* cache-block keys=$child.node_idrenNodesFinal[$index][1][0] *}
                          {* node_view_gui view=line content_node=$childrenNodesFinal[$index][1][1] current_node=$node *}
                        {* /cache-block *}
			{undef $child}
                      {* /if *}
                      {delimiter}
                        {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
                      {/delimiter}
                    {/for}{/if}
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


    {* if gt( $node.depth, '1')}
    {if $children_count}
    {foreach $childrenNodes as $index => $child}
         {if $index|le($page_limit_navigator)}
	   {if and( $view_parameters.offset|ge( 12 ), $child[0]|ge(3) )}
	      {node_view_gui view=line content_node=$child[1] current_node=$node diggs=first_set( $dc_counts[$child[1].contentobject_id], 0 )}
	   {else}
	      {node_view_gui view=line content_node=$child[1] current_node=$node diggs=first_set( $dc_counts[$child[1].contentobject_id], 0 )}
	   {/if}
	 {/if}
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
    {/if *}
    
    </div>
    
    <div class="notice-more">
     Looking for more? Try submitting a new story to digg's <a href="{if $node.depth|lt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}">categories</a> section which will apear in the <a href="/all/upcoming">upcoming</a> section for voting to begin!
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
              page_uri=""
              item_count=$children_count|sum(-3)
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

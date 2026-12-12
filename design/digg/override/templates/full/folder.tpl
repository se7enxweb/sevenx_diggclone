{* Folder - Full view *}

{* view cache per set of roles: the page holds no member's data (the pagelayout fills in the reader's header links and
   vote buttons after the cache), so signed-in readers share it like anonymous ones; a vote clears it (sevenx_digg).
   Anonymous readers' copy is kept 5 minutes, signed-in readers' an hour *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}3600{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}

{def $fetch_limit = 260
     $page_limit = 10
     $classes = array( 'link','category','article', 'image', 'user' )
     $children = array()
     $children_count = ''
     $childNodes = array()
}

{if le( $node.depth, '3')}
  {set $classes=array( 'link','category','article','image', 'user' )}
{/if}
{if and( $node.node_id|eq( 12 ), le( $node.depth, '3') )}
  {set $classes=array( 'link', 'article', 'image', 'user' )}
{/if}

{def $parent_node_id=$node.node_id}

{if $node.node_id|eq('687')}
  {set $parent_node_id=687}
{elseif $node.node_id|eq('277')}
  {set $parent_node_id=687}
{/if}

{cache-block keys=array( $node.node_id, $module_result.uri, $view_parameters.offset|int, $view_parameters.dir, $page_limit, $classes|implode(','), concat( fetch( 'user', 'current_user' ).role_id_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).is_logged_in|choose( 'a', 'm' ) ), fetch( 'contextual', 'vote_version' ) ) cache_ttl=3600}

{set $children=fetch( 'content', 'tree', hash( 'parent_node_id', $parent_node_id,
                                               'offset', $view_parameters.offset,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
                                               'sort_by', array( 'published', false() ),
                                               'limit', $page_limit ) )
     $children_count=fetch( content, 'tree_count', hash( 'parent_node_id', $parent_node_id,
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}
{* every vote count of the list in one query (sevenx_diggclone) *}
{def $dc_counts=$children|diggclone_vote_counts}

{*
{def $total_count=0
     $total_diggs=0}

    {foreach $children as $index => $child}
<b>{$index}</b>
     {set $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $child.data_map.diggs.attribute_original_id ) )
          $total_diggs=$total_count[0]}
     {set $childNodes=$childNodes|append( array( $total_diggs, $child ) )}
     {if $index|eq($fetch_limit)}{break}{/if}
    {/foreach}
*}
    {* set $childNodes=$childNodes|arsort(SORT_NUMERIC) *}

{* include uri='design:parts/page_header_google_ads.tpl' *}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-folder">

        <div class="attribute-header">
            <h1>{attribute_view_gui attribute=$node.data_map.name}</h1>
        </div>

	{include uri='design:parts/page_nav_sidebar.tpl'}

	{if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if and( is_set( $node.object.data_map.short_description ), $node.object.data_map.short_description.has_content)}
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

        {*if $node.object.data_map.show_children.data_int *}

    	<div class="content-view-children float-break">

    	    {foreach $children as $index => $child}
                {if and($node.node_id|eq( 828 ), $index|eq( 0 ) )}
	 	    <form name="children" method="post" action={'content/action'|ezurl}>
		    	 <input type="hidden" name="ContentNodeID" value="{$node.node_id}" />
			 <input type="hidden" name="ContentObjectID" value="{$node.contentobject_id}" />
	 		 <input type="hidden" name="NodeID" value="{$node.node_id}" />
	 		 <input type="hidden" name="ClassID" value="31" />
	 		 <input type="submit" name="NewButton" value="Upload New Story Image" id="btn-submit" style="width:70%"/>
         	    </form>
		{/if}
                {node_view_gui view=line content_node=$child current_node=$node diggs=first_set( $dc_counts[$child.contentobject_id], 0 )}
 		{delimiter}
             	  {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
         	{/delimiter}
             {/foreach}
	  </div>    


    	    {*
            <div class="content-view-children gallery-items-main">
                {foreach $children as $child }
                    {node_view_gui view='line' content_node=$child}
                {/foreach}
            </div>
	    *}

            {include name=navigator
                     uri='design:navigator/google.tpl'
                     page_uri=$node.url_alias
                     item_count=$children_count
                     view_parameters=$view_parameters
                     item_limit=$page_limit}
    </div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>
{/cache-block}

{* One member's stories: the ones the member dugg (mode 'dugg') or submitted (mode 'submitted').
   Parameters: member_id (user content object id), mode, limit, offset, page_uri (paging, false() for none),
   more_uri (a link to the full list when the list is cut, false() for none), current_node.
   Dugg = a sevenx_digg vote by the member with option 0 (extended filter DiggCloneDuggByMember).
   Submitted = stories the member owns, wherever they are located; main nodes only, so a story with
   a second location in the member's own category is listed once. *}
{default mode='dugg' limit=10 offset=0 page_uri=false() more_uri=false() current_node=false()}
{def $ms_params = hash( 'parent_node_id', 1,
                        'class_filter_type', 'include',
                        'class_filter_array', array( 'story', 'youtube_video', 'instagram_video' ),
                        'main_node_only', true() )
     $ms_count = 0
     $ms_list = array()
     $ms_offset = first_set( $offset, 0 )|int}
{if eq( $mode, 'dugg' )}
    {set $ms_params = $ms_params|merge( hash( 'extended_attribute_filter', hash( 'id', 'DiggCloneDuggByMember',
                                                                                 'params', hash( 'member_id', $member_id ) ) ) )}
{else}
    {set $ms_params = $ms_params|merge( hash( 'attribute_filter', array( array( 'owner', '=', $member_id ) ) ) )}
{/if}
{set $ms_count = fetch( 'content', 'tree_count', $ms_params )}
{if $ms_count|gt( 0 )}
    {set $ms_list = fetch( 'content', 'tree', $ms_params|merge( hash( 'sort_by', array( 'published', false() ),
                                                                       'offset', $ms_offset,
                                                                       'limit', $limit ) ) )}
{/if}
<p class="member-stories-count">{$ms_count} {if eq( $mode, 'dugg' )}dugg{else}submitted{/if} {if eq( $ms_count, 1 )}story{else}stories{/if}</p>
{if $ms_list|count}
<div class="content-view-children float-break member-stories member-stories-{$mode|wash}">
    {foreach $ms_list as $ms_child}
        {node_view_gui view=line content_node=$ms_child current_node=$current_node}
        {delimiter}
            {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
        {/delimiter}
    {/foreach}
</div>
{if $page_uri}
    {include name=navigator
             uri='design:navigator/google.tpl'
             page_uri=$page_uri
             item_count=$ms_count
             view_parameters=hash( 'offset', $ms_offset )
             item_limit=$limit}
{elseif and( $more_uri, $ms_count|gt( $limit ) )}
    <p class="member-stories-more"><a href={$more_uri|ezurl()}>all {$ms_count} {if eq( $mode, 'dugg' )}dugg{else}submitted{/if} stories</a></p>
{/if}
{else}
<p class="member-stories-empty">{if eq( $mode, 'dugg' )}No dugg stories yet.{else}No submitted stories yet.{/if}</p>
{/if}
{undef $ms_params $ms_count $ms_list $ms_offset}

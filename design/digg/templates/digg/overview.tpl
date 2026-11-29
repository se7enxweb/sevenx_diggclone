
{let number_of_items=min( ezpreference( 'admin_infocollector_list_limit' ), 3)|choose( 10, 10, 25, 50 )}

<div class="context-block">

{* DESIGN: Header START *}<div class="box-header"><div class="box-ml">
{* 'Digg spy (%object_count)'|i18n *}
<h1 class="context-title">{'Digg spy'|i18n( 'design/admin/infocollector/overview',, hash( '%object_count', $object_count ) )}</h1>

{* DESIGN: Mainline *}<div class="header-mainline"></div>

{* DESIGN: Header END *}</div></div>

{* DESIGN: Content START *}<div class="box-ml"><div class="box-mr"><div class="box-content">

{section show=$object_array}
{* Items per page selector. *}
<div class="context-toolbar">
<div class="button-left">
<p class="table-preferences">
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
<div class="float-break"></div>
</div>

{* Object table. *}
{* The story list is cached per reader and per vote state: vote_version changes with every vote added or removed. *}
{def $spy_reader_id=fetch( 'user', 'current_user' ).contentobject_id
     $story_node=false()
     $story_diggs=0
     $story_spy_link=''}
{cache-block keys=array( 'spy-overview', $vote_version, $view_parameters.offset|int, $limit, $spy_reader_id ) expiry=7200}
<table class="list" cellspacing="0">
{*
<tr>
    <th class="tight"><img src={'toggle-button-16x16.gif'|ezimage} width="16" height="16" alt="{'Invert selection.'|i18n( 'design/admin/infocollector/overview' )}" title="{'Invert selection.'|i18n( 'design/admin/infocollector/overview' )}" onclick="ezjs_toggleCheckboxes( document.objects, 'ObjectIDArray[]' ); return false;" /></th>
    <th>{'Name'|i18n( 'design/admin/infocollector/overview' )}</th>
    <th>{'Type'|i18n( 'design/admin/infocollector/overview' )}</th>
    <th>{'First collection'|i18n( 'design/admin/infocollector/overview' )}</th>
    <th>{'Last collection'|i18n( 'design/admin/infocollector/overview' )}</th>
    <th class="tight">{'Collections'|i18n( 'design/admin/infocollector/overview' )}</th>
</tr>
*}


{section var=Objects loop=$object_array sequence=array( bglight, bgdark )}

{if $Objects.item.class_name|eq( 'Story' )}
<tr class="{$Objects.sequence}">
<td colspan=4>
{*    <td><input type="checkbox" name="ObjectIDArray[]" value="{$Objects.item.contentobject_id}" title="{'Select collections for removal.'|i18n( 'design/admin/infocollector/overview' )}" /></td>
    <td>{$Objects.item.class_identifier|icon( 'small', 'section'|i18n( 'design/admin/infocollector/overview' ) )}&nbsp;<a href={concat( '/content/view/full/', $Objects.item.main_node_id )|ezurl}>{$Objects.item.name|wash}</a></td>
    <td>{$Objects.item.class_name|wash}</td>
    <td>{$Objects.item.first_collection|l10n( shortdatetime )}</td>
    <td>{$Objects.item.last_collection|l10n( shortdatetime )}</td>
    <td class="number" align="right"><a href={concat( '/infocollector/collectionlist/', $Objects.item.contentobject_id )|ezurl}>{$Objects.item.collections}</a></td>
*}
{set $story_node=fetch(content, node, hash(node_id, $Objects.item.main_node_id))
     $story_diggs=0
     $story_spy_link=concat( '/spy/collectionlist/', $Objects.item.contentobject_id)}
{node_view_gui view=line content_node=$story_node spy_link=$story_spy_link}
</td>
{/if}
</tr>
{/section}
</table>
{/cache-block}
{section-else}
<div class="block">
<p>{'There are no objects that have collected any information.'|i18n( 'design/admin/infocollector/overview' )}</p>
</div>

{/section}

{* Navigator. 
<div class="context-toolbar">
{include name=navigator
         uri='design:navigator/google.tpl'
         page_uri='/spy/overview'
         item_count=$object_count
         view_parameters=$view_parameters
         item_limit=$limit}
</div>
*}

{* DESIGN: Content END *}</div></div></div>

{* Buttons. *}
{/let}

{* The vote widget of a story (the digg design's copy of sevenx_digg's design/standard template).
   It is the same for every reader, so the lists and story pages around it can be kept in cache-blocks shared by
   every member with the same roles: both forms of the vote control are written, the digg-it form between
   <!--dcv:<object id>:up--> and <!--/dcv-->, the undigg form between <!--dcv:<object id>:dn--> and <!--/dcv-->. The
   pagelayout keeps the one that fits the reader ({$module_result.content|diggclone_page_state}, one query for the
   whole page, never cached per member). Every anonymous visitor shares the anonymous user, whose votes the vote
   module tells apart by session: anonymous readers always get the digg-it form.
   The vote count is the caller's $total_diggs (lists count every story with one query, diggclone_vote_counts). *}
{def $digg_front_node=ezini( 'VoteSettings', 'FrontPageNodeID', 'sevenx_digg.ini' )
     $digg_categories_node=ezini( 'VoteSettings', 'CategoriesNodeID', 'sevenx_digg.ini' )
     $digg_notice_url=ezini( 'VoteSettings', 'NoticeURL', 'sevenx_digg.ini' )
     $digg_ajax=ezini( 'VoteSettings', 'AjaxVote', 'sevenx_digg.ini' )|eq( 'enabled' )
     $vote_oid=$node.contentobject_id
     $redirect_up='/'
     $redirect_dn='/'
     $vote_current_parent=cond( is_set( $current_node.parent_node_id ), $current_node.parent_node_id, 0 )}
{if $digg_notice_url|eq( '' )}{set $digg_notice_url='#'}{/if}
{if or( $digg_front_node|eq( '' ), $current_node.node_id|ne( $digg_front_node ) )}
  {* the story's category, fetched once (each .parent asks the database again) *}
  {def $vote_parent=$node.parent}
  {if and( $digg_categories_node|ne( '' ), $vote_parent.parent_node_id|eq( $digg_categories_node ) )}
    {set $redirect_up=$node.url_alias|ezurl('no')
         $redirect_dn=$vote_parent.url_alias|ezurl('no')}
  {/if}
  {undef $vote_parent}
{/if}
<form method="post" action={"contextual/action"|ezurl} name="digg{$node.node_id}" id="digg{$node.node_id}"{if $digg_ajax} data-digg-ajax="1"{/if}>
        <input type="hidden" name="ContentNodeID" value="{$node.node_id}" />
        <input type="hidden" name="ContentObjectID" value="{$vote_oid}" />
        <input type="hidden" name="ViewMode" value="full" />
        <!--dcv:{$vote_oid}:up--><input type="hidden" name="collection_redirect" value="{$redirect_up}" /><!--/dcv-->
        <!--dcv:{$vote_oid}:dn--><input type="hidden" name="collection_redirect" value="{$redirect_dn}" /><!--/dcv-->

    <div class="content-diggs" hidden>

{let option_id=cond( is_set( $#collection_attributes[$attribute.id]), $#collection_attributes[$attribute.id].data_int, false() )}
<div class="block">
<label>{$attribute.content.name}:</label>
{section show=$attribute.content.option_list}

{section show=$attribute.content.option_list|count|lt( 6 )}

{section var=Options loop=$attribute.content.option_list}
<label>
<input type="radio" name="ContentObjectAttribute_data_option_value_{$attribute.id}" value="{$Options.item.id}" {if $Options.item.id|eq( $option_id )}checked="checked"{/if} />
{$Options.item.value|wash()}
</label>
{/section}

{section-else}
<select name="ContentObjectAttribute_data_option_value_{$attribute.id}">
{section var=Options loop=$attribute.content.option_list}
<option value="{$Options.item.id}" {if $Options.item.id|eq( $option_id )}selected="selected"{/if}>{$Options.item.value|wash()}</option>
{/section}
</select>
{/section}

{section-else}
{'There are no options.'|i18n( 'design/standard/content/datatype' )}
{/section}
{/let}
</div>

        {if is_unset( $versionview_mode )}
        <input class="button" type="submit" id="ActionCollectDiggInformation{$node.node_id}" name="ActionCollectDiggInformation" value="{"Digg it"|i18n("design/ezwebin/full/poll")}" />
        <input class="button" type="submit" name="ActionCollectDiggInformation" value="{"UnDigg it"|i18n("design/ezwebin/full/poll")}" />
        {/if}

           </div>
{* The vote control comes after the option fields: without JavaScript the "undigg" button's option (1) is posted
   after the radios and so is the one the server reads. The links are for JavaScript (digg_vote.js and their
   onclick), the <noscript> buttons post the form without it. *}
    <ul class="news-digg">
      <li class="digg-count shade-5" id="main0"><a href=
      {if or( $digg_categories_node|eq( '' ), $vote_current_parent|ne( $digg_categories_node ) )}
      {concat("/contextual/diggcollectedinfo/", $node.node_id, "/")|ezurl()}
      {else}
      {concat($node.url_alias, "/")|ezurl()}
      {/if} id="diggs0">{if $total_diggs|ne('')}{$total_diggs}{else}0{/if} diggs</a></li>
      <!--dcv:{$vote_oid}:up--><li class="digg-it" id="diglink0"><a class="digg-vote-js-only" onClick="document.getElementById('ActionCollectDiggInformation{$node.node_id}').click(); return false;" href="#">digg it</a><noscript><button type="submit" class="digg-vote-button" name="ActionCollectDiggInformation" value="Digg it">digg it</button></noscript></li><!--/dcv-->
      <!--dcv:{$vote_oid}:dn--><li class="undigg-it" id="undiglink0"><a onClick="document.getElementsByName('ContentObjectAttribute_data_option_value_{$attribute.id}')[1].checked = true;document.getElementById('ActionCollectDiggInformation{$node.node_id}').click(); return false;" href="{$digg_notice_url|wash}" class="digg-vote-js-only">undigg</a><noscript><input type="hidden" name="ActionCollectDiggInformation" value="UnDigg it" /><button type="submit" class="digg-vote-button" name="ContentObjectAttribute_data_option_value_{$attribute.id}" value="1">undigg</button></noscript></li><!--/dcv-->
    </ul>
        </form>
{undef $digg_front_node $digg_categories_node $digg_notice_url $digg_ajax $vote_oid $redirect_up $redirect_dn $vote_current_parent}

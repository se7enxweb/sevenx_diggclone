{* Instagram video - Line view
   The line is kept in two cache-blocks per item and list page (everything but the "ago"), keyed on what changes it:
   the item (object modified), what is published below it (modified_subnode), its vote count and its comment count
   and submitter rank (diggstats). ignore_content_expiry: publishing elsewhere does not throw them away; a rename of
   the category or the member shows after at most an hour. Lists pass the vote count in as diggs= (one query for the
   whole list, diggclone_vote_counts); else it is fetched here. The vote widget is the same for every reader
   (content/datatype/collect/ezdiggboxoption.tpl: the pagelayout fits it to the reader). *}
{if is_set( $diggs )}
  {def $total_diggs=$diggs|int}
{else}
  {def $total_diggs=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )[0]|int}
{/if}
{* comments, submitter rank (owner request 2026-12-09): the shared figures, no query per story (diggstats) *}
{def $story_meta=fetch( 'diggstats', 'story', hash( 'object_id', $node.contentobject_id, 'owner_id', $node.object.owner_id ) )
     $line_key=array( 'dc-line-instagram-video', $node.node_id, $node.object.modified, $node.modified_subnode, $total_diggs,
                      $story_meta.comments|int, $story_meta.owner_rank|int, cond( is_set( $current_node.node_id ), $current_node.node_id, 0 ) )}
{cache-block keys=$line_key|append( 'a' ) ignore_content_expiry cache_ttl=3600}
<div class="content-view-line">
    <div class="class-story float-break">

    {attribute_view_gui attribute=$node.data_map.diggs node=$node total_diggs=$total_diggs current_node=first_set( $current_node, false() )}
	
    <div class="news-summary" id="enclosure2">
    <div class="news-body">
     <h3 id="title2"><a href={$node.url_alias|ezurl}>{$node.data_map.title.content|wash}</a></h3>
     <p class="news-submitted">{def $user_submited=$node.object.author_array.0 $user_submited_username=$user_submited.login $user_submited_node=$user_submited.contentobject.main_node.url_alias}<a href={$user_submited_node|ezurl()}><img src={"favicon/favicon.png"|ezimage()} alt="{$user_submited_username}" width="16" height="16" loading="lazy" decoding="async"/></a> submitted by <a href={$user_submited_node|ezurl}>{$user_submited_username}</a>{if $story_meta.owner_rank|gt( 0 )} <a class="dc-rank" href={'tools/top-users'|ezurl} title="Rank among submitters by stories (top users)">#{$story_meta.owner_rank}</a>{/if} {$node.object.published|datetime( 'custom', '%Y/%m/%d %h:%i %a' )} <span class="dc-story-ago">({undef $user_submited $user_submited_username $user_submited_node}{/cache-block}{include uri='design:parts/digg_ago.tpl' time=$node.object.published}{cache-block keys=$line_key|append( 'b' ) ignore_content_expiry cache_ttl=3600})</span> {*5 hours 33 minutes ago*} {if $node.data_map.link.has_content}{def $sx_via = $node.data_map.link.content|explode( '/' )}{set $sx_via = cond( gt( $sx_via|count, 2 ), $sx_via.2, $node.data_map.link.content )|explode( ':' ).0|downcase}{if $sx_via|begins_with( 'www.' )}{set $sx_via = $sx_via|extract( 4 )}{/if}(via <a href="{$node.data_map.link.content|wash}" class="simple tight" title="{$node.data_map.title.content|wash}" rel="nofollow noopener">{$sx_via|wash}</a>){undef $sx_via}{/if} {if true()|eq( false() )}(<a href={$spy_link|ezurl}>spy</a>)</p>{/if}
     {* the summary and its player are left out of the OPML outline and the outline browser (exp-no-outline): a story is one item there, its title with the submitter, date and category as its note (1.1.5) *}
     {section show=$node.data_map.intro.content.is_empty|not}<div class="exp-no-outline"><p>{attribute_view_gui attribute=$node.data_map.intro}</p></div>{/section}
     {section show=$node.data_map.image.has_content}
        <div class="attribute-image">
            {attribute_view_gui image_class=articlethumbnail href0=$node.url_alias|ezurl attribute=$node.data_map.image}
        </div>
    {/section}
    {section show=$node.data_map.link.content.is_empty|not}<div class="exp-no-outline"><p>{attribute_view_gui attribute=$node.data_map.link}</p></div>{/section}
     <div class="news-details">
       {*<a href="/web/20051201015817/http://digg.com/bnotice" class="tool">blog this</a>*}{* <span class="tool">category: <a href="/web/20051201015817/http://digg.com/science">science</a></span> *}
       {def $story_parent=$node.parent}<span class="tool">category: <a href={$story_parent.url_alias|ezurl}>{$story_parent.name|wash}</a></span>{undef $story_parent}
       <p><a href={$node.url_alias|ezurl} class="tool comments">{$story_meta.comments} comment{if $story_meta.comments|ne( 1 )}s{/if}</a></p>
     </div>
    </div>

{*
	<hr><hr>

<div class="content-story">
    <h2><a href={$node.url_alias|ezurl}>{$node.data_map.title.content|wash}</a></h2>

    {section show=$node.data_map.image.has_content}
        <div class="attribute-image">
            {attribute_view_gui image_class=articlethumbnail href0=$node.url_alias|ezurl attribute=$node.data_map.image}
        </div>
    {/section}

    {section show=$node.data_map.intro.content.is_empty|not}
    <div class="attribute-short">
        {attribute_view_gui attribute=$node.data_map.intro}
    </div>
    {/section}

</div>

*}

{*<script>
        {literal}
                document.addEventListener("DOMContentLoaded", (event) => {
                        const submitButtons = Array.from(document.querySelectorAll('[id="diglink0"]'));

                        submitButtons.forEach((btn) => {
                                btn.addEventListener('click', () => {
                                        const form = btn.closest('form');

                                        form.submit();
                                });
                        });
                });
        {/literal}        
</script>

        <div class="content-results">
            <div class="attribute-link">
                <p><a href={concat( "/contextual/diggcollectedinfo/", $node.node_id, "/" )|ezurl}>{"Result"|i18n("design/ezwebin/full/poll")}</a></p>
            </div>
        </div>
*}
    </div>{* .news-summary *}
    </div>{* .class-story *}
</div>{* .content-view-line: closed since 1.1.5, each story was nested inside the one before it *}
{/cache-block}
{undef $story_meta $total_diggs $line_key}

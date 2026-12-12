{* Image - Line view
   One cache-block per image, keyed on what changes it: the image (object modified), its comments (modified_subnode)
   and its vote count. Lists pass the vote count in as diggs= (diggclone_vote_counts); else it is fetched here. The
   vote widget is the same for every reader (the pagelayout fits it to the reader). *}
{if is_set( $diggs )}
  {def $total_diggs=$diggs|int}
{else}
  {def $total_diggs=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )[0]|int}
{/if}
{cache-block keys=array( 'dc-line-image', $node.node_id, $node.object.modified, $node.modified_subnode, $total_diggs ) ignore_content_expiry cache_ttl=3600}
<div class="content-view-line">
    <div class="class-story float-break">

    {attribute_view_gui attribute=$node.data_map.diggs node=$node total_diggs=$total_diggs current_node=$node}

    <div class="news-summary" id="enclosure2" style="z-index:0">
        <div class="news-body">
     	     <h3 id="title2"><a href={$node.url_alias|ezurl}>{$node.name|wash}</a></h3>
	     <p class="news-submitted">{def $user_submited=$node.object.author_array.0 $user_submited_username=$user_submited.login $user_submited_node=$user_submited.contentobject.main_node.url_alias}<a href={$user_submited_node|ezurl()}><img src={"favicon/favicon.png"|ezimage()} alt="{$user_submited_username}" width="16" height="16" loading="lazy" decoding="async"/></a> submitted by <a href={$user_submited_node|ezurl}>{$user_submited_username}</a> {$node.object.published|datetime( 'custom', '%Y/%m/%d %h:%i %a' )} {*5 hours 33 minutes ago*}
     	     {section show=$node.data_map.caption.content.is_empty|not}<p>{attribute_view_gui attribute=$node.data_map.caption}</p>{/section}
     	     {section show=$node.data_map.image.has_content}
             <div class="attribute-image">
             	  {attribute_view_gui image_class=large href0=$node.url_alias|ezurl attribute=$node.data_map.image}
       	     </div>
    	     {/section}
	     <div class="news-details">
	            {*<a href="/web/20051201015817/http://digg.com/bnotice" class="tool">blog this</a>*}{* <span class="tool">category: <a href="/web/20051201015817/http://digg.com/science">science</a></span> *}
		    {def $image_parent=$node.parent}<span class="tool">category: <a href={$image_parent.url_alias|ezurl}>{$image_parent.name|wash}</a></span>{undef $image_parent}
		    <p><a href={$node.url_alias|ezurl} class="tool comments">{$node.children_count} comments</a></p>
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
                <p><a href={concat( "/content/collectedinfo/", $node.node_id, "/" )|ezurl}>{"Result"|i18n("design/ezwebin/full/poll")}</a></p>
            </div>
        </div>
*}
    </div>{* .news-summary *}
    </div>{* .class-story *}
</div>{* .content-view-line: closed since 1.1.5, each story was nested inside the one before it *}
{undef $user_submited $user_submited_username $user_submited_node}
{/cache-block}
{undef $total_diggs}

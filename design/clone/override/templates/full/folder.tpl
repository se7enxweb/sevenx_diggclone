{* Design clone (sevenx_diggclone 1.1.12): a page of the diggClone project portal (class folder), in place of the
   design digg's story list. The page's title, its summary (short_description) and its text (description); beside it
   the portal's own navigation (parts/clone_nav.tpl) instead of digg.one's category sidebar. The portal's home is the
   folder at the top of the siteaccess (depth 2); its title is the site name. *}
{set-block scope=root variable=cache_ttl}3600{/set-block}
{def $clone_root_id = cond( $node.depth|le( 2 ), $node.node_id, $node.path_array[2] )}
<div class="content-view-full clone-page">
    <div class="class-folder">
        <div class="clone-layout">
            <article class="clone-main">
                <div class="attribute-header">
                    <h1>{if $node.node_id|eq( $clone_root_id )}{ezini( 'SiteSettings', 'SiteName' )|wash}{else}{$node.name|wash}{/if}</h1>
                </div>
                {if $node.data_map.short_description.has_content}
                    <div class="attribute-short clone-summary">
                        {attribute_view_gui attribute=$node.data_map.short_description}
                    </div>
                {/if}
                {if $node.data_map.description.has_content}
                    <div class="attribute-long">
                        {attribute_view_gui attribute=$node.data_map.description}
                    </div>
                {/if}
            </article>
            {include uri='design:parts/clone_nav.tpl' clone_root_id=$clone_root_id current_id=$node.node_id}
        </div>
    </div>
</div>
{undef $clone_root_id}

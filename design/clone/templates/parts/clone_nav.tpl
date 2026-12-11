{* Design clone (sevenx_diggclone 1.1.12): the side navigation of the diggClone project portal: its pages (the folders
   below the portal's home, in the content's order) and the project's links and the social networks that run diggClone, as three boxes coloured by the design
   digg's tokens (stylesheets/clone_portal.css). Parameters: clone_root_id (node id of the portal's home), current_id. *}
{def $clone_pages = fetch( 'content', 'list', hash( 'parent_node_id', $clone_root_id,
                                                   'class_filter_type', 'include', 'class_filter_array', array( 'folder' ),
                                                   'sort_by', fetch( 'content', 'node', hash( 'node_id', $clone_root_id ) ).sort_array ) )}
<nav class="clone-nav" aria-label="diggClone">
<div class="clone-nav-box">
    <span class="clone-nav-title">diggClone</span>
    <ul class="clone-nav-list">
        <li{if $current_id|eq( $clone_root_id )} class="current"{/if}><a href={"/"|ezurl}{if $current_id|eq( $clone_root_id )} aria-current="page"{/if}>Home</a></li>
        {foreach $clone_pages as $page}
        <li{if $current_id|eq( $page.node_id )} class="current"{/if}><a href={$page.url_alias|ezurl}{if $current_id|eq( $page.node_id )} aria-current="page"{/if}>{$page.name|wash}</a></li>
        {/foreach}
    </ul>
</div>
<div class="clone-nav-box">
    <span class="clone-nav-title">Project links</span>
    <ul class="clone-nav-list">
        <li><a href="https://demo.digg.one">Demo: demo.digg.one</a></li>
        <li><a href="https://github.com/se7enxweb/clone.digg.one">GitHub: clone.digg.one</a></li>
        <li><a href="https://github.com/se7enxweb/sevenx_diggclone">GitHub: sevenx_diggclone</a></li>
        <li><a href="https://github.com/se7enxweb/sevenx_digg">GitHub: sevenx_digg</a></li>
        <li><a href="https://packagist.org/packages/se7enxweb/clone.digg.one">Packagist</a></li>
        <li><a href="https://digg.one">digg.one</a></li>
    </ul>
</div>
<div class="clone-nav-box">
    <span class="clone-nav-title"><a href={"/network"|ezurl}>diggClone Social Networks</a></span>
    <ul class="clone-nav-list">
        <li><a href="https://slashnews.earth/">slashnews.earth</a></li>
        <li><a href="https://hackernewsdelta.com/">hackernewsdelta.com</a></li>
        <li><a href="https://digg.one/">digg.one</a></li>
    </ul>
</div>
</nav>
{undef $clone_pages}

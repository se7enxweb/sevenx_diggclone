{* Opens the layout of /tools/top-stories for a page built of widgets (owner request 2026-12-09): the What's Digg box
   (unless whats=false(): the pagelayout already shows it on category pages), the bordered box, the categories sidebar
   (parts/page_nav_sidebar.tpl, given sidebar_node, else the root node) and the widget column. Close it with
   parts/digg_layout_close.tpl. Used by the story, video, image and category full views.
     {include uri='design:parts/digg_layout_open.tpl' sidebar_node=$node whats=false()}
   dark=true() marks a page that is ready for prefers-color-scheme: dark (stylesheets/digg_category_cards.css).
   Styles: stylesheets/digg_widgets.css. *}
{if or( is_unset( $whats ), $whats )}{include uri='design:parts/whats_digg_sidebar.tpl'}{/if}
<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-category digg-widgets-page{if is_set( $dark )}{if $dark} digg-dark-ok{/if}{/if}">

        {if is_set( $sidebar_node )}{include uri='design:parts/page_nav_sidebar.tpl' current_node=$sidebar_node}{else}{include uri='design:parts/page_nav_sidebar.tpl' current_node=fetch( 'content', 'node', hash( 'node_id', ezini( 'NodeSettings', 'RootNode', 'content.ini' ) ) )}{/if}

        <div class="content-view-children float-break digg-widgets">

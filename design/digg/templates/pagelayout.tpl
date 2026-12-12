<!DOCTYPE html>
<html lang="{$site.http_equiv.Content-language|wash}" data-digg-accent="{ezini( 'BrandSettings', 'Accent', 'diggbrand.ini' )|wash}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
{* The page is built from cache-blocks keyed on the reader's roles and signed-in state ($user_hash), never on the
   member: what differs per member (the header's own links, the vote buttons) is written as markers and filled in for
   the reader on every request by diggclone_page_state (sevenx_diggclone), outside every cache-block. The header shows
   no basket, so the basket is not looked up. *}
{def $user_hash         = concat( $current_user.role_id_list|implode( ',' ), ',', $current_user.limited_assignment_value_list|implode( ',' ), ',', $current_user.is_logged_in|choose( 'a', 'm' ) )
     $path_array        = array()
     $path_normalized   = ''
     $indexpage         = ezini( 'NodeSettings', 'RootNode', 'content.ini' )
     $pagerootdepth    = ezini( 'SiteSettings', 'RootNodeDepth', 'site.ini' )
}
{* The kernel's page_head_displaystyles.tpl (an inline <style> for .limitdisplay-user-<id>) is not included: no digg
   template uses those classes; digg_theme.css hides .limitdisplay-user as ezwebin's core.css does (2026-12-10). *}

{if is_set( $extra_cache_key )|not}
    {def $extra_cache_key = ''}
{/if}

{def $current_node_id = first_set( $module_result.node_id, 0 )
     $current_node = fetch( content, node, hash( node_id, $current_node_id ) )}
{* hover preloading for anonymous visitors (site.ini [SpeculationSettings]), outside every cache-block *}
{include uri='design:page_head_speculation_rules.tpl'}
{def $dc_head=''}{set-block variable=dc_head}
{cache-block keys=array( $view_parameters.offset|int, $module_result.uri, $user_hash, $extra_cache_key )}
{def $pagedata         = ezpagedata()
     $pagestyle        = $pagedata.css_classes
     $locales          = fetch( 'content', 'translation_list' )
     $pagedesign       = $pagedata.template_look
     $pagedesign_class = fetch( 'content', 'class', hash( 'class_id', 'template_look' ) )}

{if $pagedesign_class.object_count|eq( 0 )|not}{set $pagedesign = $pagedesign_class.object_list[1]}{/if}{if is_set( $module_result.content_info )}{set $content_info = $module_result.content_info}{/if}

    {include uri='design:page_head.tpl'}
    {* Open Sans and Roboto are served with the design (stylesheets/fonts/, SIL Open Font License; under stylesheets/ because the rewrite rules serve design files only from such folders, @font-face with font-display: swap in
       digg_theme.css), no request to Google; the Latin part of the body font is preloaded so the text does not wait for
       the stylesheet. (Inter was loaded here but no stylesheet used it.) *}
    <link rel="preload" href={"stylesheets/fonts/open-sans/open-sans-latin-var.woff2"|ezdesign} as="font" type="font/woff2" crossorigin>
    {*<!-- splide -->
    <link rel="stylesheet" href={"javascript/splide/css/splide.min.css"|ezdesign()} >*}
    <!-- custom styles -->
    {include uri='design:page_head_style.tpl'}
    {include uri='design:page_head_script.tpl'}
    <script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-7402149281256266"
	    crossorigin="anonymous"></script>
</head>
{* To simplify IE css targeting. IE9 conforms, so threat as rest *}
<!--[if lt IE 7 ]><body class="digg-site ie6"><![endif]-->
<!--[if IE 7 ]>   <body class="digg-site ie7"><![endif]-->
<!--[if IE 8 ]>   <body class="digg-site ie8"><![endif]-->
<!--[if (gt IE 8)|!(IE)]><!--><body class="digg-site"><!--<![endif]-->

  <!-- Header area: START -->
    {include uri='design:page_header.tpl'}
  <!-- Header area: END -->

<script>
<!--
    var ezpRoot = "{'/'|ezurl( no )|rtrim( '/' )}";
    var ezpFilesRoot = "{'/'|ezroot( no )|rtrim( '/' )}";
    var ezpCurrentURL = {cond( is_set( $current_node_id ), concat( '"', $module_result.uri|wash( 'javascript' ), '"' ), 'false' )};
    var ezpReturnURL = {cond( is_set( $current_node_id ), $module_result.uri, '/' )|ezurl( , 'full' )};
// -->
</script>

    <!-- main starts -->
  <main class="main-sections">
    <!-- Complete page area: START -->

<!-- Change between "sidemenu"/"nosidemenu" and "extrainfo"/"noextrainfo" to switch display of side columns on or off  -->
{*<div id="page" class="{$pagestyle}">*}

  {if and( is_set( $pagedata.persistent_variable.extra_template_list ),
             $pagedata.persistent_variable.extra_template_list|count() )}
    {foreach $pagedata.persistent_variable.extra_template_list as $extra_template}
      {include uri=concat('design:extra/', $extra_template)}
    {/foreach}
  {/if}

  {cache-block keys=array( $module_result.uri, $user_hash, $extra_cache_key )}

  {*<!-- Top menu area: START -->
  {if $pagedata.top_menu}
    {include uri='design:page_topmenu.tpl'}
  {/if}
  <!-- Top menu area: END -->*}

 {* <!-- Path area: START -->
  {if $pagedata.show_path}
    {include uri='design:page_toppath.tpl'}
  {/if}
  <!-- Path area: END -->*}

  <!-- Toolbar area: START -->
  {if and( $pagedata.website_toolbar, $pagedata.is_edit|not)}
    {include uri='design:page_toolbar.tpl'}
  {/if}
  <!-- Toolbar area: END -->

  <!-- Columns area: START -->
  {*<div id="columns-position">
  <div id="columns" class="float-break"> *}

    {*<!-- Side menu area: START -->
    {if $pagedata.left_menu}
        {include uri='design:page_leftmenu.tpl'}
    {/if}
    <!-- Side menu area: END -->*}

  {/cache-block}

{/cache-block}
{/set-block}
{* the member's own header links filled in for the reader (diggclone_page_state): a few cheap lookups, no cache *}
{$dc_head|diggclone_page_state}
{undef $dc_head}

    <div class="container">
    {foreach $module_result.path as $index => $path}
        {if $index|ge($pagerootdepth)}
            {set $path_array = $path_array|append($path)}
        {/if}
        {if is_set($path.node_id)}
            {set $path_normalized = $path_normalized|append( concat('subtree_level_', $index, '_node_id_', $path.node_id, ' ' ))}
        {/if}
    {/foreach}

        <!-- Path area: START -->
        <div id="path">
    {include uri='design:parts/path.tpl'}
        </div>
        <!-- Path area: END -->
        {if and( is_set( $current_node ), is_object( $current_node ), $current_node.class_identifier|eq( 'category' ) )}
          {include uri='design:parts/whats_digg_sidebar.tpl'}
          {/if}
    <!-- Main area: START -->
    {*include uri='design:page_mainarea.tpl'*}
          <!-- Main area content: START -->
          {* the vote buttons fitted to the reader (diggclone_page_state): one query, outside every cache-block *}
          {$module_result.content|diggclone_page_state}
    </div>
    <!-- Main area content: END -->
    <!-- Main area: END -->
  </main>
    <!-- main ends -->


    {if is_unset($pagedesign)}
        {set $pagedata   = ezpagedata()
             $pagedesign = $pagedata.template_look}
    {/if}

    {*<!-- Extra area: START -->
    {if $pagedata.extra_menu}
        {include uri='design:page_extramenu.tpl'}
    {/if}
    <!-- Extra area: END -->*}

{*  </div>
  </div>*}
  <!-- Columns area: END -->

  <!-- Footer area: START -->
   {include uri='design:page_footer.tpl'}
   {*include uri="design:page_footer_secondary.tpl"*}

    <!-- scroll to top starts -->
    <div class="scroll-to-top-box fixed left-0 bottom-8 xl:bottom-12 w-full pointer-events-none">
      <div class="scroll-to-top-container lg:container mx-auto relative">
        <button
          type="button"
          id="scroll-to-top"
          class="scroll-to-top inline-flex items-center justify-center border border-solid border-orange-500 bg-orange-500 text-base text-white font-medium p-2 transition duration-500 hover:bg-orange-600 hover:text-white w-10 h-10 absolute bottom-0 right-4 z-30 pointer-events-auto"
        >
          <i class="fa-solid fa-arrow-up-long"></i>
        </button>
      </div>
    </div>
    <!-- scroll to top ends -->

    {* YouTube click-to-play and Google Analytics after the page (sevenx_diggclone), deferred *}
    <script src={"javascript/digg_page_extras.js"|ezdesign} defer></script>
    <!-- Google tag (gtag.js) -->
    {* the configuration (bcwebsitestatistics' own script, deferred); javascript/digg_page_extras.js fetches gtag.js
       once the page has loaded, so the library never holds the page up. None without an account. *}
    {def $dc_ga_id=ezini( 'BCWebsiteStatisticsSettings', 'Urchin', 'bcwebsitestatistics.ini' )}
    {if and( $dc_ga_id, $dc_ga_id|ne( 'disabled' ), ezini( 'BCWebsiteStatisticsSettings', 'PageSubmit', 'bcwebsitestatistics.ini' )|eq( 'enabled' ) )}
    {def $dc_ga_udn=cond( ezini_hasvariable( 'BCWebsiteStatisticsSettings', 'HostName', 'bcwebsitestatistics.ini' ), ezini( 'BCWebsiteStatisticsSettings', 'HostName', 'bcwebsitestatistics.ini' ), 'disabled' )}
    <script src={"javascript/bcwebsitestatistics_gtag.js"|ezdesign} data-bc-ga-id="{$dc_ga_id|wash}"{if and( $dc_ga_udn, $dc_ga_udn|ne( 'disabled' ) )} data-bc-ga-udn="{$dc_ga_udn|wash}"{/if} defer></script>
    {undef $dc_ga_udn}
    {/if}
    {undef $dc_ga_id}
  <!-- Footer area: END -->

    {* This comment will be replaced with actual debug report (if debug is on). *}
    <!--DEBUG_REPORT-->
  </body>
</html>

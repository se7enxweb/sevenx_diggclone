{* DropDown Menu : START *}

{def $root_node = fetch( 'content', 'node', hash( 'node_id', $indexpage ) )
     $top_menu_class_filter = ezini( 'MenuContentSettings', 'TopIdentifierList', 'menu.ini' )
     $top_menu_items = fetch( 'content', 'list', hash('parent_node_id', $root_node.node_id,
                                                      'sort_by', $root_node.sort_array,
						      'class_filter_type', 'include', 'class_filter_array', $top_menu_class_filter, 'ignore_visibility', false() ))
     $top_menu_hidden = cond( ezini_hasvariable( 'TopMenuSettings', 'HiddenNodeIDs', 'menu.ini' ), ezini( 'TopMenuSettings', 'HiddenNodeIDs', 'menu.ini' ), array() )
     $top_menu_last_ids = cond( ezini_hasvariable( 'TopMenuSettings', 'LastNodeIDs', 'menu.ini' ), ezini( 'TopMenuSettings', 'LastNodeIDs', 'menu.ini' ), array() )
     $top_menu_kept = array()
     $top_menu_last = array()
     $item_class = array()
     $level_2_items = 0
     $top_level_exclude_items = array( )
     $level_2_limit = 20
     $current_node_in_path = first_set($module_result.node_id, 0 )
     $current_node_in_path_2 = first_set($module_result.node_id, 0 )
     $cu_main_id=$current_user.contentobject.main_node_id
     $cu_main_node=fetch(content, node, hash( node_id, $cu_main_id) )
     $cu_main_node_uri=$cu_main_node.url_alias
     $cu_diggs_uri=concat( $cu_main_node.url_alias, '/diggs')
     $cu_submitted_uri=concat( $cu_main_node.url_alias, '/submitted')}
{* menu.ini [TopMenuSettings] (owner request 2026-12-10), set in the site's siteaccess settings (none: the menu as the
   content orders it): HiddenNodeIDs[] are left out of the header menu (their pages still work), LastNodeIDs[] are moved
   to its end in the order given; the content's own order is not changed. digg.one: settings/siteaccess/digg/menu.ini
   HiddenNodeIDs[]=94 (contact), LastNodeIDs[]=71 (about). *}
{foreach $top_menu_items as $top_menu_item}
    {if $top_menu_hidden|contains( $top_menu_item.node_id )}{continue}{/if}
    {if $top_menu_last_ids|contains( $top_menu_item.node_id )}{continue}{/if}
    {set $top_menu_kept = $top_menu_kept|append( $top_menu_item )}
{/foreach}
{foreach $top_menu_last_ids as $top_menu_last_id}
    {foreach $top_menu_items as $top_menu_item}
        {if and( $top_menu_item.node_id|eq( $top_menu_last_id ), $top_menu_hidden|contains( $top_menu_item.node_id )|not )}{set $top_menu_kept = $top_menu_kept|append( $top_menu_item )}{/if}
    {/foreach}
{/foreach}
{def $top_menu_items_count = $top_menu_kept|count()}
{set $top_menu_items = $top_menu_kept}

{* the categories mega menu (menu/digg_mega_categories.tpl): the item that carries it is menu.ini [TopMenuSettings]
   MegaMenuNodeID of the siteaccess; without it, the stories list the site opens with (site.ini [SiteSettings]
   IndexPage /content/view/full/<node>), when that is a header item (owner request 2026-12-11: as on digg.one); else
   the categories folder (diggstats.ini [CategoryCards] RootNodeID), as before. A site hides the categories folder's own
   item with HiddenNodeIDs[]. The extension sets no MegaMenuNodeID on purpose: its settings would override the
   siteaccess's. *}
{def $mega_root = cond( ezini_hasvariable( 'CategoryCards', 'RootNodeID', 'diggstats.ini' ), ezini( 'CategoryCards', 'RootNodeID', 'diggstats.ini' ), 0 )
     $mega_carrier = 0
     $mega_found = false()}
{if ezini_hasvariable( 'TopMenuSettings', 'MegaMenuNodeID', 'menu.ini' )}
    {set $mega_carrier = ezini( 'TopMenuSettings', 'MegaMenuNodeID', 'menu.ini' )}
{else}
    {if ezini( 'SiteSettings', 'IndexPage' )|begins_with( '/content/view/full/' )}{set $mega_carrier = ezini( 'SiteSettings', 'IndexPage' )|explode( '/' )|reverse.0}{/if}
    {foreach $top_menu_items as $mega_item}{if $mega_item.node_id|eq( $mega_carrier )}{set $mega_found = true()}{/if}{/foreach}
    {if $mega_found|not}{set $mega_carrier = $mega_root}{/if}
{/if}
<h3 class="navbar-nav-title">Menu</h3>
<ul class="navbar-nav">

  {if $top_menu_items_count}
    {foreach $top_menu_items as $key => $item}
      {set $item_class = array()
           $item_dropdown_class = array()
           $level_2_items = fetch('content', 'list', hash( 'parent_node_id', $item.node_id, 'sort_by', array( 'priority', false() ), 'limit', $level_2_limit))}
      {* the item named by MegaMenuNodeID (by default the categories folder) is a mega menu of every category
         (menu/digg_mega_categories.tpl; 2026-12-10, settings-driven 2026-12-11) *}
      {if $item.node_id|eq( $mega_carrier )}{include uri='design:menu/digg_mega_categories.tpl' item=$item categories_node_id=$mega_root}{continue}{/if}
      {set $item_class = $item_class|append("nav-link")}
      {if $current_node_in_path|eq($item.node_id)}
        {set $item_class = $item_class|append("active")}
      {/if}
      {if $key|eq(0)}
        {set $item_class = $item_class|append("firstli")}
      {/if}
      {if $top_menu_items_count|eq($key|inc)}
        {set $item_class = $item_class|append("lastli")}
      {/if}
      {if $item.node_id|eq($current_node_id)}
        {set $item_class = $item_class|append("current")}
      {/if}

      {if eq( $item.class_identifier, 'link')}
        {*Main Unauthenticated History Login Link*}

          {if or( $item.data_map.location.content|ne('/submit'), $item.data_map.location.content|eq('/content/view/sitemap/2'), $item.data_map.location.content|eq('/content/search/full/2'))}

              {* master submit menu item *}
              {run-once}
        <li class="dropdown" id="node_id_{$item.node_id}">

          {*$item.data_map.location.data_text|attribute(show,1)*}

                <div class="dropdown-button">
                    <a {if eq( $ui_context, 'browse' )} href=
                                                        {concat("content/browse/", $item.node_id)|ezurl}
                                                        {else}
                                                        href="{if $current_node.depth|lt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}"
                        {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                            target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {else}
                        onclick="{if and( $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}event.preventDefault();document.getElementById('btn-submit').click();{else}window.location.href = '{'/c'|ezurl( 'no' )}#select-a-category-first';{/if}"
                    {/if} title="{$item.data_map.location.data_text|wash}" {if $item_class}class="dropdown-link dropdown-folder" {/if}
                          rel={$item.url_alias|ezurl}>submit story</a>
                    <button type="button" class="dropdown-toggle" aria-label="dropdown toggle button"></button>
                </div>
                <div class="dropdown-menu">
                    <div>
                        <ul class="dropdown-nav">
                            <li>
                                <form name="create-story" method="post" action={'content/action'|ezurl}>
                                    <input type="hidden" name="ContentNodeID" value="{$current_node_id}" />
                                    <input type="hidden" name="ContentObjectID" value="{$current_node.contentobject_id}" />
                                    <input type="hidden" name="NodeID" value="{$current_node_id}" />
                                    {if $current_node.node_id|eq( 828 )}
                                        <input type="hidden" name="ClassID" value="31" />
                                    {else}
                                        <input type="hidden" name="ClassID" value="47" />
                                    {/if}
                                    <input type="submit" name="NewButton" value="Submit" id="btn-submit" hidden />
                                    <a href="{if $current_node.depth|lt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}" role="submit" class="dropdown-link" {if $pagedata.is_edit}onclick="return false;"{else}onclick="{if and( $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}event.preventDefault();document.getElementById('btn-submit').click();{else}window.location.href = '{'/c'|ezurl( 'no' )}#select-a-category-first';{/if}"{/if}>post story</a>
                                </form>
                            </li>
                            <li>
                                <form name="create-image" method="post" action={'content/action'|ezurl}>
                                    <input type="hidden" name="ContentNodeID" value="{$current_node_id}" />
                                    <input type="hidden" name="ContentObjectID" value="{$current_node.contentobject_id}" />
                                    <input type="hidden" name="NodeID" value="{$current_node_id}" />
                                    {if $current_node.node_id|eq( 828 )}
                                        <input type="hidden" name="ClassID" value="31" />
                                    {else}
                                        <input type="hidden" name="ClassID" value="47" />
                                    {/if}
                                    <input type="submit" name="NewButton" value="Submit" id="btn-image-submit" hidden />
                                    <a href="{if $current_node.depth|lt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}" role="submit" class="dropdown-link" {if $pagedata.is_edit}onclick="return false;"{else}onclick="{if and( $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}event.preventDefault();document.getElementById('btn-image-submit').click();{else}window.location.href = '{'/c'|ezurl( 'no' )}#select-a-category-first';{/if}"{/if}>post image</a>
                                </form>
                            </li>
                            <li>
                                <form name="create-youtube" method="post" action={'content/action'|ezurl}>
                                    <input type="hidden" name="ContentNodeID" value="{$current_node_id}" />
                                    <input type="hidden" name="ContentObjectID" value="{$current_node.contentobject_id}" />
                                    <input type="hidden" name="NodeID" value="{$current_node_id}" />
                                    <input type="hidden" name="ClassID" value="50" />
                                    <input type="submit" name="NewButton" value="Submit" id="btn-youtube-submit" hidden />
                                    <a href="{if $current_node.depth|lt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}" role="submit" class="dropdown-link" {if $pagedata.is_edit}onclick="return false;"{else}onclick="{if and( $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}event.preventDefault();document.getElementById('btn-youtube-submit').click();{else}window.location.href = '{'/c'|ezurl( 'no' )}#select-a-category-first';{/if}"{/if}>post youtube</a>
                                </form>
                            </li>
                            <li>
                                <form name="create-instagram" method="post" action={'content/action'|ezurl}>
                                    <input type="hidden" name="ContentNodeID" value="{$current_node_id}" />
                                    <input type="hidden" name="ContentObjectID" value="{$current_node.contentobject_id}" />
                                    <input type="hidden" name="NodeID" value="{$current_node_id}" />
                                    <input type="hidden" name="ClassID" value="51" />
                                    <input type="submit" name="NewButton" value="Submit" id="btn-instagram-submit" hidden />
                                    <a href="{if $current_node.depth|lt(2)}{'/submit'|ezurl( 'no' )}{else}{'/c'|ezurl( 'no' )}#select-a-category-first{/if}" role="submit" class="dropdown-link" {if $pagedata.is_edit}onclick="return false;"{else}onclick="{if and( $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}event.preventDefault();document.getElementById('btn-instagram-submit').click();{else}window.location.href = '{'/c'|ezurl( 'no' )}#select-a-category-first';{/if}"{/if}>post instagram</a>
                                </form>
                            </li>
                        </ul>
                    </div>
                </div>
              {/run-once}
              </li>
          {/if}
          {run-once}
          <li class="dropdown" id="node_id_{$item.node_id}">
          {* $item.data_map.location.data_text|attribute(show,1) *}
          {* master submit menu item *}
                <div class="dropdown-button">
                    <a {if eq( $ui_context, 'browse' )} href={concat("content/browse/", $item.node_id)|ezurl}{else} href=
                    "{if and( $current_user.contentobject_id|ne(10), $item.data_map.location.content|eq('/user/login' ) )}{'user/edit'|ezurl(no)}{else}/user/register{/if}"
                        {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                            target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {/if}
                        title="{$item.data_map.location.data_text|wash}" {if $item_class}class="dropdown-link dropdown-folder" {/if}
                        rel={$item.url_alias|ezurl}>account</a>
                    <button type="button" class="dropdown-toggle" aria-label="dropdown toggle button"></button>
                </div>
                <div class="dropdown-menu">
                    <div>
                        <ul class="dropdown-nav">
                        {if and( $current_user.contentobject_id|eq(10), $item.data_map.location.content|eq('/user/login' ) )}
                            <li>
                                <a href="/user/register" role="submit" class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>signup</a>
                            </li>
                            <li>
                                <a href="/user/login" role="submit" class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>login</a>
                            </li>
                            {* a new password by e-mail, for visitors only like signup and login (owner request 2026-12-10) *}
                            <li>
                                <a href={'/user/forgotpassword'|ezurl} class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>{'forgot password'|i18n( 'design/digg/menu' )}</a>
                            </li>
                        {/if}
                        {if and( $current_user.contentobject_id|ne(10), $item.data_map.location.content|eq('/user/login' ) )}
                            <li>
                                <a href={$cu_main_node_uri|ezurl} class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>{'your profile'|i18n( 'design/digg/menu' )}</a>
                            </li>
                            <li>
                                <form name="edit-user-profile" method="post" action={'content/action'|ezurl}>
                                    <input type="hidden" name="ContentNodeID" value="{$current_user.contentobject.main_node.node_id}" />
                                    <input type="hidden" name="ContentObjectID" value="{$current_user.contentobject.id}" />
                                    <input type="hidden" name="NodeID" value="{$current_user.contentobject.main_node.node_id}" />
                                    <input name="ContentObjectLanguageCode" value="eng-US" type="hidden">
                                    <input type="submit" name="EditButton" value="Submit" id="btn-edit-user-profile-submit" hidden />
                                    <a href="#" role="submit" class="dropdown-link"
                                     {if $pagedata.is_edit} onclick="return false;" {else}onclick="event.preventDefault();document.getElementById('btn-edit-user-profile-submit').click();"{/if}>edit profile</a>
                                </form>
                            </li>
                            <li>
                                <a href={$cu_diggs_uri|ezurl} role="submit" class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>your diggs</a>
                            </li>
                            <li>
                                <a href={$cu_submitted_uri|ezurl} role="submit" class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>your submissions</a>
                            </li>
                            <li>
                                <a href="/user/logout" role="submit" class="dropdown-link" {if $pagedata.is_edit} onclick="return false;" {/if}>logout</a>
                            </li>
                        {/if}
                        </ul>
                    </div>
                </div>
        </li>

    {if or( $item.data_map.location.data_text|eq('sitemap'), $item.data_map.location.data_text|eq('search'))}
        <li id="node_id_{$item.node_id}">

                  <a {if eq( $ui_context, 'browse' )} href=
                        {concat("content/browse/", $item.node_id)|ezurl}
                     {else}
                       href={$item.data_map.location.content|ezurl}
                       {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                          target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {/if}
                          title="{$item.data_map.location.data_text|wash}" {if $item_class}class="{$item_class|implode(" ")}" {/if}
                          rel={$item.url_alias|ezurl}>
                      {if $item.data_map.location.data_text}{$item.data_map.location.data_text|wash()}{else}{$item.name|wash()}{/if}</a>
              {/if}

              {* MAIN LOGIN CASE : See Bellow *}
              {if $current_user.contentobject_id|eq(10)}
                      {if and( $current_user.contentobject_id|eq(10), $item.data_map.location.content|ne('/user/login' ),  )}

                        <a {if eq( $ui_context, 'browse' )} href=
                          {concat("content/browse/", $item.node_id)|ezurl}
                        {else} href=#
                            {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                              target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {else}
                            onclick="event.preventDefault();document.getElementById('btn-submit').click();" {/if}
                            title="{$item.data_map.location.data_text|wash}" {if $item_class}class="{$item_class|implode(" ")}" {/if}
                            rel={$item.url_alias|ezurl}>submit</a>
                        {/if}
                      {elseif and( $currrent_user.contentobject_id|eq(10),$item.data_map.location.content|ne('/user/login' ) )}

                        <a {if eq( $ui_context, 'browse' )} href=
                          {concat("content/browse/", $item.node_id)|ezurl}
                        {else} href=#
                            {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                              target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {else}
                            onclick="event.preventDefault();document.getElementById('btn-submit').click();" {/if}
                            title="{$item.data_map.location.data_text|wash}" {if $item_class}class="{$item_class|implode(" ")}" {/if}
                            rel={$item.url_alias|ezurl}>submit</a>

                    {/if}
    {/run-once}
              {/if}
    </li>

        {*{$item.name}<hr>*}

        {*if and( $current_user.contentobject_id|eq( 10 ), or( $item.data_map.location.data_text|eq('login'), $item.data_map.location.data_text|eq('signup') ) )}
        <li>
          <a {if eq( $ui_context, 'browse' )} href=
            {concat("content/browse/", $item.node_id)|ezurl}
          {else}
              href={$item.data_map.location.content|ezurl}
              {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {/if}
                title="{$item.data_map.location.data_text|wash}" {if $item_class}class="{$item_class|implode(" ")}" {/if}
                rel={$item.url_alias|ezurl}>
                {if $item.data_map.location.data_text}{$item.data_map.location.data_text|wash()}{else}{$item.name|wash()}{/if}</a>
            </li>
          {/if*}


          {*if or( $item.name|eq('about'), $item.name|eq('diggall'))}
            <li id="node_id_{$item.node_id}">
            <a
            {if eq( $ui_context, 'browse' )} href={concat("content/browse/", $item.node_id)|ezurl}{else} href={$item.url_alias|ezurl}
            {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )} target="_blank" {/if}
            {/if}
            {if $pagedata.is_edit} onclick="return false;" {/if}
            title="{$item.data_map.location.data_text|wash}"
            role="button"
            {if $item_class} class="{$item_class|implode(" ")}"{/if}
            rel={$item.url_alias|ezurl}>{if $item.data_map.location.data_text}{$item.data_map.location.data_text|wash()}777777777777xxxxx{else}{$item.name|wash()}{/if}</a>
              </li>
            {/if *}
          {* $item|attribute(show,1)}<hr /> *}
          {* <b>{$item.class_identifier|attribute(show,1)}</b> *}

            {if and( $item.children_count|eq(0), and( $item.class_identifier|eq( 'link' ), $item.data_map.location.content|ne( '/user/login' ),  ) )}
              {*set $item_class=array()*}
              {*
                <li class="dropdown">

                <a role="button" href={if eq( $ui_context, 'browse' )}{concat("content/browse/", $item.node_id)|ezurl}{else}{$item.url_alias|ezurl}{/if}
                {if $item_class}class="{$item_class|implode(" ")}"{/if}
                {if $pagedata.is_edit}
                onclick="return false;"
                {/if}>{$item.name|wash()}77777777777777</a>
              *}

              <li><a {if eq( $ui_context, 'browse' )} href=
                {concat("content/browse/", $item.node_id)|ezurl}
              {else}
                    href={$item.data_map.location.content|ezurl}
                    {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                      target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {/if}
                      title="{$item.data_map.location.data_text|wash}" {if $item_class}class="{$item_class|implode(" ")}" {/if}
                      rel={$item.url_alias|ezurl}>
                      {if $item.data_map.location.data_text}{$item.data_map.location.data_text|wash()}{else}{$item.name|wash()}{/if}</a>
                  </li>
                {/if}

        {*if $item.class_identifier|eq( 'category' )}
        <li class="dropdown">
          <div class="dropdown-button">
            <a href={$item.url_alias|ezurl} class="dropdown-link" role="button">{$item.name|wash()}</a>
            {if $item.children|count}<button type="button" class="dropdown-toggle" aria-label="dropdown toggle button"></button>{/if}
          </div>
        {/if *}

        {if and( $item.class_identifier|ne( 'link' ), $current_user.contentobject.id|ne( 10 ) )}
          <li class="dropdown">
            <div class="dropdown-button">
              <a href={$item.url_alias|ezurl}
                class="{if $level_2_items|count()}dropdown-link{else}dropdown-link{/if} {if array( 807, 687, 71, 807, 94 )|contains( $item.node_id )}dropdown-folder{/if} {*$item_class|implode(" ")*}"
                role="button">{$item.name|wash()}</a>
              {if $item.children|count}<button type="button" class="dropdown-toggle"
                aria-label="dropdown toggle button"></button>{/if}
            </div>
          {elseif and( $item.class_identifier|ne( 'link' ), $current_user.contentobject.id|eq( 10 ) )}
          <li class="dropdown">
            <div class="dropdown-button">
              <a href={$item.url_alias|ezurl}
                class="{if $level_2_items|count()}dropdown-link{else}dropdown-link{/if} {if array( 807, 687, 71, 807, 94 )|contains( $item.node_id )}dropdown-folder{/if} {*$item_class|implode(" ")*}"
                role="button">{$item.name|wash()}</a>
              {if $item.children|count}<button type="button" class="dropdown-toggle"
                aria-label="dropdown toggle button"></button>{/if}
            </div>
          {/if}

        {if $top_level_exclude_items|contains( $item.node_id )}{continue}{/if}

        {if $level_2_items|count()}
            <div class="dropdown-menu">
              <div>
                <ul class="dropdown-nav">

                  {foreach $level_2_items as $key => $item}
                    {set $item_class = array()}
                    {set $item_class = $item_class|append("dropdown-link")}

                    {if $current_node_in_path_2|eq($item.node_id)}
                      {set $item_class = $item_class|append("active")}
                    {/if}
                    {if $key|eq(0)}
                      {set $item_class = $item_class|append("firstli")}
                    {/if}
                    {if $top_menu_items_count|eq( $key|inc )}
                      {set $item_class = $item_class|append("lastli")}
                    {/if}
                    {if $item.node_id|eq( $current_node_id )}
                      {set $item_class = $item_class|append("current")}
                    {/if}
                    {if eq( $item.class_identifier, 'link')}
                      <li id="node_id_{$item.node_id}">
                        <a {if eq( $ui_context, 'browse' )} href=
                          {concat("content/browse/", $item.node_id)|ezurl}
                        {else}
                            href={$item.data_map.location.content|ezurl}
                            {if and( is_set( $item.data_map.open_in_new_window ), $item.data_map.open_in_new_window.data_int )}
                              target="_blank" {/if} {/if} {if $pagedata.is_edit} onclick="return false;" {/if}
                              title="{$item.data_map.location.data_text|wash}" role="button" {if $item_class}
                              class="{$item_class|implode(" ")}" {/if}
                              rel={$item.url_alias|ezurl}>{if $item.data_map.location.data_text}{$item.data_map.location.data_text|wash()}{else}{$item.name|wash()}{/if}</a>
                          </li>
                        {else}
                          <li>
                            <a href={if eq( $ui_context, 'browse' )}{concat("content/browse/", $item.node_id)|ezurl}{else}{$item.url_alias|ezurl}{/if}
                              {if $item_class} class="{$item_class|implode(" ")}" {/if} {if $pagedata.is_edit} onclick="return false;"
                            {/if}>{$item.name|wash()}</a>
                        </li>
                      {/if}
                    {/foreach}
                  </ul>
                </div>
              </div>
            </li>
	            {/if}
    {/foreach}
  {/if}
</ul>
</div>

{undef $mega_root $mega_carrier $mega_found $level_2_items $root_node $top_menu_items $item_class $top_menu_items_count $current_node_in_path $current_node_in_path_2}

{* Top menu content: END *}
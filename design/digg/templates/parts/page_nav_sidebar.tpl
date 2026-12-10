
<div id="sidebar">
{* site figures on the front page (owner request 2026-12-09; topstories.tpl passes site_stats=true()) *}
{if is_set( $site_stats )}{if $site_stats}{include uri='design:parts/digg_site_stats.tpl'}{/if}{/if}


<ul class="main-menu">
{*
  <li id="main-submit"><a onclick="{if $current_node.depth|le(2)}document.getElementById('btn-submit').click(); return false;{/if}" href="{if $current_node.depth|lt(2)}https://digg.one/submit{else}https://digg.one/c#select-a-category-first{/if}">navigate to a category and submit a new story</a></li>
*}
<li id="main-submit"><a onclick="{if and( $current_node.node_id|ne( 277 ), $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}document.getElementById('btn-submit').click(); return false;{else}{/if}" href="{if and( $current_node.node_id|ne( 277 ), $current_node.node_id|ne( 687 ), $current_node.class_identifier|eq('category'), $current_node.node_id|ne(707), $current_node.depth|gt(2))}https://digg.one/#submit{else}https://digg.one/c#select-a-category-first{/if}">navigate to a category and submit a new story</a></li>

<li class="side-boxed"><div class="boxed">
<div>

{*<span>recently promoted stories:</span>*}

<span>categories for stories:</span>

{cache-block keys=array( 687 ) cache_ttl=3600}
{def $categories=fetch( 'content', 'list', hash( 'parent_node_id', 687, 'sort_by', array( 'priority', false() ) ) )}
{* $categories|attribute(show,1) *}

<ul class="column-list">
          <li><a href="https://digg.one/c">all</a></li>

	  {foreach $categories as $category}
              <li><a href={$category.url_alias|ezurl()}>{$category.name}</a></li>
	  {/foreach}

          </ul>
{/cache-block}<br style="clear: both;"></div></div></li>

{*        <li class="menu-item">
         <span id="bubble">digg&nbsp;podcast:<a href="http://web.archive.org/web/20051102024325/http://phobos.apple.com/WebObjects/MZStore.woa/wa/viewPodcast?id=76140881&amp;s=143441" id="p1">itunes</a> <a href="http://web.archive.org/web/20051102024325/http://odeo.com/channel/4565/view" id="p2">odeo</a> <a href="http://web.archive.org/web/20051102024325/http://feeds.feedburner.com/diggnation" id="p3">feed</a></span></li> *}

{*
<li><a href="https://digg.one/c/jshomepageedit">add digg news to your site</a></li>
<li><a href="https://digg.one/spy">digg spy</a></li>
*}

	<li><a href="https://digg.one/spy">digg spy</a></li>
	<li><a href="https://digg.one/tools/top-stories">top stories</a></li>
	<li><a href="https://digg.one/tools/top-users">top users</a></li>
	<li><a href="https://digg.one/content/search">search</a></li>
	<li><a href="https://digg.one/c/news">digg news</a></li>
	<li><a href="https://digg.one/contact/bug-report">report a website bug</a></li>

</ul>

<a href="https://digg.one/rss/feed/digg" class="rss">front page stories in Atom <img src={"digg/atom.gif"|ezimage()} alt="Atom" width="29" height="14"></a>
</div>

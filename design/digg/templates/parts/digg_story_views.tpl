{* The other views of one story as a widget (owner request 2026-12-09): back to the story by its URL alias, its
   comments, its category, who dugg it (spy/collectionlist), digg spy, the category's Atom feed when it has one,
   and the OPML list of all category feeds (diggcat/opml). Given node. Used by parts/digg_collectedinfo_page.tpl.
   Styles: stylesheets/digg_widgets.css (.digg-widget-links). *}
{def $dsv_feed=fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.parent.node_id, 'max_depth', 1 ) ).0}
<nav class="digg-widget digg-widget-story-views" aria-labelledby="digg-story-views-title">
    <header class="digg-widget-header">
        <h2 class="digg-widget-title" id="digg-story-views-title">More on this story</h2>
    </header>
    <div class="digg-widget-body">
        <ul class="digg-widget-links">
            <li><a href={$node.url_alias|ezurl}>&larr; the story</a></li>
            <li><a href="{$node.url_alias|ezurl( 'no' )}#comments">comments ({$node.children_count})</a></li>
            <li><a href={$node.parent.url_alias|ezurl}>{$node.parent.name|wash()}</a></li>
            <li><a href={concat( '/spy/collectionlist/', $node.object.id )|ezurl}>who dugg it</a></li>
            <li><a href={'/spy'|ezurl}>digg spy</a></li>
            {if is_object( $dsv_feed )}<li><a href={concat( '/rss/feed/', $dsv_feed.access_url )|ezurl} type="application/atom+xml">{$node.parent.name|wash()} Atom feed</a></li>{/if}
            <li><a href={'/diggcat/opml'|ezurl} type="text/x-opml">OPML of all categories</a></li>
        </ul>
    </div>
</nav>
{undef $dsv_feed}

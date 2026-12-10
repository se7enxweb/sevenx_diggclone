{* spy/collectionlist/<object id> (design digg, owner request 2026-12-09): who dugg one story, in the layout of
   /tools/top-stories like digg spy: the What's Digg box, the categories sidebar (parts/page_nav_sidebar.tpl) beside
   a column of widgets: the story (title back to the story, category, thumbnail, digg count, "Back to story"), then the
   voters as spy's cards without the story part (parts/digg_spy_card.tpl, rendered by modules/spy/spyfeed.php),
   paged by the (offset) view parameter, and "Back to story" again below. Data: modules/spy/collectionlist.php.
   Styles: stylesheets/digg_widgets.css. *}
{def $digg_sidebar_node=fetch( 'content', 'node', hash( 'node_id', ezini( 'NodeSettings', 'RootNode', 'content.ini' ) ) )
     $story_url=cond( $story_node, $story_node.url_alias|ezurl( 'no' ), false() )}

{include uri='design:parts/whats_digg_sidebar.tpl'}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-category digg-widgets-page">

        {include uri='design:parts/page_nav_sidebar.tpl' current_node=$digg_sidebar_node}

        <div class="content-view-children float-break digg-widgets">

            <section class="digg-widget digg-widget-story-head" aria-labelledby="digg-who-title">
                <header class="digg-widget-header">
                    <h1 class="digg-widget-title" id="digg-who-title">Who dugg: {$object.name|wash()}</h1>
                </header>
                <div class="digg-widget-body digg-spy-story-row">
                    {if and( $story_node, is_set( $story_node.data_map.image ), $story_node.data_map.image.has_content )}
                    <a class="digg-spy-thumb" href="{$story_url}" tabindex="-1" aria-hidden="true"><img src={$story_node.data_map.image.content['small'].url|ezroot} alt="" width="64" height="64" loading="lazy" decoding="async" /></a>
                    {/if}
                    <div class="digg-spy-what">
                        {if $story_url}<a class="digg-spy-story" href="{$story_url}">{$object.name|wash()}</a>{else}<span class="digg-spy-story">{$object.name|wash()}</span>{/if}
                        <div class="digg-spy-meta">
                            {if $category_node}<a class="digg-spy-category" href={$category_node.url_alias|ezurl}>{$category_node.name|wash()}</a>{/if}
                            <span class="digg-spy-count">{$digg_total} {cond( $digg_total|eq( 1 ), 'digg', 'diggs' )}</span>
                        </div>
                        {if $story_url}<p class="digg-widget-note"><a class="digg-back-link" href="{$story_url}">&larr; Back to story</a></p>{/if}
                    </div>
                </div>
            </section>

            <section class="digg-widget digg-widget-activity" aria-labelledby="digg-who-list-title">
                <header class="digg-widget-header">
                    <h2 class="digg-widget-title" id="digg-who-list-title">{cond( $digg_total|eq( 1 ), '1 member or visitor dugg it', concat( $digg_total, ' members and visitors dugg it' ) )|wash()}</h2>
                </header>
                {if $voters|count}
                <ol class="digg-widget-body digg-spy-feed" role="list">
                {foreach $voters as $entry}
                    {$entry.card}
                {/foreach}
                </ol>
                {else}
                <div class="digg-widget-body">
                    <p>Nobody has dugg this story yet.{if $story_url} <a href="{$story_url}">Be the first.</a>{/if}</p>
                </div>
                {/if}
                {if $digg_total|gt( $limit )}
                <div class="digg-widget-footer">
                {include name=navigator
                         uri='design:navigator/google.tpl'
                         page_uri=concat( '/spy/collectionlist/', $object.id )
                         item_count=$digg_total
                         view_parameters=$view_parameters
                         item_limit=$limit}
                </div>
                {/if}
                {if $story_url}<div class="digg-widget-footer"><a class="digg-back-link" href="{$story_url}">&larr; Back to story</a></div>{/if}
            </section>

        </div>
    </div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>

{undef $digg_sidebar_node $story_url}

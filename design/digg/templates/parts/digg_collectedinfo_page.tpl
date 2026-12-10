{* contextual/diggcollectedinfo/<node id> (owner request 2026-12-09): the diggs of one story, image or video in the
   frame of its full view (parts/digg_layout_open.tpl, parts/digg_layout_close.tpl, stylesheets/digg_widgets.css).
   Widgets: the story (title back to its URL alias, category, digg and comment counts, the digg box as on every
   story, the submitter and text), the digg/undigg breakdown, and the other views of the story
   (parts/digg_story_views.tpl). Light only, as the story page: not in the dark-ready set (digg_theme.css).
   Included by content/collectedinfo/{story,image,youtube_video,instagram_video}.tpl (collect.ini TypeList) with
     node, object, error, show_via (the "via <site>" of the link), show_link (the link attribute as a paragraph).
   Data: modules/contextual/collectedinfo.php (extension sevenx_digg). *}
{def $dci_url=$node.url_alias|ezurl( 'no' )
     $dci_total=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )[0]
     $dci_user_id=fetch( 'user', 'current_user' ).contentobject.id
     $dci_comments=$node.children_count}
{if $dci_total|eq( '' )}{set $dci_total=0}{/if}

{include uri='design:parts/digg_layout_open.tpl' sidebar_node=$node}

<section class="digg-widget digg-widget-story" aria-labelledby="digg-diggs-title">
    <header class="digg-widget-header">
        <h1 class="digg-widget-title" id="digg-diggs-title"><a href="{$dci_url}">{$node.name|wash()}</a></h1>
        <p class="digg-widget-meta">
            <a href={$node.parent.url_alias|ezurl}>{$node.parent.name|wash()}</a>
            &middot; {$dci_total} {cond( $dci_total|eq( 1 ), 'digg', 'diggs' )}
            &middot; <a href="{$dci_url}#comments">{$dci_comments} {cond( $dci_comments|eq( 1 ), 'comment', 'comments' )}</a>
        </p>
        <p class="digg-widget-note"><a class="digg-back-link" href="{$dci_url}">&larr; Back to the story</a></p>
    </header>
    <div class="digg-widget-body content-view-full">
        <div class="content-view-line">
        <div class="class-story float-break">
        <div class="news-full" id="main0">

        {if $error}
            {if and( is_set( $error_anonymous_user ), $error_anonymous_user )}
            <div class="warning"><p>{'Please log in to vote on this story.'|i18n( 'design/ezwebin/collectedinfo/poll' )}</p></div>
            {/if}
            {if and( is_set( $error_existing_data ), $error_existing_data )}
            <div class="warning"><p>{'You have already voted for this story.'|i18n( 'design/ezwebin/collectedinfo/poll' )}</p></div>
            {/if}
        {/if}

        {attribute_view_gui attribute=$node.data_map.diggs node=$node total_count=$dci_total total_diggs=$dci_total current_node=$node currentUserID=$dci_user_id}

        <div class="news-body">
            <p class="news-submitted">{def $dci_submitter=$node.object.author_array.0
                                               $dci_submitter_login=$dci_submitter.login
                                               $dci_submitter_url=$dci_submitter.contentobject.main_node.url_alias}<a href={$dci_submitter_url|ezurl()}><img src={"favicon/favicon.png"|ezimage()} alt="{$dci_submitter_login|wash()}" width="16" height="16"/></a> submitted by <a href={$dci_submitter_url|ezurl}>{$dci_submitter_login|wash()}</a> {$node.object.published|datetime( 'custom', '%Y/%m/%d %h:%i %a' )}{if and( $show_via, is_set( $node.data_map.link ), $node.data_map.link.has_content )}{def $dci_via=$node.data_map.link.content|explode( '/' )}{set $dci_via=cond( gt( $dci_via|count, 2 ), $dci_via.2, $node.data_map.link.content )|explode( ':' ).0|downcase}{if $dci_via|begins_with( 'www.' )}{set $dci_via=$dci_via|extract( 4 )}{/if} (via <a href="{$node.data_map.link.content|wash}" class="simple tight" title="{$node.name|wash}" rel="nofollow noopener">{$dci_via|wash}</a>){undef $dci_via}{/if}</p>
            {undef $dci_submitter $dci_submitter_login $dci_submitter_url}

            {if and( is_set( $node.data_map.intro ), $node.data_map.intro.has_content )}<div class="attribute-short">{attribute_view_gui attribute=$node.data_map.intro}</div>{/if}

            {if and( is_set( $node.data_map.body ), $node.data_map.body.has_content )}
            <div class="attribute-long">{attribute_view_gui attribute=$node.data_map.body}</div>
            {/if}

            {if and( $show_link, is_set( $node.data_map.link ), $node.data_map.link.has_content )}<p>{attribute_view_gui attribute=$node.data_map.link}</p>{/if}
        </div>

        </div>
        </div>
        </div>
    </div>
</section>

<section class="digg-widget digg-widget-diggs" aria-labelledby="digg-diggs-breakdown-title">
    <header class="digg-widget-header">
        <h2 class="digg-widget-title" id="digg-diggs-breakdown-title">Diggs</h2>
    </header>
    <div class="digg-widget-body">
    {foreach $object.contentobject_attributes as $dci_attribute}
        {if and( $dci_attribute.contentclass_attribute.is_information_collector, $dci_attribute.data_type_string|eq( 'ezdiggboxoption' ) )}
        {def $dci_attribute_id=cond( $dci_attribute|get_class|eq( 'digginfocollectionattribute' ), $dci_attribute.contentobject_attribute_id, $dci_attribute.id )
             $dci_content_attribute=cond( $dci_attribute|get_class|eq( 'digginfocollectionattribute' ), $dci_attribute.contentobject_attribute, $dci_attribute )
             $dci_votes=fetch( 'contextual', 'collected_digg_info_count', hash( 'object_attribute_id', $dci_attribute_id ) )
             $dci_counts=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $dci_attribute_id ) )}
        <ul class="digg-diggs-results">
        {foreach $dci_content_attribute.content.option_list as $dci_option}
            {def $dci_count=cond( is_set( $dci_counts[$dci_option.id] ), $dci_counts[$dci_option.id], 0 )}
            {def $dci_percent=cond( $dci_votes|gt( 0 ), round( div( mul( $dci_count, 100 ), $dci_votes ) ), 0 )}
            <li class="digg-diggs-result">
                <span class="digg-diggs-option">{$dci_option.value|wash()}</span>
                <progress class="digg-diggs-bar" max="100" value="{$dci_percent}" aria-label="{$dci_option.value|wash()}: {$dci_percent}%">{$dci_percent}%</progress>
                <span class="digg-diggs-figure">{$dci_percent}% &middot; {$dci_count} {cond( $dci_count|eq( 1 ), 'vote', 'votes' )}</span>
            </li>
            {undef $dci_count $dci_percent}
        {/foreach}
        </ul>
        {undef $dci_attribute_id $dci_content_attribute $dci_votes $dci_counts}
        {/if}
    {/foreach}
        <p class="digg-widget-note"><a href={concat( '/spy/collectionlist/', $node.object.id )|ezurl}>See who dugg it</a></p>
    </div>
</section>

{include uri='design:parts/digg_story_views.tpl' node=$node}

{include uri='design:parts/digg_layout_close.tpl'}
{undef $dci_url $dci_total $dci_user_id $dci_comments}

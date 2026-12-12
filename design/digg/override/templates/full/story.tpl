{* Story - Full view *}

{*def    $image_variation=ezini( 'LightboxSettings' , 'FullImageSize' , 'lightbox.ini' )*}
{* view cache per set of roles: the page holds no member's data (the pagelayout fills in the reader's header links and
   vote buttons after the cache), so signed-in readers share it like anonymous ones; a vote clears it (sevenx_digg).
   Anonymous readers' copy is kept 5 minutes, signed-in readers' an hour *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}3600{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}
{* The story page is kept in one cache-block per story and set of roles, never per member: the vote buttons are
   fitted to the reader by the pagelayout (diggclone_page_state), the moderation box and the comment form differ
   only by signed-in state and roles. Renewed by new content, by any vote (vote_version) and after an hour. *}
{def $current_node=false()}
{cache-block keys=array( 'dc-story', $node.node_id, $node.object.modified, $node.modified_subnode, fetch( 'contextual', 'vote_version' ),
                         concat( fetch( 'user', 'current_user' ).role_id_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ), ';', fetch( 'user', 'current_user' ).is_logged_in|choose( 'a', 'm' ) ) ) cache_ttl=3600}
{def $total_diggs=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )[0]|int
     $story_parent=$node.parent}

{* Frame (owner request 2026-12-09): the layout of /tools/top-stories with the story, moderation and comments as
   widgets (parts/digg_layout_open.tpl, parts/digg_layout_close.tpl, stylesheets/digg_widgets.css). *}
{include uri='design:parts/digg_layout_open.tpl' sidebar_node=$node}
<section class="digg-widget digg-widget-story" aria-label="Story">
    <div class="digg-widget-body content-view-full">
        <div class="class-story">

 {* <div class="attribute-byline">
        {if $node.data_map.author.content.is_empty|not()}
        <p class="author">
             {attribute_view_gui attribute=$node.data_map.author}
        </p>
        {/if}
        <p class="date">
             {$node.object.published|l10n(shortdatetime)}
        </p>
        </div> *}

<div class="content-view-line">
    <div class="class-story float-break">

 <div class="news-full" id="main0">

    {attribute_view_gui attribute=$node.data_map.diggs node=$node total_diggs=$total_diggs current_node=$node}

     <div class="news-body">
     <h3 id="title2"><a href={$node.data_map.link.content|ezurl}{*$node.url_alias|ezurl*}><!-- google_ad_section_start -->{$node.data_map.title.content|wash}</a></h3>
     <p class="news-submitted">{def $user_submited=$node.object.author_array.0 $user_submited_username=$user_submited.login $user_submited_node=$user_submited.contentobject.main_node.url_alias}<a href={$user_submited_node|ezurl()}><img src={"favicon/favicon.png"|ezimage()} alt="{$user_submited_username}" width="16" height="16" loading="lazy" decoding="async"/></a> submitted by <a href={$user_submited_node|ezurl}>{$user_submited_username}</a>{if $node.data_map.theme_song.has_content} listening to '<a href="{$node.data_map.theme_song.content}">{$node.data_map.theme_song.data_text}</a>'{/if} {$node.object.published|datetime( 'custom', '%Y/%m/%d %h:%i %a' )} {*5 hours 33 minutes ago*} {if $node.data_map.link.has_content}{def $sx_via = $node.data_map.link.content|explode( '/' )}{set $sx_via = cond( gt( $sx_via|count, 2 ), $sx_via.2, $node.data_map.link.content )|explode( ':' ).0|downcase}{if $sx_via|begins_with( 'www.' )}{set $sx_via = $sx_via|extract( 4 )}{/if}(via <a href="{$node.data_map.link.content|wash}" class="simple tight" title="{$node.data_map.title.content|wash}" rel="nofollow noopener">{$sx_via|wash}</a>){undef $sx_via}{/if}</p>

     {section show=$node.data_map.intro.content.is_empty|not}<p>{attribute_view_gui attribute=$node.data_map.intro}</p>{/section}

        {if $node.data_map.body.content.is_empty|not}
            <div class="attribute-long">
                {attribute_view_gui attribute=$node.data_map.body}
            </div>
        {/if}

        {*if eq( ezini( 'article', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if $node.data_map.intro.content.is_empty|not}
                <div class="attribute-short">
                    {attribute_view_gui attribute=$node.data_map.intro}
                </div>
            {/if}
        {/if*}

     {if eq( ezini( 'article', 'ImageInFullView', 'content.ini' ), 'enabled' )}
            {if $node.data_map.image.has_content}
                <div class="attribute-image">
                    {def $image_node=fetch(content,node,hash( node_id, $node.object.data_map.image.content[relation_list].0.node_id ) )}
                    {attribute_view_gui attribute=$node.data_map.image image_class=large href=$image_node.object.data_map.image.content[original].full_path|ezurl lightbox_class="large"}

                    {if $node.data_map.caption.has_content}
                    <div class="caption">
                        {attribute_view_gui attribute=$node.data_map.caption}
                    </div>
                    {/if}
                </div>
            {/if}
        {/if}

     <div class="news-details">
       <a href="{$node.url_alias|ezurl(no)}#comments" class="tool comments">{$node.children_count} comments</a>
       {*<a href="/web/20051201015817/http://digg.com/bnotice" class="tool">blog this</a>*}{* <span class="tool">category: <a href="/web/20051201015817/http://digg.com/science">science</a></span> *}
       <span class="tool">
       category: <a href={$story_parent.url_alias|ezurl}>{$story_parent.name|wash}</a> | <a href={concat("/spy/collectionlist/", $node.object.id)|ezurl} class="">{"story digg history"}</a>
       </span>
     </div>
     <!-- google_ad_section_end -->
	</div>
    </div>
	
        </div>
    </div>
</section>
<section class="digg-widget digg-widget-moderation" aria-label="Moderation">
    <div class="digg-widget-body">
     {include uri='design:diggmoderation/form.tpl' node=$node}
    </div>
</section>
{def $digg_comments_html=''}{set-block variable=digg_comments_html}
        {if is_unset( $versionview_mode )}
        {if $node.data_map.enable_comments.data_int}
        {* Comments: the list of comments is collapsed by default and opened by the visitor (a native details/summary
           disclosure: click, tap, Enter and Space work without any script, and without JavaScript or CSS the list is
           still one click away). The "New comment" button stays outside the collapsed list, always visible (first in the
           markup, so it comes first without CSS too; the stylesheet puts it beside the toggle on wide screens).
           design digg_account: stylesheets/digg_comments.css (look), javascript/digg_comments.js (opens the list for
           a #comments / #comment-<node id> link, and after the visitor comes back from writing a comment). *}
        {def $digg_comments=fetch_alias( comments, hash( parent_node_id, $node.node_id ) )
             $digg_comment_count=$digg_comments|count()
             $digg_can_comment=fetch( 'content', 'access', hash( 'access', 'create',
                                                                 'contentobject', $node,
                                                                 'contentclass_id', 'comment' ) )}
        <div class="border-rounded digg-comments" id="comments" data-digg-comments="{$node.node_id}">
            <h2>{"Comments"|i18n("design/ezwebin/full/article")}</h2>
            <div class="digg-comments-bar{if $digg_can_comment|not} digg-comments-bar--login{/if}">
                <div class="digg-comments-new">
                {if $digg_can_comment}
                    <form method="post" action={"content/action"|ezurl} class="digg-comments-new-form">
                    <input type="hidden" name="ClassIdentifier" value="comment" />
                    <input type="hidden" name="NodeID" value="{$node.object.main_node.node_id}" />
                    <input type="hidden" name="ContentLanguageCode" value="{ezini( 'RegionalSettings', 'Locale', 'site.ini')}" />
                    <input class="button new_comment" type="submit" name="NewButton" value="{'New comment'|i18n( 'design/ezwebin/full/article' )}" />
                    </form>
                {else}
                    <p>{'%login_link_startLog in%login_link_end or %create_link_startcreate a user account%create_link_end to comment.'|i18n( 'design/ezwebin/full/article', , hash( '%login_link_start', concat( '<a href="', '/user/login'|ezurl(no), '">' ), '%login_link_end', '</a>', '%create_link_start', concat( '<a href="', "/user/register"|ezurl(no), '">' ), '%create_link_end', '</a>' ) )}</p>
                {/if}
                </div>

                {if $digg_comment_count|gt( 0 )}
                <details class="digg-comments-disclosure" id="digg-comments-{$node.node_id}">
                    <summary class="digg-comments-toggle"><span class="digg-comments-label-show">Show comments ({$digg_comment_count})</span><span class="digg-comments-label-hide" hidden>Hide comments ({$digg_comment_count})</span></summary>
                    <div class="content-view-children digg-comments-list">
                        {foreach $digg_comments as $comment}
                            {node_view_gui view='line' content_node=$comment}
                        {/foreach}
                    </div>
                </details>
                {else}
                <p class="digg-comments-none">No comments yet.</p>
                {/if}

            </div>
        </div>
        {undef $digg_comments $digg_comment_count $digg_can_comment}
        {/if}
        {/if}

{/set-block}
{if $digg_comments_html|trim}
<section class="digg-widget digg-widget-comments" aria-label="Comments">
    <div class="digg-widget-body">
{$digg_comments_html}
    </div>
</section>
{/if}
{undef $digg_comments_html}
        {* if eq( ezini( 'TipAFriend', 'Enabled' ), 'true' )}
        <div class="attribute-tipafriend">
            <p><a href={concat( "/content/tipafriend/", $node.node_id )|ezurl} title="{'Tip a friend'|i18n( 'design/ezwebin/full/article' )}">{'Tip a friend'|i18n( 'design/ezwebin/full/article' )}</a></p>
        </div>
        {/if *}

{include uri='design:parts/digg_layout_close.tpl'}
{undef $total_diggs $story_parent}
{/cache-block}

{* One vote on digg spy (owner request 2026-12-09): the voter chip (a member's avatar or initial, public name linking to
   the member's page, MEMBER badge; or Anonymous Coward #nnnn with the AC icon and ANONYMOUS badge), "dugg", the story
   with its thumbnail, category, how long ago and its digg count. $vote comes from sevenxDiggCloneSpyFeed
   (modules/spy/spyfeed.php); the same card is rendered for the page and for the live feed (spy/feed), so it carries
   nothing that belongs to the reader. data-key tells the page's script which votes it already shows. With
   $card_mode 'voter' (spy/collectionlist, one story) the story part is left out; anything else shows it. *}
<li class="digg-spy-vote {if $vote.is_member}is-member{else}is-anonymous{/if}" data-key="{$vote.key|wash()}">
    <div class="digg-spy-voter">
    {if $vote.is_member}
        {if and( is_set( $vote.member_node.data_map.image ), $vote.member_node.data_map.image.has_content )}
        <img class="digg-spy-avatar" src={$vote.member_node.data_map.image.content['small'].url|ezroot} alt="" width="40" height="40" loading="lazy" decoding="async" />
        {else}
        <span class="digg-spy-avatar is-initials" aria-hidden="true">{$vote.initial|wash()}</span>
        {/if}
        <a class="digg-spy-name" href={$vote.member_node.url_alias|ezurl}>{$vote.member_name|wash()}</a>
        <span class="digg-spy-badge is-member">member</span>
    {else}
        <span class="digg-spy-avatar is-anonymous" aria-hidden="true">AC</span>
        <span class="digg-spy-name">Anonymous Coward <span class="digg-spy-ordinal">#{$vote.anonymous_number}</span></span>
        <span class="digg-spy-badge is-anonymous">anonymous</span>
    {/if}
    </div>
    {if or( is_unset( $card_mode ), $card_mode|ne( 'voter' ) )}
    <div class="digg-spy-story-row">
        {* the digg box as the lists show it (ezdiggboxoption: ul.news-digg, li.digg-count, li.digg-it); the card is shared
           by every reader, so "digg it" opens the story, where the reader's own vote control is *}
        <ul class="news-digg digg-spy-diggbox">
            <li class="digg-count shade-5"><a href={concat( '/contextual/diggcollectedinfo/', $vote.story_node.node_id )|ezurl}>{$vote.diggs} {cond( $vote.diggs|eq( 1 ), 'digg', 'diggs' )}</a></li>
            <li class="digg-it"><a href={$vote.story_node.url_alias|ezurl}>digg it</a></li>
        </ul>
        {if and( is_set( $vote.story_node.data_map.image ), $vote.story_node.data_map.image.has_content )}
        <a class="digg-spy-thumb" href={$vote.story_node.url_alias|ezurl} tabindex="-1" aria-hidden="true"><img src={$vote.story_node.data_map.image.content['small'].url|ezroot} alt="" width="64" height="64" loading="lazy" decoding="async" /></a>
        {/if}
        <div class="digg-spy-what">
            <span class="digg-spy-verb">dugg</span>
            <a class="digg-spy-story" href={$vote.story_node.url_alias|ezurl}>{$vote.story_node.name|wash()}</a>
            {if and( is_set( $vote.intro ), $vote.intro )}<p class="digg-spy-teaser">{$vote.intro|wash()}</p>{/if}
            <div class="digg-spy-meta">
                {if $vote.category_node}<a class="digg-spy-category" href={$vote.category_node.url_alias|ezurl}>{$vote.category_node.name|wash()}</a>{/if}
                <time class="digg-spy-time" datetime="{$vote.time|datetime( 'custom', '%Y-%m-%dT%H:%i:%s' )}" data-ts="{$vote.time}">{$vote.ago|wash()}</time>
                {if is_set( $vote.comments )}<a class="digg-spy-comments" href={concat( $vote.story_node.url_alias, '#comments' )|ezurl}>{$vote.comments} {cond( $vote.comments|eq( 1 ), 'comment', 'comments' )}</a>{/if}
            </div>
        </div>
    </div>
    {else}
    <div class="digg-spy-meta">
        <span class="digg-spy-verb">dugg it</span>
        <time class="digg-spy-time" datetime="{$vote.time|datetime( 'custom', '%Y-%m-%dT%H:%i:%s' )}" data-ts="{$vote.time}">{$vote.ago|wash()}</time>
    </div>
    {/if}
</li>

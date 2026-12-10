{* Follow or unfollow a category (owner request 2026-12-09): a form that posts to diggcat/follow and comes back to
   this page; javascript/digg_category_cards.js sends it through ezjscore (diggcat::follow) and flips the button in
   place. Visitors get a link to the sign-in page.
     {include uri='design:parts/digg_follow_button.tpl' category=$category signed_in=true() followed=false() back='/c'} *}
{if $signed_in}
<form class="dc-follow-form" method="post" action={'diggcat/follow'|ezurl} data-dc-follow data-dc-name="{$category.name|wash}">
    <input type="hidden" name="NodeID" value="{$category.node_id}" />
    <input type="hidden" name="FollowAction" value="{if $followed}unfollow{else}follow{/if}" />
    <input type="hidden" name="RedirectURI" value="{if is_set( $back )}{$back|wash}{else}/c{/if}" />
    <button type="submit" class="dc-button dc-follow-button" aria-pressed="{if $followed}true{else}false{/if}" title="{if $followed}Stop following {$category.name|wash}{else}Follow {$category.name|wash}{/if}">{if $followed}Following{else}Follow{/if}</button>
</form>
{else}
<a class="dc-button dc-follow-button" href={'user/login'|ezurl} title="Sign in to follow {$category.name|wash}">Follow</a>
{/if}

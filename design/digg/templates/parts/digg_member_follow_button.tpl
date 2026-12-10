{* Follow or unfollow a member (owner request 2026-12-10): a form that posts to diggcat/followmember and comes back to
   this page; javascript/digg_category_cards.js asks the state of every button of the page at once (ezjscore
   diggcat::memberstate: the pages are cached for everybody, so the button is drawn as "Follow" and set by the script),
   sends presses through ezjscore (diggcat::memberfollow) and flips the button in place. Visitors get a link to the
   sign-in page. Never shown on one's own card (the script hides it).
     {include uri='design:parts/digg_member_follow_button.tpl' member_id=14 name='Ann' signed_in=true() followed=false() back='/users/members'}
   followed=true() draws the button as Following (pages that belong to the member, as diggcat/people). *}
{if $signed_in}
<form class="dc-follow-form dm-follow-form" method="post" action={'diggcat/followmember'|ezurl} data-dm-follow data-dm-member="{$member_id}" data-dm-name="{$name|wash}">
    <input type="hidden" name="MemberID" value="{$member_id}" />
    <input type="hidden" name="FollowAction" value="{if $followed}unfollow{else}follow{/if}" />
    <input type="hidden" name="RedirectURI" value="{if is_set( $back )}{$back|wash}{else}/users/members{/if}" />
    <button type="submit" class="dc-button dm-follow-button" aria-pressed="{if $followed}true{else}false{/if}" title="{if $followed}Stop following{else}Follow{/if} {$name|wash}">{if $followed}Following{else}Follow{/if}</button>
</form>
{else}
<a class="dc-button dm-follow-button" href={'user/login'|ezurl} title="Sign in to follow {$name|wash}">Follow</a>
{/if}

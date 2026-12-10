{* diggcat/people (owner request 2026-12-10): "People I follow", the members the signed-in member follows, as the
   member cards of /users/members. Variables from modules/diggcat/people.php: $members (cards, newest follow first). *}
{include uri='design:parts/digg_layout_open.tpl' dark=true()}

<section class="digg-widget dm-page-head" aria-labelledby="dm-people-title">
    <header class="digg-widget-header">
        <h1 class="digg-widget-title" id="dm-people-title">People I follow</h1>
        <p class="digg-widget-meta">{if $members|count}You follow {$members|count} member{if $members|count|ne( 1 )}s{/if}.{else}Your list is ready for the first member you follow.{/if}</p>
    </header>
    <div class="digg-widget-body">
        <ul class="dc-links">
            <li><a href={'users/members'|ezurl}>All members</a></li>
            <li><a href={'diggcat/my'|ezurl}>My categories</a></li>
        </ul>
    </div>
</section>

<section class="dc-cards dm-cards" aria-label="People I follow">
    {if $members|count}
    <ol class="dc-grid dm-grid" data-dm-grid>
    {foreach $members as $dm_member}
        {include uri='design:parts/digg_member_card.tpl' member=$dm_member signed_in=true() followed=true() back='/diggcat/people'}
    {/foreach}
    </ol>
    {else}
    <p class="dm-none">Find people on <a href={'users/members'|ezurl}>the members page</a> and press Follow on their cards; they then show here.</p>
    {/if}
</section>

{include uri='design:parts/digg_layout_close.tpl'}

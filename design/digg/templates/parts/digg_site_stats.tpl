{* Site figures for the front page sidebar (owner request 2026-12-09): stories today and this week, members active
   this week, diggs and comments today, the hottest category of the week (fetch( 'diggstats', 'site' )). *}
{def $s=fetch( 'diggstats', 'site' )}
<section class="dc-scope dc-site-stats" aria-labelledby="dc-site-stats-title">
    <h2 class="dc-site-title" id="dc-site-stats-title">{ezini( 'BrandSettings', 'Name', 'diggbrand.ini' )|wash} today</h2>
    <dl class="dc-stats">
        <div class="dc-stat"><dt>Stories today</dt><dd>{$s.stories_today} <span class="dc-stat-note">{$s.stories_week} this week</span></dd></div>
        <div class="dc-stat"><dt>Active members</dt><dd>{$s.active_members_week} <span class="dc-stat-note">this week</span></dd></div>
        <div class="dc-stat"><dt>Diggs today</dt><dd>{$s.diggs_today}</dd></div>
        <div class="dc-stat"><dt>Comments today</dt><dd>{$s.comments_today}</dd></div>
    </dl>
    {if $s.hottest_category}
    <p class="dc-site-hot"><span class="dc-highlight-label">Hottest category</span> <a class="dc-member-cat dc-accent-{$s.hottest_category.accent}" href={$s.hottest_category.url|ezurl}><img class="dc-member-cat-icon" src={concat( 'categories/', $s.hottest_category.icon )|ezimage} alt="" width="20" height="20" decoding="async" />{$s.hottest_category.name|wash}</a> <span class="dc-stat-note">{$s.hottest_category.this_week} stories, diggs and comments this week</span></p>
    {/if}
    <p class="dc-site-link"><a href={'c'|ezurl}>All categories with their figures</a></p>
</section>
{undef $s}

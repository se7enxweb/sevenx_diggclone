{* A member's figures on the profile (owner request 2026-12-09): stories submitted, diggs given and received,
   comments, member since, rank among submitters and top categories (fetch( 'diggstats', 'member' ),
   classes/sevenxdiggclonestats.php; no query per profile).
     {include uri='design:parts/digg_member_stats.tpl' user_id=$node.contentobject_id since=$node.object.published} *}
{def $m=fetch( 'diggstats', 'member', hash( 'user_id', $user_id ) )}
<section class="dc-scope dc-member-stats" aria-label="Activity">
    <dl class="dc-stats dc-stats--wide">
        <div class="dc-stat"><dt>Stories</dt><dd>{$m.stories}{if $m.rank|gt( 0 )} <a class="dc-rank" href={'tools/top-users'|ezurl} title="Rank among {$m.ranked} submitters by stories">#{$m.rank}</a>{/if}</dd></div>
        <div class="dc-stat"><dt>Diggs given</dt><dd>{$m.diggs_given}</dd></div>
        <div class="dc-stat"><dt>Diggs received</dt><dd>{$m.diggs_received}</dd></div>
        <div class="dc-stat"><dt>Comments</dt><dd>{$m.comments}</dd></div>
    </dl>
    <p class="dc-member-since">Member since <time datetime="{$since|datetime( 'custom', '%Y-%m-%d' )}">{$since|datetime( 'custom', '%F %Y' )}</time> ({include uri='design:parts/digg_ago.tpl' time=$since})</p>
    {if $m.categories|count}
    <p class="dc-member-cats"><span class="dc-highlight-label">Top categories</span>
    {foreach $m.categories as $cat}<a class="dc-member-cat dc-accent-{$cat.accent}" href={$cat.url|ezurl}><img class="dc-member-cat-icon" src={concat( 'categories/', $cat.icon )|ezimage} alt="" width="20" height="20" decoding="async" />{$cat.name|wash} <span class="dc-count">{$cat.count}</span></a>{delimiter} {/delimiter}{/foreach}
    </p>
    {/if}
</section>
{undef $m}

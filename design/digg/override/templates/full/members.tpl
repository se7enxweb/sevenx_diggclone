{* /users/members, the member directory (owner request 2026-12-10; was a plain list of names): one card per member
   with avatar, rank, member since, stories, comments, diggs given and received, top categories and last activity;
   sort tabs (most active, newest, most stories, A-Z) and a find box; pages through parts/digg_pagination.tpl. In the
   layout of /c as widgets (parts/digg_layout_open.tpl), light and dark.

   Addresses are view parameters only: /users/members/(sort)/newest/(filter)/ann/(offset)/30. The find form posts to
   diggcat/members, which redirects to those (no JavaScript needed); with JavaScript the cards of the page are also
   filtered while typing (javascript/digg_category_cards.js).
   Figures: fetch( 'diggstats', 'members' ) over the shared figures (classes/sevenxdiggclonestats.php); a page costs
   two queries for its avatars, never one per card. The page is not view-cached; the cards are one cache-block per
   figures version, sort and page (parts/digg_members_list.tpl); a filtered page is drawn without a cache-block, so
   made-up filters cannot fill the cache.
   Override: siteaccess digg override.ini [full_users_members] (object 11, node 12). *}
{set-block scope=root variable=cache_ttl}0{/set-block}
{def $dm_sorts=hash( 'active', 'Most active', 'newest', 'Newest', 'stories', 'Most stories', 'name', 'A–Z' )
     $dm_sort='active'
     $dm_filter=''
     $dm_offset=0
     $dm_limit=ezini( 'Members', 'PageLimit', 'diggstats.ini' )|int
     $dm_version=fetch( 'diggstats', 'version' )
     $dm_signed_in=fetch( 'user', 'current_user' ).is_logged_in}
{if is_set( $view_parameters.sort )}{if is_set( $dm_sorts[$view_parameters.sort] )}{set $dm_sort=$view_parameters.sort}{/if}{/if}
{if is_set( $view_parameters.filter )}{if $view_parameters.filter}{set $dm_filter=$view_parameters.filter}{/if}{/if}
{if is_set( $view_parameters.offset )}{set $dm_offset=$view_parameters.offset|int}{/if}
{if $dm_limit|lt( 1 )}{set $dm_limit=30}{/if}

{include uri='design:parts/digg_layout_open.tpl' sidebar_node=$node dark=true()}

{if $dm_filter}
{include uri='design:parts/digg_members_list.tpl' node=$node sort=$dm_sort filter=$dm_filter offset=$dm_offset limit=$dm_limit signed_in=$dm_signed_in}
{else}
{cache-block keys=array( 'dm-members', $dm_version, $dm_sort, $dm_offset, $dm_limit, $dm_signed_in ) ignore_content_expiry}
{include uri='design:parts/digg_members_list.tpl' node=$node sort=$dm_sort filter='' offset=$dm_offset limit=$dm_limit signed_in=$dm_signed_in}
{/cache-block}
{/if}

{include uri='design:parts/digg_layout_close.tpl'}
{undef $dm_sorts $dm_sort $dm_filter $dm_offset $dm_limit $dm_version $dm_signed_in}

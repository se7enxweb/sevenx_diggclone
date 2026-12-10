{* The navigator of the digg list views (front page, categories, digg spy, search, profiles, folders ...): since
   2026-12-10 (owner request) the shared pagination component, parts/digg_pagination.tpl, with the same parameters
   as before (page_uri, page_uri_suffix, item_count, item_limit, view_parameters); left_max and right_max are no
   longer needed. The old markup (span.pages) is in the change backup of 2026-12-10. *}
{if is_set( $page_uri_suffix )}
{include uri='design:parts/digg_pagination.tpl' page_uri=$page_uri page_uri_suffix=$page_uri_suffix item_count=$item_count item_limit=$item_limit view_parameters=$view_parameters}
{else}
{include uri='design:parts/digg_pagination.tpl' page_uri=$page_uri item_count=$item_count item_limit=$item_limit view_parameters=$view_parameters}
{/if}

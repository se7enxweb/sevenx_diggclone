{* The layout set digg_order (settings/layout.ini.append.php): only the page's own content, for javascript/digg_list_order.js,
   which reads from it the order of a list that is ordered by diggs after a vote and puts the list on the page in that
   order. Never kept by a page cache ({cache_until( 0 )}: X-LiteSpeed-Cache-Control: no-cache), so the order is always
   the one a full reload would show. *}{cache_until( 0 )}<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="robots" content="noindex, nofollow"><title>{$module_result.path|reverse.0.text|wash}</title></head>
<body>{$module_result.content}</body></html>

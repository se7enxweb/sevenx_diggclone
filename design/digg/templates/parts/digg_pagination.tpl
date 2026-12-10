{* digg.one pagination (owner request 2026-12-10): numbered pages with first, previous, next and last, the current page
   marked (aria-current="page"), gaps for long ranges, 44px targets and focus rings; pages are view parameters
   (/(offset)/30), the other view parameters (sort, filter ...) are kept, never a query string of our own.
     {include uri='design:parts/digg_pagination.tpl' page_uri=$node.url_alias item_count=$count item_limit=30
              view_parameters=$view_parameters}
   Optional: page_uri_suffix (appended to every link, e.g. the search form's query), label (aria-label, default
   "Pagination"), unit (what is counted, for the status line, e.g. "members").
   Phones keep previous, next, the first, current and last page; the neighbours from 400px, the rest from 640px.
   Styles: stylesheets/digg_widgets.css (.digg-pager). navigator/google.tpl, the list views' navigator, uses it. *}
{def $dp_limit=cond( $item_limit|gt( 0 ), $item_limit|int, 10 )
     $dp_last=$item_count|div( $dp_limit )|ceil|int
     $dp_offset=0
     $dp_cur=1
     $dp_suffix=''
     $dp_params=''
     $dp_offset_text=cond( eq( ezini( 'ControlSettings', 'AllowUserVariables', 'template.ini' ), 'true' ), '/(offset)/', '/offset/' )
     $dp_lo=2
     $dp_hi=1
     $dp_d=0
     $dp_label='Pagination'}
{if $dp_last|gt( 1 )}
{if is_set( $view_parameters.offset )}{set $dp_offset=$view_parameters.offset|int}{/if}
{set $dp_cur=$dp_offset|div( $dp_limit )|floor|int|inc}
{if $dp_cur|gt( $dp_last )}{set $dp_cur=$dp_last}{/if}
{if $dp_cur|lt( 1 )}{set $dp_cur=1}{/if}
{if is_set( $page_uri_suffix )}{if $page_uri_suffix}{set $dp_suffix=$page_uri_suffix}{/if}{/if}
{if is_set( $label )}{set $dp_label=$label}{/if}
{foreach $view_parameters as $dp_key => $dp_value}{if and( $dp_key|ne( 'offset' ), $dp_value|ne( '' ) )}{set $dp_params=concat( $dp_params, '/(', $dp_key, ')/', $dp_value )}{/if}{/foreach}
{* the window: two pages each side of the current one; a single page between it and an end is shown instead of a gap *}
{set $dp_lo=max( 2, $dp_cur|sub( 2 ) )
     $dp_hi=min( $dp_last|dec, $dp_cur|sum( 2 ) )}
{if $dp_lo|eq( 3 )}{set $dp_lo=2}{/if}
{if $dp_hi|eq( $dp_last|sub( 2 ) )}{set $dp_hi=$dp_last|dec}{/if}
<nav class="digg-pager" aria-label="{$dp_label|wash}">
    <ul class="digg-pager-list">
        {if $dp_cur|gt( 1 )}
        <li class="digg-pager-item digg-pager-edge"><a class="digg-pager-link" href={concat( $page_uri, $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-icon" aria-hidden="true">&laquo;</span><span class="digg-pager-label">First</span></a></li>
        <li class="digg-pager-item digg-pager-step"><a class="digg-pager-link" rel="prev" href={concat( $page_uri, cond( $dp_cur|gt( 2 ), concat( $dp_offset_text, $dp_cur|sub( 2 )|mul( $dp_limit ) ), '' ), $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-icon" aria-hidden="true">&lsaquo;</span><span class="digg-pager-label">Previous</span></a></li>
        {else}
        <li class="digg-pager-item digg-pager-edge"><span class="digg-pager-link is-disabled" aria-disabled="true"><span class="digg-pager-icon" aria-hidden="true">&laquo;</span><span class="digg-pager-label">First</span></span></li>
        <li class="digg-pager-item digg-pager-step"><span class="digg-pager-link is-disabled" aria-disabled="true"><span class="digg-pager-icon" aria-hidden="true">&lsaquo;</span><span class="digg-pager-label">Previous</span></span></li>
        {/if}
        {if $dp_cur|eq( 1 )}
        <li class="digg-pager-item is-end"><span class="digg-pager-link is-current" aria-current="page"><span class="digg-pager-sr">Page </span>1</span></li>
        {else}
        <li class="digg-pager-item is-end"><a class="digg-pager-link" href={concat( $page_uri, $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-sr">Page </span>1</a></li>
        {/if}
        {if $dp_cur|ge( 4 )}<li class="digg-pager-item digg-pager-gap{if $dp_lo|le( 2 )} is-narrow-only{/if}" aria-hidden="true"><span>&hellip;</span></li>{/if}
        {if $dp_hi|ge( $dp_lo )}
        {for $dp_lo to $dp_hi as $dp_p}
        {set $dp_d=cond( $dp_p|gt( $dp_cur ), $dp_p|sub( $dp_cur ), $dp_cur|sub( $dp_p ) )}
        {if $dp_d|eq( 0 )}
        <li class="digg-pager-item"><span class="digg-pager-link is-current" aria-current="page"><span class="digg-pager-sr">Page </span>{$dp_p}</span></li>
        {else}
        <li class="digg-pager-item {if $dp_d|eq( 1 )}is-d1{else}is-d2{/if}"><a class="digg-pager-link" href={concat( $page_uri, $dp_offset_text, $dp_p|dec|mul( $dp_limit ), $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-sr">Page </span>{$dp_p}</a></li>
        {/if}
        {/for}
        {/if}
        {if $dp_cur|le( $dp_last|sub( 3 ) )}<li class="digg-pager-item digg-pager-gap{if $dp_hi|ge( $dp_last|dec )} is-narrow-only{/if}" aria-hidden="true"><span>&hellip;</span></li>{/if}
        {if $dp_cur|eq( $dp_last )}
        <li class="digg-pager-item is-end"><span class="digg-pager-link is-current" aria-current="page"><span class="digg-pager-sr">Page </span>{$dp_last}</span></li>
        {else}
        <li class="digg-pager-item is-end"><a class="digg-pager-link" href={concat( $page_uri, $dp_offset_text, $dp_last|dec|mul( $dp_limit ), $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-sr">Page </span>{$dp_last}</a></li>
        {/if}
        {if $dp_cur|lt( $dp_last )}
        <li class="digg-pager-item digg-pager-step"><a class="digg-pager-link" rel="next" href={concat( $page_uri, $dp_offset_text, $dp_cur|mul( $dp_limit ), $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-label">Next</span><span class="digg-pager-icon" aria-hidden="true">&rsaquo;</span></a></li>
        <li class="digg-pager-item digg-pager-edge"><a class="digg-pager-link" href={concat( $page_uri, $dp_offset_text, $dp_last|dec|mul( $dp_limit ), $dp_params, $dp_suffix )|ezurl}><span class="digg-pager-label">Last</span><span class="digg-pager-icon" aria-hidden="true">&raquo;</span></a></li>
        {else}
        <li class="digg-pager-item digg-pager-step"><span class="digg-pager-link is-disabled" aria-disabled="true"><span class="digg-pager-label">Next</span><span class="digg-pager-icon" aria-hidden="true">&rsaquo;</span></span></li>
        <li class="digg-pager-item digg-pager-edge"><span class="digg-pager-link is-disabled" aria-disabled="true"><span class="digg-pager-label">Last</span><span class="digg-pager-icon" aria-hidden="true">&raquo;</span></span></li>
        {/if}
    </ul>
    <p class="digg-pager-status">Page {$dp_cur} of {$dp_last}{if is_set( $unit )}{if $unit} &middot; {$item_count} {$unit|wash}{/if}{/if}</p>
</nav>
{/if}
{undef $dp_limit $dp_last $dp_offset $dp_cur $dp_suffix $dp_params $dp_offset_text $dp_lo $dp_hi $dp_d $dp_label}

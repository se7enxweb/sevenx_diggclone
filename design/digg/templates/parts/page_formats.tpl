{* The footer's row of this page in other forms (owner request 2026-12-10), as the kernel's layout module draws it:
   /layout/set/<layout>/<the address as asked for, view parameters included> (layout.ini [print], [opml], [outline]).
   ezurl puts the siteaccess's path prefix in front. page_footer.tpl includes it outside pagelayout.tpl's cache-blocks,
   so the address is the one of this request. Same markup as sevenx_themes_media's footer (page_formats.tpl).
   Icons: Bootstrap Icons printer and list-nested (MIT); the OPML icon in one color (images/icons/opml-icon-mono.svg,
   adapted from Ken Rossi's OPML icon, CC BY-SA 3.0; see images/icons/README-opml-icon.txt).
   Styles: stylesheets/digg_theme.css (.footer-formats). *}
{def $ft_here = cond( is_set( $requested_uri_string ), $requested_uri_string|trim( '/' ), '' )}
{* A content page's $requested_uri_string is its address without the view parameters; they are put back from
   $module_result.view_parameters, leaving out the ones the view only fills in by default (offset 0, a date part
   that is false, an empty value), so /fitness/(offset)/10 links /layout/set/print/fitness/(offset)/10. *}
{if and( $ft_here|contains( '/(' )|not, is_set( $module_result ), is_set( $module_result.view_parameters ), is_array( $module_result.view_parameters ) )}
    {foreach $module_result.view_parameters as $ft_vp_name => $ft_vp_value}
        {if or( is_array( $ft_vp_value ), is_object( $ft_vp_value ), $ft_vp_value|eq( false() ), $ft_vp_value|eq( '' ), and( $ft_vp_name|eq( 'offset' ), $ft_vp_value|int|eq( 0 ) ) )}{continue}{/if}
        {set $ft_here = concat( $ft_here, '/(', $ft_vp_name, ')/', $ft_vp_value )}
    {/foreach}
{/if}
<nav class="footer-formats" aria-label="{'This page in other formats'|i18n( 'design/digg/pagelayout' )}">
    <ul>
        <li><a href={concat( '/layout/set/print/', $ft_here )|ezurl} aria-label="{'Print this page'|i18n( 'design/digg/pagelayout' )}" title="{'Print this page'|i18n( 'design/digg/pagelayout' )}" rel="nofollow"><svg class="footer-formats-icon" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M2.5 8a.5.5 0 1 0 0-1 .5.5 0 0 0 0 1"/><path d="M5 1a2 2 0 0 0-2 2v2H2a2 2 0 0 0-2 2v3a2 2 0 0 0 2 2h1v1a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2v-1h1a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-1V3a2 2 0 0 0-2-2zM4 3a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2H4zm1 5a2 2 0 0 0-2 2v1H2a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v-1a2 2 0 0 0-2-2zm7 2v3a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1"/></svg></a></li>
        <li><a href={concat( '/layout/set/opml/', $ft_here )|ezurl} type="text/x-opml" aria-label="{'This page as OPML'|i18n( 'design/digg/pagelayout' )}" title="{'This page as OPML'|i18n( 'design/digg/pagelayout' )}" rel="alternate nofollow"><svg class="footer-formats-icon" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path fill-rule="evenodd" d="M3.4375 0h9.125A3.4375 3.4375 0 0 1 16 3.4375v9.125A3.4375 3.4375 0 0 1 12.5625 16h-9.125A3.4375 3.4375 0 0 1 0 12.5625v-9.125A3.4375 3.4375 0 0 1 3.4375 0ZM3.5 1h9A2.5 2.5 0 0 1 15 3.5v9a2.5 2.5 0 0 1-2.5 2.5h-9A2.5 2.5 0 0 1 1 12.5v-9A2.5 2.5 0 0 1 3.5 1ZM8 2.5a5.5 5.5 0 1 0 0 11a5.5 5.5 0 1 0 0-11ZM8 4a4 4 0 1 0 0 8a4 4 0 1 0 0-8ZM8 6.5a1.5 1.5 0 1 0 0 3a1.5 1.5 0 1 0 0-3Z"/></svg></a></li>
        <li><a href={concat( '/layout/set/outline/', $ft_here )|ezurl} aria-label="{'Outline of this page'|i18n( 'design/digg/pagelayout' )}" title="{'Outline of this page'|i18n( 'design/digg/pagelayout' )}" rel="nofollow"><svg class="footer-formats-icon" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path fill-rule="evenodd" d="M4.5 11.5A.5.5 0 0 1 5 11h10a.5.5 0 0 1 0 1H5a.5.5 0 0 1-.5-.5m-2-4A.5.5 0 0 1 3 7h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m-2-4A.5.5 0 0 1 1 3h10a.5.5 0 0 1 0 1H1a.5.5 0 0 1-.5-.5"/></svg></a></li>
    </ul>
</nav>
{undef $ft_here}

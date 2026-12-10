{* digg.one (design digg_account, digg siteaccess only): a code block of rich text (the "literal" tag), as on the
   developer page /about/rest. It scrolls inside itself, so a long line never makes the page wider than the screen.
   Look: stylesheets/digg_account.css (.digg-code), linked once per page. classification "html": the raw HTML, as the
   standard template does. *}
{if ne( $classification, 'html' )}
{run-once}<link rel="stylesheet" type="text/css" href={'stylesheets/digg_account.css'|ezdesign} />{/run-once}
<pre class="digg-code{if ne( $classification|trim, '' )} {$classification|wash}{/if}" tabindex="0"><code>{$content|wash(xhtml)}</code></pre>
{else}
{$content}
{/if}

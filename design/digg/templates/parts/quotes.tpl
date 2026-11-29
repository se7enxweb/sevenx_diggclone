{*
 * parts/quotes.tpl
 * Displays a randomly selected Slashdot footer fortune quote.
 * Styled to match the Slashdot footer fortune display.
 *}
{* One of 50 cached variants per request: the random quote fetch (a list_count plus a random offset over
   4,000+ quotes, about 23,000 rows examined) runs about 50 times a day instead of on every page. *}
{cache-block keys=array( 'slash-fortune', rand( 0, 49 ) ) expiry=86400}
{def $quote_node_id = ezini( 'SlashdotQuoteSettings', 'QuoteNodeID', 'project.ini' )}
{def $quote_total   = fetch( 'content', 'list_count', hash(
    'parent_node_id', $quote_node_id,
    'class_identifier', 'slash_quote',
    'depth', 1
))}
{if $quote_total|gt( 0 )}
    {def $quote_offset  = rand( 0, $quote_total|sub( 1 ) )}
    {def $quote_results = fetch( 'content', 'list', hash(
        'parent_node_id',   $quote_node_id,
        'class_identifier', 'slash_quote',
        'limit',            1,
        'offset',           $quote_offset,
        'sort_by',          array( array( 'published', false() ) )
    ))}
    {if $quote_results|count()|gt( 0 )}
        {def $quote_node    = $quote_results[0]
             $quote_datamap = $quote_node.object.data_map
             $quote_text    = $quote_datamap.name.content
             $quote_source  = $quote_datamap.source.content
             $quote_wayback = $quote_datamap.wayback.content
             $quote_date    = $quote_datamap.publish_date.data_int}

<aside class="fortune-wrap">
    <p class="fortune-meta">
        <p class="fortune-intro"><u><a href="https://slashdot.org" rel="noopener noreferrer">Slashdot.org</a> Fortune On
        {if $quote_date|gt( 0 )}
        <time datetime="{$quote_date|datetime( 'custom', '%Y-%m-%d' )}">{$quote_date|l10n( 'shortdate' )}</time>
        {/if}
        {if $quote_source|ne( '' )}
        &mdash; <a class="fortune-source" href="{$quote_source|wash}" rel="noopener noreferrer">slashdot.org</a>
        {/if}
        {if $quote_wayback|ne( '' )}
        <a class="fortune-archive" href="{$quote_wayback|wash}" rel="noopener noreferrer" title="View archived snapshot on Wayback Machine">[Archived]</a>
        {/if}
        </u></p>
    </p>
    <div class="fortune-box">
        <span class="fortune-text">{$quote_text|wash}</span>
    </div>

</aside>
<style>
{literal}
/* ── Slashdot-style footer fortune ───────────────────────────────────────── */
.fortune-wrap {
    display: block;
    margin: 0.15em auto 1.25rem;
    max-width: 680px;
    text-align: center;
    font-family: Arial, Helvetica, sans-serif;
}
/* Label row above the bubble */
.fortune-intro {
    margin: 0 0 .3em;
    font-size: .75em;
    color: #888;
    text-transform: none;
}
/* Speech-bubble box — white rounded rect with upward caret, matching Slashdot */
.fortune-box {
    position: relative;
    display: inline-block;
    width: 100%;
    box-sizing: border-box;
    padding: .65em 1.1em;
    background: #fff;
    border: 1px solid #bbb;
    border-radius: 6px;
    box-shadow: 0 2px 6px rgba(0,0,0,.15);
    font-size: .95em;
    color: #111;
    line-height: 1.5;
    text-align: center;
}
/* Upward-pointing caret (speech bubble tail toward the Slashdot nav above) */
.fortune-box::before,
.fortune-box::after {
    content: '';
    position: absolute;
    bottom: 100%;
    left: 2.5em;
    border: solid transparent;
    pointer-events: none;
}
.fortune-box::after {
    border-bottom-color: #fff;
    border-width: 8px;
    margin-left: -8px;
}
.fortune-box::before {
    border-bottom-color: #bbb;
    border-width: 9px;
    margin-left: -9px;
}
/* Meta line (date / source / archive) */
.fortune-meta {
    margin: .45em 0 0 !important;
    padding: 0 !important;
    font-size: .76em;
    color: #999;
    letter-spacing: .01em;
}
.fortune-meta time { margin-right: .2em; }
.fortune-source,
.fortune-archive {
    color: #aaa;
    text-decoration: none;
}
.fortune-source:hover,
.fortune-archive:hover { color: #555; text-decoration: underline; }
.fortune-archive { margin-left: .35em; }

{/literal}
</style>

        {undef $quote_node $quote_datamap $quote_text $quote_source $quote_wayback $quote_date}
    {/if}
    {undef $quote_results $quote_offset}
{/if}
{undef $quote_node_id $quote_total}
{/cache-block}

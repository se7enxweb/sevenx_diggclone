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
{* its styles are in stylesheets/digg_theme.css (moved from an inline <style> here, 2026-12-10) *}

        {undef $quote_node $quote_datamap $quote_text $quote_source $quote_wayback $quote_date}
    {/if}
    {undef $quote_results $quote_offset}
{/if}
{undef $quote_node_id $quote_total}
{/cache-block}

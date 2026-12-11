{* The welcome text above a story list (owner request 2026-12-10), collapsed to its opening words with a "Read more"
   button: the page's short description, its lead (the text up to " where " or the first markup, else its first 80 characters) as
   one line, the full text behind the button. Without JavaScript the full text shows and the lead and button stay
   hidden; javascript/digg_theme_head.js sets html.digg-js before the first paint (no layout shift) and, when the
   visitor opened it before, html.digg-intro-open (localStorage "digg-intro"); javascript/digg_category_cards.js
   wires the button. Styles: stylesheets/digg_theme.css (.digg-intro).
     {include uri='design:parts/digg_intro.tpl' attribute=$node.data_map.short_description id=$node.node_id} *}
{* the rich text's paragraph tags taken out by hand (the kernel has no strip-tags operator); the lead stops before any
   other markup, so it holds plain words *}
{def $intro_plain=$attribute.content.output.output_text|explode( '<p>' )|implode( '' )|explode( '</p>' )|implode( ' ' )|trim
     $intro_lead=''}
{set $intro_lead=$intro_plain|explode( ' where ' ).0|explode( '<' ).0|trim}
{if or( $intro_lead|eq( $intro_plain ), $intro_lead|count_chars|gt( 120 ) )}
    {set $intro_lead=$intro_plain|explode( '<' ).0|shorten( 80, '' )}
{/if}
<div class="attribute-short digg-intro" data-digg-intro>
    <p class="digg-intro-lead">{$intro_lead|wash}&hellip;</p>
    <div class="digg-intro-text" id="digg-intro-{$id}">
        {attribute_view_gui attribute=$attribute}
    </div>
    <button type="button" class="digg-intro-toggle" aria-expanded="false" aria-controls="digg-intro-{$id}" data-digg-intro-toggle><span class="digg-intro-more">Read more</span><span class="digg-intro-less">Show less</span></button>
</div>
{undef $intro_plain $intro_lead}

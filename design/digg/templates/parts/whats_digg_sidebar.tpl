{* What's Digg box above the page content: the short introduction and the green link to the upcoming stories (Click
   "digg it" on stories to upvote!). Shared by pagelayout.tpl (category pages such as /tools/top-stories),
   content/search.tpl and digg/overview.tpl (/spy/overview), so those pages carry the same layout.
   The whole bar "What's Digg?" is one button (owner request 2026-12-10, in place of the small "x"): with JavaScript the
   box starts collapsed, or open when this visitor opened it before (localStorage "digg-whats";
   javascript/digg_theme_head.js sets html.digg-js and html.digg-whats-open before the first paint, so nothing moves),
   and javascript/digg_category_cards.js wires the button. Without JavaScript the text shows and the button does
   nothing. Styles: stylesheets/digg_theme.css (.digg-whats). *}
          <div id="whats-digg-sidebar"><div class="note-temp digg-whats" data-digg-whats>
            <div class="note-temp-header">
            <button type="button" class="note-temp-toggle digg-whats-toggle" aria-expanded="true" aria-controls="digg-whats-copy" data-digg-whats-toggle><span class="digg-whats-title">{ezini( 'BrandSettings', 'WhatsTitle', 'diggbrand.ini' )|wash}</span><span class="digg-whats-icon" aria-hidden="true"></span></button>
            </div>

            <p class="note-temp-copy" id="digg-whats-copy">
            {ezini( 'BrandSettings', 'Name', 'diggbrand.ini' )|wash} is a community news site. Members submit stories and digg the ones they like, so the community, not an editor, decides what rises to the top. <a href={'/about'|ezurl}>Learn more</a>.</p>
            </div>
            <ul class="main-menu dull"><li id="main-digg"><a href={'/all/upcoming'|ezurl}>Click "digg it" on stories to upvote! <img src={"digg/digger.png"|ezimage()} alt="" width="40" height="40"></a></li>
            </ul></div>

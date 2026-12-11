
  <!-- Header area: START -->
  <header id="headerMain" class="header-main">
    {* include uri='design:menu/topbar.tpl' *}
    <nav class="navbar-main">
        <div class="container">
            <a href={"/"|ezurl} title="{ezini('SiteSettings','SiteName')}" class="navbar-brand">
                {* digg-transparent.webp: the logo with a transparent background (2026-12-10), the same on white and
                   readable on the dark header; digg.webp (white background) is kept for other uses. The file is
                   1508 x 622, sharp at 2x and 3x at every size the header draws it (stylesheets/digg_theme.css,
                   --digg-logo-w: "[Sigma]" reads at 12px and more); width and height keep its place before it loads. *}
                {* The logo comes from diggbrand.ini [BrandSettings] (1.1.15): LogoType=image draws LogoImage (default
                   digg.one's logo), LogoType=wordmark draws the neutral diggClone wordmark (parts/digg_wordmark.tpl). *}
                {if ezini( 'BrandSettings', 'LogoType', 'diggbrand.ini' )|eq( 'wordmark' )}
                {include uri='design:parts/digg_wordmark.tpl'}
                {else}
                {def $dg_logo = ezini( 'BrandSettings', 'LogoImage', 'diggbrand.ini' )}
                <img class="digg-logo" src={$dg_logo|ezimage()} srcset="{$dg_logo|ezimage( 'no' )} {ezini( 'BrandSettings', 'LogoImageWidth', 'diggbrand.ini' )}w" sizes="(min-width: 1024px) 17rem, 12.5rem" alt="{ezini( 'BrandSettings', 'LogoAlt', 'diggbrand.ini' )|wash}" width="{ezini( 'BrandSettings', 'LogoImageWidth', 'diggbrand.ini' )}" height="{ezini( 'BrandSettings', 'LogoImageHeight', 'diggbrand.ini' )}" decoding="async" fetchpriority="high" />
                {undef $dg_logo}
                {/if}
                {*
                {if $pagedesign.data_map.image.content.is_valid|not()}
                    {ezini('SiteSettings','SiteName')}
                {else}
                    <img src={$pagedesign.data_map.image.content[original].full_path|ezroot} alt="{$pagedesign.data_map.image.content[logo].text}" width="{$pagedesign.data_map.image.content[original].width}" height="{$pagedesign.data_map.image.content[original].height}" />
                {/if}
                *}
            </a>
            {* The header's controls at the right end (2026-12-10): the light or dark mode switch on every page (owner
               request 2026-12-09; javascript/digg_theme_head.js applies the choice before the page is drawn and wires
               the button) and, on phones and tablets, the menu button right next to it, both 44px targets
               (stylesheets/digg_theme.css). *}
            <div class="digg-header-actions">
                <button type="button" id="digg-theme-toggle" class="digg-theme-toggle" aria-label="Dark mode" aria-pressed="false"
                        title="Switch to dark mode" data-title-light="Switch to dark mode" data-title-dark="Switch to light mode">
                    <svg class="digg-theme-icon digg-theme-icon--sun" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><circle cx="12" cy="12" r="4.5" /><path d="M12 2v2.5M12 19.5V22M2 12h2.5M19.5 12H22M4.9 4.9l1.8 1.8M17.3 17.3l1.8 1.8M4.9 19.1l1.8-1.8M17.3 6.7l1.8-1.8" /></svg>
                    <svg class="digg-theme-icon digg-theme-icon--moon" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M20.5 14.5A8.5 8.5 0 0 1 9.5 3.5a8.5 8.5 0 1 0 11 11z" /></svg>
                </button>
                <button type="button" class="navbar-toggle" data-collapse-menu="#navbarCollapse" aria-label="Menu">
                    <span></span>
                    <span></span>
                    <span></span>
                </button>
            </div>
            <span id="digg-theme-status" class="digg-theme-sr" role="status" aria-live="polite"></span>
            <div id="navbarCollapse" class="navbar-collapse">
                {* include uri='design:menu/multi-dropdown.tpl' *}
                {include uri='design:menu/dropdown.tpl'}
            </div>
{*            <a href="/shop/cart"><i class="fa-solid fa-cart-shopping fa-2xl"></i></a>
*}
    </nav>
  </header>
  <!-- Header area: END -->

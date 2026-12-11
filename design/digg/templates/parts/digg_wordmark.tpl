{* The neutral wordmark of a site on the digg design (sevenx_diggclone 1.1.15), drawn in place of the logo image when
   diggbrand.ini [BrandSettings] LogoType=wordmark: a rounded mark in the accent colour with the digg arrow, then
   WordmarkText in the heading colour. Colours come from the theme tokens, so it reads in light and dark mode
   (stylesheets/digg_theme.css, .digg-wordmark). The same mark as a file: images/diggclone-wordmark.svg. *}
<span class="digg-wordmark">
    <svg class="digg-wordmark-mark" viewBox="0 0 64 64" aria-hidden="true" focusable="false"><rect width="64" height="64" rx="15" /><path d="M32 12 51 35H40V52H24V35H13Z" /></svg>
    <span class="digg-wordmark-text">{ezini( 'BrandSettings', 'WordmarkText', 'diggbrand.ini' )|wash}</span>
</span>

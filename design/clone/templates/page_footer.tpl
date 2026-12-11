{* Design clone (sevenx_diggclone 1.1.12): the footer of the diggClone project portal, clone.digg.one.
   The design clone is a small design on top of the design digg: a siteaccess lists it first
   (SiteDesign=clone, AdditionalSiteDesignList digg, digg_account, ...) and keeps digg.one's header, look and light and
   dark mode, while this design changes only what the portal needs. Copy it to start a design of your own. *}
{def $startyear=2023}
<footer class="footer-main clone-footer">
    <div class="container">
      <div id="footer">
        <ul>
        <li><a href={"/"|ezurl}>diggClone</a></li>
        <li><a href="https://digg.one">digg.one</a></li>
        <li><a href="https://demo.digg.one">demo</a></li>
        <li><a href="https://github.com/se7enxweb/clone.digg.one">GitHub</a></li>
        <li><a href="https://packagist.org/packages/se7enxweb/clone.digg.one">Packagist</a></li>
        <li><a href="https://digg.one/about">about digg.one</a></li>
        <li><span class="copyright">© {$startyear} - {currentdate()|datetime( 'custom', '%Y' )} 7x - diggClone is free software under the GNU GPL v2 or later</span></li>
        </ul>
      </div>
      <div class="poweredby-text">
        diggClone, the engine behind <a href="https://digg.one/">digg.one</a>. Powered by <a href="https://exponential.earth" title="Exponential CMS Open Source Web Content Management">Exponential</a>
      </div>
    </div>
</footer>
{undef $startyear}

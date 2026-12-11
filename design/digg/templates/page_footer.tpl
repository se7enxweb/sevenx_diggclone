{def $startyear=2023}

<footer class="footer-main">
    {include uri="design:parts/quotes.tpl"}

    <div class="container">
      <div id="footer">
        <ul>
        <li><a href="/">home</a></li>
        <li><a href="/about">about digg</a></li>
        <li><a href="/all/upcoming">New Stories on Digg</a></li>
        {def $sx_can_submit = and( is_set( $current_node ), $current_node.node_id|ne( 687 ), $current_node.node_id|ne( 707 ), $current_node.class_identifier|eq( 'category' ), $current_node.depth|gt( 2 ) )}<li><a{if $sx_can_submit} onclick="var b=document.getElementById('btn-submit'); if (b) {ldelim} b.click(); return false; {rdelim}"{/if} href="https://digg.one/c#select-a-category-first">submit a link</a>{undef $sx_can_submit}
        </li>
        <li><a href="/contact">contact us</a></li>
        <li><span class="copyright">© {$startyear} - {currentdate()|datetime( 'custom', '%Y' )} digg.one - all rights reserved</span></li>
        </ul>
      </div>
      {include uri='design:parts/page_formats.tpl'}
    
      <div class="poweredby-text">
        Digg [Sigma] Powered by <a href="https://clone.digg.one" title="diggClone, the free and open source software behind digg.one">diggClone</a> and <a href="https://exponential.earth" title="Exponential CMS Open Source Web Content Management">Exponential</a>
      </div>
    </div>
</footer>

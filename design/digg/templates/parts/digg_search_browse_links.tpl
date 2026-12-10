{* Places to browse from the search page when there is nothing to list (empty search, no matches). content/search.tpl *}
<ul class="digg-widget-links">
    <li><a href={'/tools/top-stories'|ezurl}>{'top stories'|i18n('design/digg/content/search')}</a></li>
    <li><a href={'/all/upcoming'|ezurl}>{'upcoming stories'|i18n('design/digg/content/search')}</a></li>
    <li><a href={'/c'|ezurl}>{'all categories'|i18n('design/digg/content/search')}</a></li>
    <li><a href={'/spy'|ezurl}>{'digg spy'|i18n('design/digg/content/search')}</a></li>
    <li><a href={'/content/advancedsearch'|ezurl}>{'advanced search'|i18n('design/digg/content/search')}</a></li>
</ul>

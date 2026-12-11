{* The header menu's "c" entry as a mega menu (owner request 2026-12-10), included by menu/dropdown.tpl for the
   categories folder (node 687) in place of its seven-item drop-down. Every category from the same source as /c
   (fetch( 'diggstats', 'category_cards' ): the shared figures, no query of its own; the categories have no
   sub-categories in the tree, so each shows its story count), in columns, and "All categories" to /c.
   The toggle is a button with aria-expanded and aria-controls: main.js opens and closes the drop-down (.active, hover
   from 900px as an extra), javascript/digg_category_cards.js keeps aria-expanded in step, closes it with Escape and
   puts the focus back on the button. Phones: the panel opens as an accordion in the menu.
   Styles: stylesheets/digg_theme.css (.digg-mega). *}
{* The item may be another one than the categories folder (menu.ini [TopMenuSettings] MegaMenuNodeID): its own link
   stays its own (a split button: the link goes to its page, the button opens the panel), "All categories" goes to the
   categories folder ($categories_node_id, from diggstats.ini [CategoryCards] RootNodeID). *}
{def $mega_cards=fetch( 'diggstats', 'category_cards' )
     $mega_all=cond( first_set( $categories_node_id, 0 )|gt( 0 ), fetch( 'content', 'node', hash( 'node_id', $categories_node_id ) ), false() )}
<li class="dropdown digg-mega" id="node_id_{$item.node_id}">
    <div class="dropdown-button">
        <a href={$item.url_alias|ezurl} class="dropdown-link dropdown-folder">{$item.name|wash()}</a>
        <button type="button" class="dropdown-toggle" aria-expanded="false" aria-controls="digg-mega-categories" aria-label="Categories: show all {$mega_cards|count}" data-digg-mega-toggle></button>
    </div>
    <div class="dropdown-menu digg-mega-panel" id="digg-mega-categories" data-digg-mega-panel>
        <div>
            <div class="digg-mega-inner">
                <p class="digg-mega-head"><span class="digg-mega-title">{$mega_cards|count} categories</span> <a class="digg-mega-all" href={cond( is_object( $mega_all ), $mega_all.url_alias, $item.url_alias )|ezurl}>All categories <span aria-hidden="true">&rarr;</span></a></p>
                <ul class="digg-mega-list">
                {foreach $mega_cards as $mega_card}
                    <li><a href={$mega_card.url|ezurl}{if $mega_card.description} title="{$mega_card.description|shorten( 120 )|wash}"{/if}>{$mega_card.name|wash}</a>{if $mega_card.stories|gt( 0 )} <span class="digg-mega-count">{$mega_card.stories}<span class="digg-widget-sr"> stor{if $mega_card.stories|eq( 1 )}y{else}ies{/if}</span></span>{/if}</li>
                {/foreach}
                </ul>
            </div>
        </div>
    </div>
</li>
{undef $mega_cards $mega_all}

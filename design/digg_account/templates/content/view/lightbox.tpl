{* digg.one (design digg_account, digg siteaccess only): an image object embedded in rich text with custom:lightbox="1"
   (included by ezxmltags/embed.tpl of this design),
   e.g. the screenshots of the developer page /about/rest. The picture links to the original size; with JavaScript
   (javascript/digg_lightbox.js) it opens in a lightbox, without it the link opens the image. The caption is the
   object's name. Look: stylesheets/digg_lightbox.css. Any other kind of object is shown as a normal embed. *}
{if and( $object.data_map.image, $object.data_map.image.has_content )}
{def $image = $object.data_map.image.content
     $shown = cond( $image['large'], $image['large'], $image['original'] )}
<figure class="digg-shot">
<a href={$image['original'].url|ezroot} data-digg-lightbox="1" data-digg-lightbox-caption="{$object.name|wash}"><img src={$shown.url|ezroot} width="{$shown.width}" height="{$shown.height}" alt="{$object.name|wash}" loading="lazy" decoding="async" /></a>
<figcaption>{$object.name|wash}</figcaption>
</figure>
{undef $image $shown}
{else}
{content_view_gui view='embed' content_object=$object}
{/if}

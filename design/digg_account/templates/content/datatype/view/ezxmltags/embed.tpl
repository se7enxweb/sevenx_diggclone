{* digg.one (design digg_account, digg siteaccess only): an object embedded in rich text. An image embedded with the
   custom attribute lightbox="1" (the screenshots of /about/rest) is drawn by content/view/lightbox.tpl: the picture
   links to its original size and opens in the lightbox. Every other embed is the standard design's markup. *}
{if and( is_set( $object_parameters.lightbox ), $object_parameters.lightbox, $object.data_map.image, $object.data_map.image.has_content )}
{include uri='design:content/view/lightbox.tpl' object=$object}
{else}
<div class="{if $object_parameters.align}object-{$object_parameters.align|wash}{/if}{if ne($classification|trim,'')} {$classification|wash}{/if}"{if is_set($object_parameters.id)} id="{$object_parameters.id|wash}"{/if}>
{content_view_gui view=$view link_parameters=$link_parameters object_parameters=$object_parameters content_object=$object classification=$classification}
</div>
{/if}

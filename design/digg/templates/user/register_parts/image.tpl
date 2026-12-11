{* The picture field of the sign-up form (user/register.tpl), in this order: the file field first (a drop zone
   around a real <input type="file">), then, only when the field already holds an image (a form sent back with an
   error after a picture was chosen), its preview and the "Remove image" button, then the alternative text.
   With no image there is no preview, no "There is no image file" line and no remove button.
   javascript/digg_register.js shows the chosen file as a live preview in .digg-register-preview (hidden until then).
   Params: attribute (ezimage), errors (hash 'a<attribute id>' => message). Field names are the ezimage datatype's. *}
{def $img_id = concat( 'digg-register-', $attribute.id )
     $img_has = $attribute.content.original.is_valid
     $img_error = cond( is_set( $errors[concat( 'a', $attribute.id )] ), $errors[concat( 'a', $attribute.id )], false() )
     $img_max = $attribute.contentclass_attribute.data_int1
     $img_alt_required = $attribute.contentclass_attribute.data_int2|eq( 1 )}
<input type="hidden" name="ContentObjectAttribute_id[]" value="{$attribute.id}" />
<div class="digg-register-image" id="digg-register-field-{$attribute.id}">
    {if $img_max|gt( 0 )}<input type="hidden" name="MAX_FILE_SIZE" value="{$img_max|mul( 1024, 1024 )}" />{/if}
    <div class="digg-register-drop" data-digg-drop="{$img_id}_file">
        <label class="digg-register-drop-label" for="{$img_id}_file">
            <span class="digg-register-drop-title">{if $img_has}{'Choose another picture'|i18n( 'design/digg/user/register' )}{else}{'Choose a picture'|i18n( 'design/digg/user/register' )}{/if}{if $attribute.is_required} <span class="digg-register-req" aria-hidden="true">*</span>{else} <span class="digg-register-optional">({'optional'|i18n( 'design/digg/user/register' )})</span>{/if}</span>
            <span class="digg-register-drop-text" id="{$img_id}_file_help">{'or drop it here. JPEG, PNG, WebP or GIF'|i18n( 'design/digg/user/register' )}{if $img_max|gt( 0 )}, {'at most %size MB'|i18n( 'design/digg/user/register',, hash( '%size', $img_max ) )}{/if}.</span>
        </label>
        <input id="{$img_id}_file" class="digg-register-file" type="file" name="ContentObjectAttribute_data_imagename_{$attribute.id}" accept="image/jpeg,image/png,image/webp,image/gif"
               aria-describedby="{$img_id}_file_help{if $img_error} {$img_id}_error{/if}"{if $img_error} aria-invalid="true"{/if}{if $img_max|gt( 0 )} data-digg-max-bytes="{$img_max|mul( 1024, 1024 )}"{/if} />
        <div class="digg-register-preview" id="{$img_id}_preview" hidden="hidden">
            <img class="digg-register-preview-img" alt="" />
            <p class="digg-register-preview-name" aria-live="polite"></p>
            <button type="button" class="digg-register-linkbutton" data-digg-clear="{$img_id}_file">{'Clear'|i18n( 'design/digg/user/register' )}</button>
        </div>
    </div>
    {if $img_has}
    <div class="digg-register-current">
        <div class="digg-register-current-img">{attribute_view_gui attribute=$attribute image_class='small'}</div>
        <div class="digg-register-current-text">
            <p>{$attribute.content.original.original_filename|wash}</p>
            <input class="button digg-register-secondary" type="submit" name="CustomActionButton[{$attribute.id}_delete_image]" value="{'Remove image'|i18n( 'design/standard/content/datatype' )}" formnovalidate="formnovalidate" />
        </div>
    </div>
    {/if}
    {if $img_error}<p class="digg-register-error" id="{$img_id}_error">{$img_error|wash}</p>{/if}
    <div class="digg-register-field">
        <label for="{$img_id}_alttext">{'Describe your picture'|i18n( 'design/digg/user/register' )}{if $img_alt_required} <span class="digg-register-req" aria-hidden="true">*</span>{else} <span class="digg-register-optional">({'optional'|i18n( 'design/digg/user/register' )})</span>{/if}</label>
        <input id="{$img_id}_alttext" class="digg-register-input" type="text" name="ContentObjectAttribute_data_imagealttext_{$attribute.id}" maxlength="255" value="{$attribute.content.alternative_text|wash}"{if $img_alt_required} aria-required="true"{/if} aria-describedby="{$img_id}_alttext_help" />
        <p class="digg-register-hint" id="{$img_id}_alttext_help">{'Read aloud by screen readers in place of the picture.'|i18n( 'design/digg/user/register' )}</p>
    </div>
</div>
{undef $img_id $img_has $img_error $img_max $img_alt_required}

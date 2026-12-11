{* One profile field of the sign-up form (user/register.tpl): a text line (ezstring) or a text block (eztext)
   with its label, required marker, help (the class attribute's description), autocomplete hint and server error;
   any other datatype through its own edit template under the same label.
   Params: attribute, errors (hash 'a<attribute id>' => message). *}
{def $f_id = concat( 'digg-register-', $attribute.id )
     $f_ident = $attribute.contentclass_attribute_identifier
     $f_error = cond( is_set( $errors[concat( 'a', $attribute.id )] ), $errors[concat( 'a', $attribute.id )], false() )
     $f_help = $attribute.contentclass_attribute.description
     $f_auto = hash( 'first_name', 'given-name', 'last_name', 'family-name', 'nickname', 'nickname', 'city', 'address-level2',
                     'country', 'country-name', 'phone', 'tel', 'website', 'url', 'birthday', 'bday' )
     $f_describe = array()}
{if $f_help|ne( '' )}{set $f_describe = $f_describe|append( concat( $f_id, '_help' ) )}{/if}
{if $f_error}{set $f_describe = $f_describe|append( concat( $f_id, '_error' ) )}{/if}
<input type="hidden" name="ContentObjectAttribute_id[]" value="{$attribute.id}" />
<div class="digg-register-field{if $attribute.data_type_string|ne( 'ezstring' )} digg-register-field--wide{/if}" id="digg-register-field-{$attribute.id}">
{switch match=$attribute.data_type_string}
{case match='ezstring'}
    <label for="{$f_id}">{$attribute.contentclass_attribute.name|wash}{if $attribute.is_required} <span class="digg-register-req" aria-hidden="true">*</span>{/if}</label>
    <input id="{$f_id}" class="digg-register-input" type="text" name="ContentObjectAttribute_ezstring_data_text_{$attribute.id}" value="{$attribute.data_text|wash}"
           {if $attribute.contentclass_attribute.data_int1|gt( 0 )}maxlength="{$attribute.contentclass_attribute.data_int1}" {/if}{if is_set( $f_auto[$f_ident] )}autocomplete="{$f_auto[$f_ident]}" {/if}{if $attribute.is_required}required="required" aria-required="true" {/if}{if $f_describe|count}aria-describedby="{$f_describe|implode( ' ' )}" {/if}{if $f_error}aria-invalid="true" {/if}/>
{/case}
{case match='eztext'}
    <label for="{$f_id}">{$attribute.contentclass_attribute.name|wash}{if $attribute.is_required} <span class="digg-register-req" aria-hidden="true">*</span>{else} <span class="digg-register-optional">({'optional'|i18n( 'design/digg/user/register' )})</span>{/if}</label>
    <textarea id="{$f_id}" class="digg-register-input digg-register-textarea" name="ContentObjectAttribute_data_text_{$attribute.id}" rows="4"
              {if $attribute.is_required}required="required" aria-required="true" {/if}{if $f_describe|count}aria-describedby="{$f_describe|implode( ' ' )}" {/if}{if $f_error}aria-invalid="true" {/if}>{$attribute.content|wash}</textarea>
{/case}
{case}
    <p class="digg-register-label">{$attribute.contentclass_attribute.name|wash}{if $attribute.is_required} <span class="digg-register-req" aria-hidden="true">*</span>{/if}</p>
    {attribute_edit_gui attribute=$attribute}
{/case}
{/switch}
{if $f_help|ne( '' )}<p class="digg-register-hint" id="{$f_id}_help">{$f_help|wash}</p>{/if}
{if $f_error}<p class="digg-register-error" id="{$f_id}_error">{$f_error|wash}</p>{/if}
</div>
{undef $f_id $f_ident $f_error $f_help $f_auto $f_describe}

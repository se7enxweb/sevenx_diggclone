{* A yes/no field (ezboolean) of the sign-up form (user/register.tpl) as a switch: a real checkbox with
   role="switch", styled by stylesheets/digg_register.css, so it works without JavaScript and reads as on/off.
   Nothing is switched on for the person: the box is off on a new form, and after a form sent back with an error
   it shows what the person sent. The field name is the ezboolean datatype's (an unticked box sends nothing).
   Params: attribute (ezboolean), errors (hash 'a<attribute id>' => message), description (optional text under it), title (optional label in place of the class attribute's name). *}
{def $t_id = concat( 'digg-register-', $attribute.id )
     $t_name = concat( 'ContentObjectAttribute_data_boolean_', $attribute.id )
     $t_on = and( ezhttp_hasvariable( 'PublishButton', 'post' ), ezhttp_hasvariable( $t_name, 'post' ) )
     $t_error = cond( is_set( $errors[concat( 'a', $attribute.id )] ), $errors[concat( 'a', $attribute.id )], false() )
     $t_help = first_set( $description, $attribute.contentclass_attribute.description )
     $t_title = first_set( $title, $attribute.contentclass_attribute.name )}
<input type="hidden" name="ContentObjectAttribute_id[]" value="{$attribute.id}" />
<div class="digg-register-toggle" id="digg-register-field-{$attribute.id}">
    <input id="{$t_id}" class="digg-register-switch" type="checkbox" role="switch" name="{$t_name}" value=""{if $t_on} checked="checked"{/if}{if $t_help|ne( '' )} aria-describedby="{$t_id}_help"{/if}{if $attribute.is_required} required="required" aria-required="true"{/if} />
    <label for="{$t_id}">
        <span class="digg-register-toggle-name">{$t_title|wash}{if $attribute.is_required} <span class="digg-register-req" aria-hidden="true">*</span>{/if}</span>
        {if $t_help|ne( '' )}<span class="digg-register-toggle-text" id="{$t_id}_help">{$t_help|wash}</span>{/if}
    </label>
    {if $t_error}<p class="digg-register-error">{$t_error|wash}</p>{/if}
</div>
{undef $t_id $t_name $t_on $t_error $t_help $t_title}

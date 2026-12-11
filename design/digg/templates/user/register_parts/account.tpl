{* The account fields of the sign-up form (user/register.tpl): username, e-mail (and its confirmation when
   [UserSettings] RequireConfirmEmail=true), password and its confirmation, in a two-column grid.
   Params: attribute (ezuser), errors (hash 'a<attribute id>' => message), min_password ([UserSettings] MinPasswordLength).
   The server's message for the account stands under the account fields; the field names are the ezuser datatype's. *}
{def $acc_id = concat( 'digg-register-', $attribute.id )
     $acc_name = concat( 'ContentObjectAttribute_data_user_' )
     $acc_error = cond( is_set( $errors[concat( 'a', $attribute.id )] ), $errors[concat( 'a', $attribute.id )], false() )
     $acc_confirm_email = ezini( 'UserSettings', 'RequireConfirmEmail' )|eq( 'true' )}
<input type="hidden" name="ContentObjectAttribute_id[]" value="{$attribute.id}" />
<div class="digg-register-fields" id="digg-register-field-{$attribute.id}">

<div class="digg-register-field">
    <label for="{$acc_id}_login">{'Username'|i18n( 'design/standard/content/datatype' )} <span class="digg-register-req" aria-hidden="true">*</span></label>
    <input id="{$acc_id}_login" class="digg-register-input" type="text" name="{$acc_name}login_{$attribute.id}" maxlength="124" value="{$attribute.content.login|wash}"
           required="required" aria-required="true" autocomplete="username" autocapitalize="none" spellcheck="false"
           aria-describedby="{$acc_id}_login_help{if $acc_error} {$acc_id}_error{/if}"{if $acc_error} aria-invalid="true"{/if} />
    <p class="digg-register-hint" id="{$acc_id}_login_help">{'Shown on your profile. Letters, numbers, dots, dashes and underscores.'|i18n( 'design/digg/user/register' )}</p>
</div>

<div class="digg-register-field">
    <label for="{$acc_id}_email">{'E-mail'|i18n( 'design/digg/user/register' )} <span class="digg-register-req" aria-hidden="true">*</span></label>
    <input id="{$acc_id}_email" class="digg-register-input" type="email" name="{$acc_name}email_{$attribute.id}" value="{$attribute.content.email|wash}"
           required="required" aria-required="true" autocomplete="email" autocapitalize="none" spellcheck="false" inputmode="email"
           aria-describedby="{$acc_id}_email_help{if $acc_error} {$acc_id}_error{/if}"{if $acc_error} aria-invalid="true"{/if} />
    <p class="digg-register-hint" id="{$acc_id}_email_help">{'Never shown to others.'|i18n( 'design/digg/user/register' )}</p>
</div>

{if $acc_confirm_email}
<div class="digg-register-field">
    <label for="{$acc_id}_email_confirm">{'Confirm e-mail'|i18n( 'design/digg/user/register' )} <span class="digg-register-req" aria-hidden="true">*</span></label>
    <input id="{$acc_id}_email_confirm" class="digg-register-input" type="email" name="{$acc_name}email_confirm_{$attribute.id}"
           value="{cond( ezhttp_hasvariable( concat( $acc_name, 'email_confirm_', $attribute.id ), 'post' ), ezhttp( concat( $acc_name, 'email_confirm_', $attribute.id ), 'post' ), $attribute.content.email )|wash}"
           required="required" aria-required="true" autocomplete="email" autocapitalize="none" spellcheck="false" inputmode="email" data-digg-match="{$acc_id}_email" />
</div>
{/if}

<div class="digg-register-field">
    <label for="{$acc_id}_password">{'Password'|i18n( 'design/standard/content/datatype' )} <span class="digg-register-req" aria-hidden="true">*</span></label>
    <input id="{$acc_id}_password" class="digg-register-input" type="password" name="{$acc_name}password_{$attribute.id}" value="{$attribute.content.original_password|wash}"
           required="required" aria-required="true" autocomplete="new-password" minlength="{$min_password|wash}"
           aria-describedby="{$acc_id}_password_help{if $acc_error} {$acc_id}_error{/if}"{if $acc_error} aria-invalid="true"{/if} />
    <p class="digg-register-hint" id="{$acc_id}_password_help">{'At least %count characters.'|i18n( 'design/digg/user/register',, hash( '%count', $min_password ) )}</p>
</div>

<div class="digg-register-field">
    <label for="{$acc_id}_password_confirm">{'Confirm password'|i18n( 'design/standard/content/datatype' )} <span class="digg-register-req" aria-hidden="true">*</span></label>
    <input id="{$acc_id}_password_confirm" class="digg-register-input" type="password" name="{$acc_name}password_confirm_{$attribute.id}" value="{$attribute.content.original_password_confirm|wash}"
           required="required" aria-required="true" autocomplete="new-password" data-digg-match="{$acc_id}_password"{if $acc_error} aria-invalid="true" aria-describedby="{$acc_id}_error"{/if} />
</div>

{if $acc_error}
<p class="digg-register-error digg-register-field--wide" id="{$acc_id}_error">{$acc_error|wash}</p>
{/if}
</div>
{undef $acc_id $acc_name $acc_error $acc_confirm_email}

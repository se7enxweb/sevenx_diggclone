{* digg.one sign-up form (user/register; owner request 2026-12-10).

   The fields of the user class in groups: account (ezuser), profile (text fields), picture (ezimage), e-mail
   (ezboolean fields and the optional e-mail kinds of the kernel's e-mail preferences) and the check (recaptcha);
   anything else goes to the profile group through its own edit template. Two columns from 900px, one below.
   A field's server error stands under that field (aria-invalid, aria-describedby) and in the summary at the top,
   which links to it. The look is in stylesheets/digg_register.css and the behaviour in javascript/digg_register.js,
   both linked here only, so no other page loads them; the form works without JavaScript.
   Parts: user/register_parts/*.tpl *}
{def $reg_errors = hash()
     $reg_groups = hash( 'account', array(), 'profile', array(), 'image', array(), 'mail', array(), 'check', array() )
     $reg_group = ''
     $reg_ezuser = ezini( 'UserSettings', 'MinPasswordLength' )}
{if and( is_set( $validation ), $validation.processed )}
    {foreach $validation.attributes as $reg_invalid}
        {set $reg_errors = $reg_errors|merge( hash( concat( 'a', $reg_invalid.id ), $reg_invalid.description ) )}
    {/foreach}
{/if}
<link rel="stylesheet" type="text/css" href={'stylesheets/digg_register.css'|ezdesign} />
<div class="digg-widgets digg-register">

<form class="digg-register-form" enctype="multipart/form-data" action={'/user/register/'|ezurl} method="post" name="Signup" novalidate="novalidate"
      data-text-required-named="{'Please fill in %name.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-this-field="{'this field'|i18n( 'design/digg/user/register' )|wash}"
      data-text-required="{'Please switch this on to go on.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-email="{'Enter an e-mail address like name@example.com.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-short="{'Use at least %count characters.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-password-match="{'The passwords do not match.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-email-match="{'The e-mail addresses do not match.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-show="{'Show'|i18n( 'design/digg/user/register' )|wash}"
      data-text-hide="{'Hide'|i18n( 'design/digg/user/register' )|wash}"
      data-text-show-password="{'Show password'|i18n( 'design/digg/user/register' )|wash}"
      data-text-strength="{'Password strength: %level'|i18n( 'design/digg/user/register' )|wash}"
      data-text-strength-1="{'weak'|i18n( 'design/digg/user/register' )|wash}"
      data-text-strength-2="{'fair'|i18n( 'design/digg/user/register' )|wash}"
      data-text-strength-3="{'good'|i18n( 'design/digg/user/register' )|wash}"
      data-text-strength-4="{'strong'|i18n( 'design/digg/user/register' )|wash}"
      data-text-image-type="{'Choose a JPEG, PNG, WebP or GIF picture.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-image-size="{'This picture is too large; choose one of at most %size MB.'|i18n( 'design/digg/user/register' )|wash}"
      data-text-preview-alt="{'Preview of the picture you chose'|i18n( 'design/digg/user/register' )|wash}">

<header class="digg-register-head">
    <h1>{'Join digg'|i18n( 'design/digg/user/register' )}</h1>
    <p class="digg-register-lead">{'Create your free account to submit stories, digg what you like and join the discussion.'|i18n( 'design/digg/user/register' )}</p>
    <p class="digg-register-legend-note"><span class="digg-register-req" aria-hidden="true">*</span> {'Required field'|i18n( 'design/digg/user/register' )}</p>
</header>

{if and( is_set( $checkErrNodeId ), $checkErrNodeId )}
    <div class="digg-register-alert" role="alert">
        <p>{$errMsg|wash}</p>
    </div>
{/if}

{if and( is_set( $validation ), $validation.processed, $validation.attributes|count|gt( 0 ) )}
    <div class="digg-register-alert" role="alert" tabindex="-1" id="digg-register-errors">
        <h2>{'Please check these fields'|i18n( 'design/digg/user/register' )}</h2>
        <ul>
        {foreach $validation.attributes as $reg_invalid}
            <li><a href="#digg-register-field-{$reg_invalid.id}">{$reg_invalid.name|wash}</a>: {$reg_invalid.description|wash}</li>
        {/foreach}
        </ul>
    </div>
{/if}

{if and( is_set( $content_attributes ), $content_attributes, count( $content_attributes )|gt( 0 ) )}
    {* sort the fields into their groups; the meta category (editorial settings) is not shown on a sign-up form *}
    {foreach $content_attributes as $reg_attribute}
        {if $reg_attribute.contentclass_attribute.category|eq( 'meta' )}{continue}{/if}
        {switch match=$reg_attribute.data_type_string}
            {case match='ezuser'}{set $reg_group = 'account'}{/case}
            {case match='ezimage'}{set $reg_group = 'image'}{/case}
            {case match='ezboolean'}{set $reg_group = 'mail'}{/case}
            {case in=array( 'recaptcha', 'hcaptcha', 'ezcaptcha' )}{set $reg_group = 'check'}{/case}
            {case}{set $reg_group = 'profile'}{/case}
        {/switch}
        {set $reg_groups = $reg_groups|merge( hash( $reg_group, $reg_groups[$reg_group]|append( $reg_attribute ) ) )}
    {/foreach}

    <div class="digg-register-grid">

    {if $reg_groups.account|count}
    <fieldset class="digg-register-card digg-register-card--account">
        <legend class="digg-register-card-title">{'Your account'|i18n( 'design/digg/user/register' )}</legend>
        <p class="digg-register-help">{'You sign in with your username or e-mail address.'|i18n( 'design/digg/user/register' )}</p>
        {foreach $reg_groups.account as $reg_attribute}
            {include uri='design:user/register_parts/account.tpl' attribute=$reg_attribute errors=$reg_errors min_password=$reg_ezuser}
        {/foreach}
    </fieldset>
    {/if}

    {if $reg_groups.profile|count}
    <fieldset class="digg-register-card digg-register-card--profile">
        <legend class="digg-register-card-title">{'About you'|i18n( 'design/digg/user/register' )}</legend>
        <p class="digg-register-help">{'Your name is shown on your stories and comments.'|i18n( 'design/digg/user/register' )}</p>
        <div class="digg-register-fields">
        {foreach $reg_groups.profile as $reg_attribute}
            {include uri='design:user/register_parts/field.tpl' attribute=$reg_attribute errors=$reg_errors}
        {/foreach}
        </div>
    </fieldset>
    {/if}

    {if $reg_groups.image|count}
    <fieldset class="digg-register-card digg-register-card--image">
        <legend class="digg-register-card-title">{'Profile picture'|i18n( 'design/digg/user/register' )}</legend>
        {foreach $reg_groups.image as $reg_attribute}
            {include uri='design:user/register_parts/image.tpl' attribute=$reg_attribute errors=$reg_errors}
        {/foreach}
    </fieldset>
    {/if}

    {if or( $reg_groups.mail|count, and( is_set( $mail_categories ), $mail_categories|count ) )}
    <fieldset class="digg-register-card digg-register-card--mail">
        <legend class="digg-register-card-title">{'E-mail from %name'|i18n( 'design/digg/user/register',, hash( '%name', ezini( 'BrandSettings', 'ShortName', 'diggbrand.ini' ) ) )|wash}</legend>
        {foreach $reg_groups.mail as $reg_attribute}
            {if $reg_attribute.contentclass_attribute_identifier|eq( 'subscribe' )}
            {include uri='design:user/register_parts/toggle.tpl' attribute=$reg_attribute errors=$reg_errors
                     title='The %name mailing list'|i18n( 'design/digg/user/register',, hash( '%name', ezini( 'BrandSettings', 'Name', 'diggbrand.ini' ) ) )
                     description='News from %name and the best stories of the week by e-mail. Every mail has an unsubscribe link.'|i18n( 'design/digg/user/register',, hash( '%name', ezini( 'BrandSettings', 'Name', 'diggbrand.ini' ) ) )}
            <p class="digg-register-hint">{'No account needed for the list alone:'|i18n( 'design/digg/user/register' )} <a href={'/contact/newsletter'|ezurl}>{'subscribe on the newsletter page'|i18n( 'design/digg/user/register' )}</a>.</p>
            {else}
            {include uri='design:user/register_parts/toggle.tpl' attribute=$reg_attribute errors=$reg_errors}
            {/if}
        {/foreach}
        {if ezini( 'UserSettings', 'VerifyUserType' )|eq( 'email' )}
        <p class="digg-register-note">{'After you sign up we send you a link to confirm your e-mail address; your account is ready once you open it.'|i18n( 'design/digg/user/register' )}</p>
        {/if}
    </fieldset>
    {/if}

    {if and( is_set( $mail_categories ), $mail_categories|count )}
    <fieldset class="digg-register-card digg-register-card--more">
        <legend class="digg-register-card-title">{'More e-mail you can choose'|i18n( 'design/digg/user/register' )}</legend>
        {include uri='design:user/register_parts/mail_categories.tpl' categories=$mail_categories}
    </fieldset>
    {/if}

    </div>

    <div class="digg-register-submit">
    {foreach $reg_groups.check as $reg_attribute}
        <div class="digg-register-check" id="digg-register-field-{$reg_attribute.id}">
            <input type="hidden" name="ContentObjectAttribute_id[]" value="{$reg_attribute.id}" />
            <p class="digg-register-check-title">{'Are you human?'|i18n( 'design/digg/user/register' )}</p>
            {attribute_edit_gui attribute=$reg_attribute}
            {if is_set( $reg_errors[concat( 'a', $reg_attribute.id )] )}<p class="digg-register-error" role="alert">{$reg_errors[concat( 'a', $reg_attribute.id )]|wash}</p>{/if}
        </div>
    {/foreach}
        <div class="digg-register-actions">
            <input type="hidden" name="UserID" value="{$content_attributes[0].contentobject_id}" />
            <input class="button digg-register-primary" type="submit" id="PublishButton" name="PublishButton" value="{'Create account'|i18n( 'design/digg/user/register' )}"{if and( is_set( $checkErrNodeId ), $checkErrNodeId )} disabled="disabled"{/if} />
            <input class="button digg-register-secondary" type="submit" id="CancelButton" name="CancelButton" value="{'Cancel'|i18n( 'design/digg/user/register' )}" formnovalidate="formnovalidate" />
        </div>
        <p class="digg-register-small">{'Already a member?'|i18n( 'design/digg/user/register' )} <a href={'/user/login'|ezurl}>{'Sign in'|i18n( 'design/digg/user/register' )}</a></p>
    </div>
{else}
    <div class="digg-register-alert" role="alert">
        <h2>{'Unable to register new user'|i18n( 'design/ezwebin/user/register' )}</h2>
    </div>
    <div class="digg-register-actions">
        <input class="button" type="submit" id="CancelButton" name="CancelButton" value="{'Back'|i18n( 'design/ezwebin/user/register' )}" />
    </div>
{/if}
</form>

</div>
<script src={'javascript/digg_register.js'|ezdesign} defer="defer"></script>
{undef $reg_errors $reg_groups $reg_group $reg_ezuser}

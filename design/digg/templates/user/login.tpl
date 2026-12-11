<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="user-login">

{* Sign in with a passkey (Exponential 6.0.15, site.ini [PasskeySettings]): the button below the form and the browser's
   passkey autofill of the username field (design:javascript/exp_passkey.js). An older kernel (clone.digg.one) sets no
   $passkey_options, and the form stays as it was. *}
{def $login_passkey = first_set( $passkey_options, '' )}
<form method="post" action={concat("https://", ezsys('hostname'), "/user/login/")|ezurl} name="loginform"{if $login_passkey} data-exp-passkey="login"{if first_set( $passkey_warning, false() )|not} data-exp-passkey-autofill="1"{/if} data-exp-passkey-options="{$login_passkey|wash}"
      data-msg-working="{'Follow the steps of your browser or device.'|i18n( 'design/standard/user/passkeys' )|wash}"
      data-msg-cancelled="{'The passkey dialog was closed. You can sign in with your password instead.'|i18n( 'design/standard/user/passkeys' )|wash}"
      data-msg-failed="{'The passkey could not be used. Please try again, or sign in with your password.'|i18n( 'design/standard/user/passkeys' )|wash}"{/if}>

<div class="attribute-header">
    <h1 class="long">{"Login"|i18n("design/ezwebin/user/login")}</h1>
</div>

{if first_set( $passkey_only_hint, false() )}
<div class="feedback" role="status"><p>{'Accounts that sign in with passkeys only cannot use a password here: choose "Sign in with a passkey".'|i18n( 'design/standard/user/passkeys' )}</p></div>
{/if}
{if first_set( $passkey_warning, false() )}
<div class="warning" role="alert">
<h2>{'Could not sign in with the passkey'|i18n( 'design/standard/user/passkeys' )}</h2>
<p>{$passkey_warning|wash}</p>
</div>
{/if}

{if $User:warning.bad_login}
<div class="warning">
<h2>{"Could not login"|i18n("design/ezwebin/user/login")}</h2>
<ul>
    <li>{"A valid username and password is required to login."|i18n("design/ezwebin/user/login")}</li>
</ul>
</div>
{else}

{* if $site_access.allowed|not}
<div class="warning">
<h2>{"Access not allowed"|i18n("design/ezwebin/user/login")}</h2>
<ul>
    <li>{"You are not allowed to access %1."|i18n("design/ezwebin/user/login",,array($site_access.name))}</li>
</ul>
</div>
{/if *}

{/if}

<div class="block">
<label for="id1">{"Username"|i18n("design/ezwebin/user/login",'User name')}</label><div class="labelbreak"></div>
<input class="halfbox" type="text" size="10" name="Login" id="id1" value="{$User:login|wash}" tabindex="1" autocomplete="{if $login_passkey}username webauthn{else}username{/if}" />
</div>

<div class="block">
<label for="id2">{"Password"|i18n("design/ezwebin/user/login")}</label><div class="labelbreak"></div>
<input class="halfbox" type="password" size="10" name="Password" id="id2" value="" tabindex="1" autocomplete="current-password" />
</div>
{*if ezini( 'SiteSettings', 'AdditionalLoginFormActionURL' )}
    <div class="button-right">
    <a href="{ezini( 'SiteSettings', 'AdditionalLoginFormActionURL' )}">{"Log in to the eZ Publish Administration Interface"|i18n("design/ezwebin/user/login")}</a>
    </div>
{/if*}
{if ezini( 'Session', 'RememberMeTimeout' )}
<div class="block">
<input type="checkbox" tabindex="1" name="Cookie" id="id4" /><label for="id4" style="display:inline;">{"Remember me"|i18n("design/ezwebin/user/login")}</label>
</div>
{/if}

<div class="buttonblock">
<input class="defaultbutton" type="submit" name="LoginButton" value="{'Login'|i18n('design/ezwebin/user/login','Button')}" tabindex="1" />
{* if ezmodule( 'user/register' ) *}
{*    <input class="button" type="submit" name="RegisterButton" id="RegisterButton" value="{'Sign up'|i18n('design/ezwebin/user/login','Button')}" tabindex="1" /> *}
{* /if *}
</div>

{if $login_passkey}
<div class="buttonblock" data-exp-passkey-only="1" hidden="hidden">
<input class="button" type="button" data-exp-passkey-start="1" tabindex="1" value="{'Sign in with a passkey'|i18n( 'design/standard/user/passkeys' )|wash}" />
</div>
<p class="feedback" data-exp-passkey-status="1" role="status" aria-live="polite" hidden="hidden"></p>
{/if}

{* a new password by e-mail, the same entry as the header Account menu's (owner request 2026-12-11): always shown,
   a plain link, so it works without JavaScript *}
<p class="digg-login-forgot"><a href={'/user/forgotpassword'|ezurl}>{'forgot password'|i18n( 'design/digg/menu' )}</a></p>

<input type="hidden" name="RedirectURI" value="{$User:redirect_uri|wash}" />

{if and( is_set( $User:post_data ), is_array( $User:post_data ) )}
  {foreach $User:post_data as $key => $postData}
      <input name="Last_{$key|wash}" value="{$postData|wash}" type="hidden" /><br/>
  {/foreach}
{/if}

</form>

</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>{if $login_passkey}<script src={'javascript/exp_passkey.js'|ezdesign} defer="defer"></script>{/if}
{undef $login_passkey}

{* digg.one: the account page (user/edit), in digg's look, with every page the Exponential 6.0.15 kernel offers.

   Design digg_account is used by the digg siteaccess only (AdditionalSiteDesignList, first), so clone.digg.one,
   which shares this extension on an older kernel, never sees it. It replaces ezwebin's 2008 user/edit.tpl, which
   offered only "Edit profile" and "Change password".

   The cards come from the kernel's account overview ($account_overview, expUserAccountOverview): profile, password,
   account settings, two-step sign-in, passkeys, devices, security activity, API keys, bookmarks, notifications and
   e-mail preferences, each shown only when the kernel says the member may use it. Every name the view reads is
   kept (EditButton, ChangePasswordButton, ChangeSettingButton, CancelButton, ContentObjectLanguageCode,
   RedirectIfDiscarded). Look: stylesheets/digg_account.css of this design. *}
{def $ov = first_set( $account_overview, false() )
     $acc = cond( $ov, $ov.account, hash( 'user_id', $userID, 'login', $userAccount.login, 'email', $userAccount.email,
                                           'name', $userAccount.contentobject.name, 'node_id', $userAccount.contentobject.main_node_id,
                                           'own', eq( $userID, fetch( 'user', 'current_user' ).contentobject_id ),
                                           'last_visit', false(), 'login_count', 0, 'password_changed', false(), 'password_age_days', false() ) )
     $own = $acc.own}
<link rel="stylesheet" type="text/css" href={'stylesheets/digg_account.css'|ezdesign} />
<div class="digg-account">
<form action={concat( $module.functions.edit.uri, '/', $userID )|ezurl} method="post" name="Edit">

<div class="attribute-header">
  <h1 class="long">{if $own}{'My account'|i18n( 'design/admin/user/edit' )}{else}{'User account: %name'|i18n( 'design/admin/user/edit',, hash( '%name', $acc.name ) )|wash}{/if}</h1>
</div>

{if and( $ov, $ov.hints|count )}
<ul class="digg-account-hints" aria-label="{'Security hints'|i18n( 'design/admin/user/edit' )}">
{foreach $ov.hints as $hint}
    <li class="digg-account-hint is-{$hint.level|wash}">
    {switch match=$hint.key}
    {case match='disabled'}<strong>{'Disabled.'|i18n( 'design/admin/user/edit' )}</strong> {'This account is disabled: its user cannot sign in. It is enabled again under Account settings.'|i18n( 'design/admin/user/edit' )}{/case}
    {case match='locked'}<strong>{'Locked.'|i18n( 'design/admin/user/edit' )}</strong> {'This account is locked after too many failed sign-ins. Resetting the count under Account settings lets its user sign in again.'|i18n( 'design/admin/user/edit' )}{/case}
    {case match='failed_attempts'}<strong>{'Failed sign-ins.'|i18n( 'design/admin/user/edit' )}</strong> {if $hint.max|gt( 0 )}{'%count failed sign-ins since the last successful one; the account is locked after %max.'|i18n( 'design/admin/user/edit',, hash( '%count', $hint.count, '%max', $hint.max ) )}{else}{'%count failed sign-ins since the last successful one.'|i18n( 'design/admin/user/edit',, hash( '%count', $hint.count ) )}{/if}{/case}
    {case match='twofactor_off'}<strong>{'Two-step sign-in is off.'|i18n( 'design/admin/user/edit' )}</strong> {'A code from your phone at sign-in keeps your account safe even if your password leaks.'|i18n( 'design/admin/user/edit' )}{/case}
    {case match='no_password'}<strong>{'No password.'|i18n( 'design/admin/user/edit' )}</strong> {'This account has no password set: nobody can sign in with it until one is set.'|i18n( 'design/admin/user/edit' )}{/case}
    {case match='old_hash'}<strong>{'Old password storage.'|i18n( 'design/admin/user/edit' )}</strong> {'The password is stored with an older method. Changing it stores it with the current, stronger one.'|i18n( 'design/admin/user/edit' )}{/case}
    {case match='password_old'}<strong>{'Old password.'|i18n( 'design/admin/user/edit' )}</strong> {'The password was last changed %days days ago.'|i18n( 'design/admin/user/edit',, hash( '%days', $hint.days ) )}{/case}
    {case}{/case}
    {/switch}
    </li>
{/foreach}
</ul>
{/if}

<div class="digg-account-who">
    <span class="digg-account-avatar" aria-hidden="true">{$acc.name|extract( 0, 1 )|upcase|wash}</span>
    <div class="digg-account-who-text">
        <h2>{$acc.name|wash}</h2>
        {if $acc.node_id}<a href={concat( 'content/view/full/', $acc.node_id )|ezurl}>{'Your Profile'|i18n( 'design/digg/user/edit' )}</a>{/if}
    </div>
</div>
<dl class="digg-account-facts">
    <div><dt>{'Username'|i18n( 'design/ezwebin/user/edit' )}</dt><dd>{$acc.login|wash}</dd></div>
    <div><dt>{'Email'|i18n( 'design/ezwebin/user/edit' )}</dt><dd>{$acc.email|wash( email )}</dd></div>
    {if $ov}
    <div><dt>{'Last sign-in'|i18n( 'design/admin/user/edit' )}</dt><dd>{if $acc.last_visit}{$acc.last_visit|l10n( 'shortdatetime' )}{else}{'Never'|i18n( 'design/admin/user/edit' )}{/if}</dd></div>
    <div><dt>{'Password changed'|i18n( 'design/admin/user/edit' )}</dt><dd>{if $acc.password_changed}{$acc.password_changed|l10n( 'shortdate' )}{else}{'Not recorded'|i18n( 'design/admin/user/edit' )}{/if}</dd></div>
    {/if}
</dl>

<h2 class="digg-account-h2">{if $own}{'Manage your account'|i18n( 'design/admin/user/edit' )}{else}{'Manage this account'|i18n( 'design/admin/user/edit' )}{/if}</h2>
<ul class="digg-account-cards">
{if $ov}
{foreach $ov.actions as $action}
    {def $title = '' $text = '' $label = '' $badge = ''}
    {switch match=$action.key}
    {case match='profile'}
        {set $title = 'Profile'|i18n( 'design/admin/user/edit' )
             $text = 'Your name, e-mail address, image and the other fields of your user.'|i18n( 'design/admin/user/edit' )
             $label = 'Edit profile'|i18n( 'design/admin/user/edit' )}
    {/case}
    {case match='password'}
        {set $title = 'Password'|i18n( 'design/admin/user/edit' )
             $text = 'Change the password you sign in with.'|i18n( 'design/admin/user/edit' )
             $label = 'Change password'|i18n( 'design/admin/user/edit' )}
    {/case}
    {case match='settings'}
        {set $title = 'Account settings'|i18n( 'design/admin/user/edit' )
             $text = 'Enable or disable the account, reset failed sign-ins, and see its API keys.'|i18n( 'design/admin/user/edit' )
             $label = 'Open settings'|i18n( 'design/admin/user/edit' )}
    {/case}
    {case match='twofactor'}
        {set $title = 'Two-step sign-in'|i18n( 'design/admin/user/edit' )
             $text = 'A code from an authenticator app or by e-mail at sign-in, besides your password.'|i18n( 'design/admin/user/edit' )
             $label = cond( eq( $action.status.level, 'ok' ), 'Manage'|i18n( 'design/admin/user/edit' ), 'Turn on'|i18n( 'design/admin/user/edit' ) )
             $badge = cond( eq( $action.status.key, 'on_app' ), 'On, authenticator app'|i18n( 'design/admin/user/edit' ),
                            eq( $action.status.key, 'on_email' ), 'On, e-mail codes'|i18n( 'design/admin/user/edit' ), 'Off'|i18n( 'design/admin/user/edit' ) )}
    {/case}
    {case match='passkeys'}
        {set $title = 'Passkeys'|i18n( 'design/admin/user/edit' )
             $text = 'Sign in with your fingerprint, face, screen lock or security key instead of your password.'|i18n( 'design/admin/user/edit' )
             $label = cond( $action.status.total|gt( 0 ), 'Manage passkeys'|i18n( 'design/admin/user/edit' ), 'Add a passkey'|i18n( 'design/admin/user/edit' ) )
             $badge = cond( $action.status.total|gt( 0 ), '%count passkeys'|i18n( 'design/admin/user/edit',, hash( '%count', $action.status.total ) ), 'None yet'|i18n( 'design/admin/user/edit' ) )}
    {/case}
    {case match='sessions'}
        {set $title = 'Your devices'|i18n( 'design/admin/user/edit' )
             $text = 'Where you are signed in: browser, system, place and time. Sign out a device you do not know.'|i18n( 'design/admin/user/edit' )
             $label = 'Manage devices'|i18n( 'design/admin/user/edit' )
             $badge = cond( $action.status, '%count signed in'|i18n( 'design/admin/user/edit',, hash( '%count', $action.status.active ) ), '' )}
    {/case}
    {case match='security'}
        {set $title = 'Security activity'|i18n( 'design/admin/user/edit' )
             $text = 'Your recent sign-ins, failed attempts and changes to your password, e-mail address and two-step sign-in.'|i18n( 'design/admin/user/edit' )
             $label = 'Review activity'|i18n( 'design/admin/user/edit' )
             $badge = cond( $action.status.failures|gt( 0 ), '%count failed sign-ins'|i18n( 'design/admin/user/edit',, hash( '%count', $action.status.failures ) ), '' )}
    {/case}
    {case match='apikeys'}
        {set $title = 'API keys'|i18n( 'design/admin/user/edit' )
             $text = 'Build your own agent: a personal key lets your scripts and agents read and post on %name as you, through the REST API (Authorization: Bearer), with your own rights and nothing more. Revoke a key here at any time.'|i18n( 'design/digg/user/edit',, hash( '%name', ezini( 'BrandSettings', 'Name', 'diggbrand.ini' ) ) )
             $label = 'Manage my API keys'|i18n( 'design/admin/user/edit' )
             $badge = cond( $action.status, '%active active, %total in all'|i18n( 'design/admin/user/edit',, hash( '%active', $action.status.active, '%total', $action.status.total ) ), '' )}
    {/case}
    {case match='bookmarks'}
        {set $title = 'Bookmarks'|i18n( 'design/admin/user/edit' )
             $text = 'Your bookmarks, in folders, for quick access to content.'|i18n( 'design/admin/user/edit' )
             $label = 'Open bookmarks'|i18n( 'design/admin/user/edit' )}
    {/case}
    {case match='notifications'}
        {set $title = 'Notifications'|i18n( 'design/admin/user/edit' )
             $text = 'The content you follow, and how often you hear about changes to it.'|i18n( 'design/admin/user/edit' )
             $label = 'Notification settings'|i18n( 'design/admin/user/edit' )}
    {/case}
    {case match='mail'}
        {set $title = 'E-mail preferences'|i18n( 'design/admin/user/edit' )
             $text = 'Choose which e-mail you get, download your e-mail data, or stop all optional e-mail.'|i18n( 'design/admin/user/edit' )
             $label = 'Open e-mail preferences'|i18n( 'design/admin/user/edit' )}
    {/case}
    {case}{/case}
    {/switch}
    {if $title}
    <li class="digg-account-card{if and( $action.status, eq( $action.status.level, 'warn' ) )} is-attention{/if}" id="account-card-{$action.key|wash}">
        <div class="digg-account-card-head">
            <h3>{$title|wash}</h3>
            {if $badge}<span class="digg-account-badge{if and( $action.status, ne( $action.status.level, 'none' ) )} is-{$action.status.level|wash}{/if}">{$badge|wash}</span>{/if}
        </div>
        <p>{$text|wash}</p>
        {if eq( $action.how, 'post' )}
        <input class="button" type="submit" name="{$action.button|wash}" value="{$label|wash}" />
        {else}
        <a class="digg-account-go" href={$action.url|ezurl}>{$label|wash}</a>
        {/if}
    </li>
    {/if}
    {undef $title $text $label $badge}
{/foreach}
{else}
    <li class="digg-account-card"><div class="digg-account-card-head"><h3>{'Profile'|i18n( 'design/admin/user/edit' )}</h3></div>
        <input class="button" type="submit" name="EditButton" value="{'Edit profile'|i18n( 'design/admin/user/edit' )}" /></li>
    <li class="digg-account-card"><div class="digg-account-card-head"><h3>{'Password'|i18n( 'design/admin/user/edit' )}</h3></div>
        <input class="button" type="submit" name="ChangePasswordButton" value="{'Change password'|i18n( 'design/admin/user/edit' )}" /></li>
{/if}
{if fetch( 'user', 'has_access_to', hash( 'module', 'content', 'function', 'edit' ) )}
    <li class="digg-account-card"><div class="digg-account-card-head"><h3>{'My drafts'|i18n( 'design/ezwebin/user/edit' )}</h3></div>
        <p>{'Stories and posts you started and have not published yet.'|i18n( 'design/digg/user/edit' )}</p>
        <a class="digg-account-go" href={'content/draft'|ezurl}>{'My drafts'|i18n( 'design/ezwebin/user/edit' )}</a></li>
{/if}
{if fetch( 'user', 'has_access_to', hash( 'module', 'shop', 'function', 'buy' ) )}
    <li class="digg-account-card"><div class="digg-account-card-head"><h3>{'My wish list'|i18n( 'design/ezwebin/user/edit' )}</h3></div>
        <p>{'The products you saved for later.'|i18n( 'design/digg/user/edit' )}</p>
        <a class="digg-account-go" href={'shop/wishlist'|ezurl}>{'My wish list'|i18n( 'design/ezwebin/user/edit' )}</a></li>
{/if}
</ul>

<div class="buttonblock">
<input type="hidden" name="ContentObjectLanguageCode" value="{$userAccount.contentobject.initial_language_code|wash}" />
<input class="button" type="submit" name="CancelButton" value="{'Cancel'|i18n( 'design/admin/user/edit' )}" />
</div>
{if and( is_set( $redirect_if_discarded ), $redirect_if_discarded )}<input type="hidden" name="RedirectIfDiscarded" value="{$redirect_if_discarded|wash}" />{/if}
</form>
</div>
{undef $ov $acc $own}

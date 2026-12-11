{* digg.one: the page after a sign-up (user/success), in the look of the sign-up form (stylesheets/digg_register.css).

   $registration_state (kernel/private/classes/views/user/success.php): verify_email (the confirmation link was sent,
   [UserSettings] VerifyUserType=email), pending_approval, active, signed_in or error; older kernels set only
   $verify_user_email. $registered_user is the new account, or false. The message is a live region (role="status";
   role="alert" for an error), then the next steps. *}
{def $su_state = 'active'
     $su_user = false()
     $su_current = fetch( 'user', 'current_user' )
     $su_title = 'Welcome to digg'|i18n( 'design/digg/user/success' )
     $su_texts = array()
     $su_role = 'status'}
{if is_set( $registration_state )}{set $su_state = $registration_state}{elseif and( is_set( $verify_user_email ), $verify_user_email )}{set $su_state = 'verify_email'}{/if}
{if and( $su_state|eq( 'active' ), $su_current.is_logged_in )}{set $su_state = 'signed_in'}{/if}
{if is_set( $registered_user )}{set $su_user = $registered_user}{/if}
{switch match=$su_state}
{case match='verify_email'}
    {set $su_title = 'Check your e-mail'|i18n( 'design/digg/user/success' )
         $su_texts = array( 'Your account is created. One step is left: confirm your e-mail address.'|i18n( 'design/digg/user/success' ) )}
    {if $su_user}
    {set $su_texts = $su_texts|append( 'We sent a message to %email. Open the link in it to activate your account; then you can sign in.'|i18n( 'design/digg/user/success',, hash( '%email', $su_user.email ) ) )}
    {else}
    {set $su_texts = $su_texts|append( 'We sent a message to the address you entered. Open the link in it to activate your account; then you can sign in.'|i18n( 'design/digg/user/success' ) )}
    {/if}
    {set $su_texts = $su_texts|append( 'No message after a few minutes? Look in your spam folder.'|i18n( 'design/digg/user/success' ) )}
{/case}
{case match='pending_approval'}
    {set $su_title = 'Your account is waiting for approval'|i18n( 'design/digg/user/success' )
         $su_texts = array( 'Your account is created. We check new accounts before they can be used.'|i18n( 'design/digg/user/success' ),
                            'You get an e-mail as soon as your account is approved; then you can sign in.'|i18n( 'design/digg/user/success' ) )}
{/case}
{case match='error'}
    {set $su_title = 'We could not find your account'|i18n( 'design/digg/user/success' )
         $su_role = 'alert'
         $su_texts = array( 'The account of this sign-up does not exist (any more). Please sign up again, or contact us if this happens again.'|i18n( 'design/digg/user/success' ) )}
{/case}
{case match='signed_in'}
    {set $su_texts = array( 'Your account is ready and you are signed in.'|i18n( 'design/digg/user/success' ) )}
{/case}
{case}
    {set $su_texts = array( 'Your account is ready. You can sign in now.'|i18n( 'design/digg/user/success' ) )}
{/case}
{/switch}
<link rel="stylesheet" type="text/css" href={'stylesheets/digg_register.css'|ezdesign} />
<div class="digg-widgets digg-register digg-register-success" data-exp-result-state="{$su_state|wash}">
    <header class="digg-register-head">
        <h1>{$su_title|wash}</h1>
    </header>
    <div class="digg-register-card digg-register-result" role="{$su_role}">
    {foreach $su_texts as $su_text}
        <p>{$su_text|wash}</p>
    {/foreach}
    </div>
    <nav class="digg-register-next" aria-labelledby="digg-register-next-title">
        <h2 id="digg-register-next-title">{'What next'|i18n( 'design/digg/user/success' )}</h2>
        <ul>
        {if $su_state|eq( 'signed_in' )}
            <li><a class="button digg-register-primary" href={'/c#select-a-category-first'|ezurl}>{'Submit your first story'|i18n( 'design/digg/user/success' )}</a></li>
            <li><a href={'/all/upcoming'|ezurl}>{'Read the upcoming stories'|i18n( 'design/digg/user/success' )}</a></li>
            <li><a href={'/mailpreferences/settings'|ezurl}>{'Your e-mail preferences'|i18n( 'design/digg/user/success' )}</a></li>
        {elseif $su_state|eq( 'active' )}
            <li><a class="button digg-register-primary" href={'/user/login'|ezurl}>{'Sign in'|i18n( 'design/digg/user/success' )}</a></li>
        {elseif $su_state|eq( 'error' )}
            <li><a class="button digg-register-primary" href={'/user/register'|ezurl}>{'Sign up'|i18n( 'design/digg/user/success' )}</a></li>
        {/if}
            <li><a href={'/'|ezurl}>{'Front page'|i18n( 'design/digg/user/success' )}</a></li>
        </ul>
    </nav>
</div>
{undef $su_state $su_user $su_current $su_title $su_texts $su_role}

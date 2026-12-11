{* The optional kinds of e-mail of the kernel's e-mail preferences on digg's sign-up form (user/register.tpl), as
   switches: the same choice as the default installation's form (design:mailpreferences/parts/signup.tpl), with the
   same form names (MailPreferenceCategory[], MailPreferenceSignupShown), so the register view stores them
   (MailPreferencesPage::storeSignup) and a kind with a double opt-in sends its confirmation link after the sign-up.
   Nothing is switched on for the person. Param: categories (hash( identifier, name, description, checked,
   double_opt_in ), the register view's $mail_categories). *}
<div class="digg-register-more" role="group" aria-labelledby="digg-register-more-title">
    <p class="digg-register-more-title" id="digg-register-more-title">{'More e-mail you can choose'|i18n( 'design/digg/user/register' )}</p>
{foreach $categories as $mc_category}
    <div class="digg-register-toggle">
        <input id="digg-register-mail-{$mc_category.identifier|wash}" class="digg-register-switch" type="checkbox" role="switch" name="MailPreferenceCategory[]" value="{$mc_category.identifier|wash}"{if $mc_category.checked} checked="checked"{/if} aria-describedby="digg-register-mail-{$mc_category.identifier|wash}_help" />
        <label for="digg-register-mail-{$mc_category.identifier|wash}">
            <span class="digg-register-toggle-name">{$mc_category.name|wash}</span>
            <span class="digg-register-toggle-text" id="digg-register-mail-{$mc_category.identifier|wash}_help">{$mc_category.description|wash}{if $mc_category.double_opt_in} {'We send you a link to confirm it first.'|i18n( 'design/digg/user/register' )}{/if}</span>
        </label>
    </div>
{/foreach}
    <input type="hidden" name="MailPreferenceSignupShown" value="1" />
    <p class="digg-register-hint">{'You can change all of this later on your e-mail preference page.'|i18n( 'design/digg/user/register' )}</p>
</div>

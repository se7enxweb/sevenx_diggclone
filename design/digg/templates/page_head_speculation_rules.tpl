{* Hover preloading with the browser's Speculation Rules API: the <script type="speculationrules"> block of site.ini
   [SpeculationSettings], for anonymous visitors only. The kernel writes the same block with {speculation_rules()}
   (Exponential 6.0.15, expSpeculationRules); this copy writes it in the template, so the design works on a kernel
   without it. Same settings: Enabled, Mode (prefetch|prerender), Eagerness, ExcludeSiteAccesses[], ExcludePaths[]
   (each "/..." pattern also behind any prefix), ExcludeSelectors[]; a list the settings do not have is the kernel's
   default, written out below. Include it in the <head>, outside any cache-block that signed-in and anonymous visitors
   share. Every setting is read when the page is made (ezini() with its dynamic flag), never baked into the compiled
   template, so each siteaccess reads its own. Documentation: doc/eng-us/features/6.0/speculation-rules.md (kernel). *}
{if ezini_hasvariable( 'SpeculationSettings', 'Enabled', 'site.ini', false(), true() )}
{if and( ezini( 'SpeculationSettings', 'Enabled', 'site.ini', false(), true() )|eq( 'true' ), fetch( 'user', 'current_user' ).is_logged_in|not )}
{def $sr_login = cond( ezini_hasvariable( 'SiteAccessSettings', 'RequireUserLogin', 'site.ini', false(), true() ), ezini( 'SiteAccessSettings', 'RequireUserLogin', 'site.ini', false(), true() ), 'false' )
     $sr_skip = cond( ezini_hasvariable( 'SpeculationSettings', 'ExcludeSiteAccesses', 'site.ini', false(), true() ), ezini( 'SpeculationSettings', 'ExcludeSiteAccesses', 'site.ini', false(), true() ), array( 'admin', 'edit' ) )
     $sr_name = cond( and( is_set( $access_type ), is_set( $access_type.name ) ), $access_type.name, '' )}
{if and( $sr_login|ne( 'true' ), $sr_skip|contains( $sr_name )|not )}
{def $sr_mode = cond( ezini_hasvariable( 'SpeculationSettings', 'Mode', 'site.ini', false(), true() ), ezini( 'SpeculationSettings', 'Mode', 'site.ini', false(), true() )|trim|downcase, 'prefetch' )
     $sr_eager = cond( ezini_hasvariable( 'SpeculationSettings', 'Eagerness', 'site.ini', false(), true() ), ezini( 'SpeculationSettings', 'Eagerness', 'site.ini', false(), true() )|trim|downcase, 'moderate' )
     $sr_given = cond( ezini_hasvariable( 'SpeculationSettings', 'ExcludePaths', 'site.ini', false(), true() ), ezini( 'SpeculationSettings', 'ExcludePaths', 'site.ini', false(), true() ),
                       array( '/user/*', '/*logout*', '/*login*', '/*register*', '/content/edit/*', '/content/action*', '/content/download/*',
                              '/content/collectedinfo/*', '/content/tipafriend/*', '/content/removeobject*', '/content/bookmark*', '/shop/*',
                              '/notification/*', '/layout/*', '/ezjscore/*', '/var/*', '/admin', '/admin/*', '/edit', '/edit/*',
                              '/*vote*', '/*digg*', '/*collect*', '/*action*' ) )
     $sr_given_sel = cond( ezini_hasvariable( 'SpeculationSettings', 'ExcludeSelectors', 'site.ini', false(), true() ), ezini( 'SpeculationSettings', 'ExcludeSelectors', 'site.ini', false(), true() ),
                           array( '[rel~=nofollow]', '[data-no-prefetch]', '[download]', '[href*="?"]', 'form *', '[onclick]' ) )
     $sr_selectors = array()
     $sr_paths = array()
     $sr_and = array( hash( 'href_matches', '/*' ) )
     $sr_t = ''}
{if array( 'prefetch', 'prerender' )|contains( $sr_mode )|not}{set $sr_mode = 'prefetch'}{/if}
{if array( 'conservative', 'moderate', 'eager', 'immediate' )|contains( $sr_eager )|not}{set $sr_eager = 'moderate'}{/if}
{foreach $sr_given as $sr_p}{set $sr_t = $sr_p|trim}{if $sr_t|begins_with( '/' )}{if $sr_paths|contains( $sr_t )|not}{set $sr_paths = $sr_paths|append( $sr_t )}{/if}{if $sr_t|begins_with( '/*' )|not}{if $sr_paths|contains( concat( '/*', $sr_t ) )|not}{set $sr_paths = $sr_paths|append( concat( '/*', $sr_t ) )}{/if}{/if}{/if}{/foreach}
{foreach $sr_given_sel as $sr_s}{set $sr_t = $sr_s|trim}{if and( $sr_t|ne( '' ), $sr_selectors|contains( $sr_t )|not )}{set $sr_selectors = $sr_selectors|append( $sr_t )}{/if}{/foreach}
{if $sr_paths|count}{set $sr_and = $sr_and|append( hash( 'not', hash( 'href_matches', $sr_paths ) ) )}{/if}
{if $sr_selectors|count}{set $sr_and = $sr_and|append( hash( 'not', hash( 'selector_matches', $sr_selectors ) ) )}{/if}
{* prerender names the same links for prefetch too: the fallback where the browser does not prerender *}
{def $sr_rule = array( hash( 'source', 'document', 'where', hash( 'and', $sr_and ), 'eagerness', $sr_eager ) )}
<script type="speculationrules">{json_encode( cond( $sr_mode|eq( 'prerender' ), hash( 'prerender', $sr_rule, 'prefetch', $sr_rule ), hash( 'prefetch', $sr_rule ) ) )}</script>
{undef $sr_mode $sr_eager $sr_given $sr_given_sel $sr_selectors $sr_paths $sr_and $sr_t $sr_rule}
{/if}
{undef $sr_login $sr_skip $sr_name}
{/if}
{/if}

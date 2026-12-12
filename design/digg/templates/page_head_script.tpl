 {* Load JavaScript dependencys + JavaScriptList
    JavaScriptList (jQuery and what inline scripts of the templates call) loads as before; FrontendJavaScriptList (the
    digg_* page scripts, which wait for the page themselves) is a second bundle loaded with defer, so it no longer
    holds up the first paint. *}
{ezscript_load( ezini( 'JavaScriptSettings', 'JavaScriptList', 'design.ini' ) )}
{ezscript_load( ezini( 'JavaScriptSettings', 'FrontendJavaScriptList', 'design.ini' ) )|explode( '<script ' )|implode( '<script defer ' )}

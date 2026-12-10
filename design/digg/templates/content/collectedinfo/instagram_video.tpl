{* contextual/diggcollectedinfo/<node id> of a instagram_video (collect.ini TypeList): the page is parts/digg_collectedinfo_page.tpl,
   in the frame of the full view (owner request 2026-12-09). *}
{set-block scope=global variable=title}{'Story Diggs %pollname'|i18n( 'design/ezwebin/collectedinfo/poll', , hash( '%pollname', $node.name|wash() ) )}{/set-block}
{include uri='design:parts/digg_collectedinfo_page.tpl' node=$node object=$object show_via=true() show_link=true()}

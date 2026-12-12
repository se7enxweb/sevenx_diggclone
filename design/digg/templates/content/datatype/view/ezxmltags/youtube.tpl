{if $videoWidth|is_integer|not}{set $videoWidth = ezini( 'YoutubeSettings', 'DefaultWidth', 'embedtag.ini' )}{/if}
{if $videoHeight|is_integer|not}{set $videoHeight = ezini( 'YoutubeSettings', 'DefaultHeight', 'embedtag.ini' )}{/if}
{* def $embedUrl = fetch( 'embedtag', 'youtube_embed_url', hash( 'video_url', $video ) ) *}
{* the video's picture with a play button; the player only on click (parts/digg_youtube_play.tpl) *}
{include uri='design:parts/digg_youtube_play.tpl' video=$video width=$videoWidth height=$videoHeight}

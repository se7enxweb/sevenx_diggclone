{* A YouTube video as a click-to-play picture instead of the player.
   {include uri='design:parts/digg_youtube_play.tpl' video=<embed, watch, youtu.be or shorts URL> width=... height=...}
   An embedded player loads about 1 MB of YouTube's scripts per video as soon as the page opens; this shows the
   video's picture (loaded lazily) with a play button, and javascript/digg_page_extras.js puts the player
   (youtube-nocookie.com, autoplay) in its place only when the reader clicks. Without JavaScript the button is a link
   to the video. A URL without a video id the template can read keeps the player, loaded lazily. *}
{def $yt_id=$video|explode( '?' ).0|explode( '#' ).0|explode( '/' )|reverse.0}
{if $video|contains( 'v=' )}{set $yt_id=$video|explode( 'v=' ).1|explode( '&' ).0|explode( '#' ).0}{/if}
{if or( $yt_id|count_chars|lt( 6 ), $yt_id|count_chars|gt( 20 ), $yt_id|contains( '.' ) )}
<iframe width="{$width|wash}" height="{$height|wash}" src="{$video|wash( xhtml )}" title="YouTube video player" frameborder="0" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
{else}
<div class="jvembed jvembed-youtube dc-yt" data-yt-id="{$yt_id|wash}" data-yt-width="{$width|wash}" data-yt-height="{$height|wash}">
    <a class="dc-yt-play" href="https://www.youtube.com/watch?v={$yt_id|wash}" target="_blank" rel="noopener" aria-label="Play the video">
        <img src="https://i.ytimg.com/vi/{$yt_id|wash}/hqdefault.jpg" width="{$width|wash}" height="{$height|wash}" loading="lazy" decoding="async" alt="">
        <span class="dc-yt-button" aria-hidden="true"></span>
    </a>
</div>
{/if}
{undef $yt_id}

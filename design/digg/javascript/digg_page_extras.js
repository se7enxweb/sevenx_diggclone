/**
 * diggClone page extras (sevenx_diggclone), loaded once with defer by the pagelayout.
 *
 * - YouTube videos are a picture with a play button (parts/digg_youtube_play.tpl); the player (youtube-nocookie.com)
 *   is put in its place only when the reader clicks, so a page with videos loads no YouTube scripts until then.
 * - Google Analytics: the pagelayout prints bcwebsitestatistics' configuration script (deferred) with the account in
 *   data-bc-ga-id; gtag.js itself is fetched once the load event is over, so it never holds the page up. Nothing is
 *   loaded when no account is set.
 */
(function () {
    'use strict';
    // once, even when the file is included twice
    if (window.DiggPageExtras) { return; }
    window.DiggPageExtras = true;

    document.addEventListener('click', function (event) {
        var link = event.target.closest ? event.target.closest('.dc-yt .dc-yt-play') : null;
        if (!link) { return; }
        var box = link.parentNode;
        var id = box.getAttribute('data-yt-id');
        if (!id || !/^[A-Za-z0-9_-]{6,20}$/.test(id)) { return; }
        event.preventDefault();
        var frame = document.createElement('iframe');
        frame.src = 'https://www.youtube-nocookie.com/embed/' + id + '?autoplay=1';
        frame.width = box.getAttribute('data-yt-width') || '560';
        frame.height = box.getAttribute('data-yt-height') || '315';
        frame.title = link.getAttribute('aria-label') || 'Video';
        frame.allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture';
        frame.allowFullscreen = true;
        box.replaceChildren(frame);
        frame.focus();
    });

    window.addEventListener('load', function () {
        var conf = document.querySelector('script[data-bc-ga-id]');
        var id = conf ? conf.getAttribute('data-bc-ga-id') : '';
        if (!id) { return; }
        setTimeout(function () {
            var s = document.createElement('script');
            s.async = true;
            s.src = 'https://www.googletagmanager.com/gtag/js?id=' + encodeURIComponent(id);
            document.head.appendChild(s);
        }, 0);
    });
})();

/*
 * digg.one story comments (design digg_account). The comments of a story's full view (full/story.tpl) sit in a
 * details/summary disclosure, collapsed by default; the browser gives click, tap, Enter and Space, and without this
 * script the list is still one click away. This script only opens the list when it should be open already:
 *   - the address points at the comments (#comments) or at one comment (#comment-<node id>), on load or later;
 *   - the visitor comes back to the story after pressing "New comment" (the story's node id is kept for that in
 *     sessionStorage while the comment is written, so the new comment is in sight).
 * Look: stylesheets/digg_comments.css. Loaded through design.ini [JavaScriptSettings] FrontendJavaScriptList.
 */
(function () {
    'use strict';
    var KEY = 'diggCommentsOpenAfterPost';

    function box() {
        return document.querySelector('[data-digg-comments]');
    }

    function openFor(hash, scroll) {
        var b = box(), d, target;
        if (!b || !hash) {
            return;
        }
        if (hash !== '#comments' && !/^#comment-\d+$/.test(hash)) {
            return;
        }
        d = b.querySelector('details.digg-comments-disclosure');
        target = hash === '#comments' ? b : document.getElementById(hash.slice(1));
        if (!target) {
            return;
        }
        if (d && !d.open && (target === b || d.contains(target))) {
            d.open = true;
        }
        if (scroll && typeof target.scrollIntoView === 'function') {
            target.scrollIntoView({ block: 'start' });
        }
    }

    function init() {
        var b = box(), d, id, form, stored = null;
        if (!b) {
            return;
        }
        d = b.querySelector('details.digg-comments-disclosure');
        id = b.getAttribute('data-digg-comments');
        try {
            stored = window.sessionStorage.getItem(KEY);
            if (stored === id) {
                window.sessionStorage.removeItem(KEY);
            }
        } catch (e) { /* storage not available: nothing to remember */ }
        if (stored === id && d) {
            d.open = true;
        }
        /* the hash is read after the list exists; the browser could not scroll to a comment in a closed list */
        openFor(window.location.hash, true);
        window.addEventListener('hashchange', function () {
            openFor(window.location.hash, true);
        });
        form = b.querySelector('form.digg-comments-new-form');
        if (form) {
            form.addEventListener('submit', function () {
                try {
                    window.sessionStorage.setItem(KEY, id);
                } catch (e) { /* storage not available */ }
            });
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
}());

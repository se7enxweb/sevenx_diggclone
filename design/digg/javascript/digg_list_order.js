/*
 * The lists ordered by diggs (design digg, owner request 2026-12-11): after a vote with JavaScript (javascript/
 * digg_vote.js of sevenx_digg), the list on the page takes the order the server gives it, without a page load, so it
 * is what a full reload would show: a story that overtakes another moves up, one may come onto or leave the page, the
 * pagers and the counts follow.
 *
 * The page marks such a list with data-digg-order="diggs" and the address of its light copy, data-digg-order-url
 * (the layout set digg_order: the page's own content without the page around it, never kept by a page cache).
 * Every part of the page that changes with the order carries data-digg-order-region (the list, a pager below it);
 * the light copy has the same parts in the same order. After a vote this script reads the light copy and replaces
 * each part with the copy's, keeping the story lines already on the page (the same element, so the reader's place
 * and focus stay) with the counts the server gives. Time-ordered lists (upcoming, digg spy) and story pages carry no
 * mark and stay as they are. Without JavaScript the vote posts the form and the page that follows is in order.
 *
 * Motion (wave 2): the lines glide from their old place to the new one (FLIP: First, Last, Invert, Play, with the Web
 * Animations API, so no style attribute stays behind), lines that come onto the page fade in; with
 * prefers-reduced-motion: reduce they simply take their place. The page does not scroll by itself, the focus stays on
 * the vote link that was used, and a polite live region says where the story went ("moved to position 2", "moved to
 * another page").
 */
(function () {
    'use strict';
    if (!window.fetch || !window.DOMParser || !document.querySelector) {
        return;
    }
    var ROOT = '[data-digg-order="diggs"]';
    var REGION = '[data-digg-order-region]';
    var LINE = '.content-view-line';
    var MOTION_MS = 320;
    var live = null;

    function reducedMotion() {
        return !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
    }

    // one polite live region for the whole page (the vote's own message comes from digg_vote.js)
    function announce(text) {
        if (!live) {
            live = document.createElement('p');
            live.className = 'digg-widget-sr digg-order-status';
            live.setAttribute('role', 'status');
            live.setAttribute('aria-live', 'polite');
            document.body.appendChild(live);
        }
        live.textContent = '';
        window.setTimeout(function () { live.textContent = text; }, 60);
    }

    function lineList() {
        var list = root();
        return list ? Array.prototype.slice.call(list.querySelectorAll(LINE)) : [];
    }

    function root() {
        return document.querySelector(ROOT);
    }

    // a story line's key: the object id of its vote form
    function keyOf(line) {
        var field = line.querySelector('input[name="ContentObjectID"]');
        return field ? field.value : '';
    }

    function linesByKey(scope) {
        var map = {};
        var lines = scope.querySelectorAll(LINE);
        for (var i = 0; i < lines.length; i++) {
            var key = keyOf(lines[i]);
            if (key && !map[key]) {
                map[key] = lines[i];
            }
        }
        return map;
    }

    // the parts of the light copy put on the page; the story lines already there are kept, with the server's count
    function apply(doc, voted) {
        var oldRegions = document.querySelectorAll(REGION);
        var newRegions = doc.querySelectorAll(REGION);
        if (!oldRegions.length || oldRegions.length !== newRegions.length || !doc.querySelector(ROOT)) {
            return false; // not the same page: leave it as it is
        }
        var kept = linesByKey(document);
        var focused = document.activeElement;
        var scrollX = window.pageXOffset, scrollY = window.pageYOffset;
        var before = {}, position = {};
        lineList().forEach(function (line, i) {
            var key = keyOf(line);
            if (key) {
                before[key] = line.getBoundingClientRect();
                position[key] = i;
            }
        });
        for (var r = 0; r < newRegions.length; r++) {
            var region = document.importNode(newRegions[r], true);
            var fresh = region.querySelectorAll(LINE);
            for (var i = 0; i < fresh.length; i++) {
                var key = keyOf(fresh[i]);
                var old = key ? kept[key] : null;
                if (!old) {
                    continue;
                }
                var count = fresh[i].querySelector('li.digg-count');
                var oldCount = old.querySelector('li.digg-count');
                if (count && oldCount) {
                    oldCount.parentNode.replaceChild(count, oldCount);
                }
                fresh[i].parentNode.replaceChild(old, fresh[i]);
                delete kept[key];
            }
            oldRegions[r].parentNode.replaceChild(region, oldRegions[r]);
        }
        // the page stays where the reader is: no jump from the swap itself (the moving lines show the change)
        if (window.pageXOffset !== scrollX || window.pageYOffset !== scrollY) {
            window.scrollTo(scrollX, scrollY);
        }
        if (focused && focused !== document.body && focused.isConnected && document.activeElement !== focused) {
            focused.focus({ preventScroll: true });
        }
        var lines = lineList(), moved = false, motion = !reducedMotion() && typeof Element.prototype.animate === 'function';
        lines.forEach(function (line, i) {
            var key = keyOf(line), first = key ? before[key] : null;
            if (first) {
                var last = line.getBoundingClientRect();
                var dx = first.left - last.left, dy = first.top - last.top;
                if (position[key] !== i) {
                    moved = true;
                }
                if (motion && (Math.abs(dx) > 1 || Math.abs(dy) > 1)) {
                    line.animate([{ transform: 'translate(' + dx + 'px, ' + dy + 'px)' }, { transform: 'none' }],
                                 { duration: MOTION_MS, easing: 'cubic-bezier(0.2, 0, 0, 1)' });
                }
            } else if (motion) {
                moved = true;
                line.animate([{ opacity: 0 }, { opacity: 1 }], { duration: MOTION_MS, easing: 'ease-out' });
            }
        });
        if (voted && position.hasOwnProperty(voted)) {
            var now = -1;
            for (var j = 0; j < lines.length; j++) {
                if (keyOf(lines[j]) === voted) {
                    now = j;
                    break;
                }
            }
            if (now < 0) {
                announce('moved to another page');
            } else if (now !== position[voted]) {
                announce('moved to position ' + (now + 1));
            }
        }
        document.dispatchEvent(new CustomEvent('digg:list-ordered', { detail: { moved: moved, voted: voted || '' } }));
        return true;
    }

    function refresh(voted) {
        var list = root();
        var url = list && list.getAttribute('data-digg-order-url');
        if (!url) {
            return;
        }
        fetch(url, { credentials: 'same-origin', cache: 'no-store', headers: { 'X-Requested-With': 'XMLHttpRequest' } })
            .then(function (response) {
                if (!response.ok) {
                    throw new Error('HTTP ' + response.status);
                }
                return response.text();
            })
            .then(function (html) {
                apply(new DOMParser().parseFromString(html, 'text/html'), voted);
            })
            .catch(function () {
                // the list stays as it is; a reload shows the order
            });
    }

    // a vote with JavaScript has ended when its form loses data-digg-pending (javascript/digg_vote.js); a vote that
    // fell back to posting the form leaves the page, and the next page is in order
    function watch() {
        if (!root() || !window.MutationObserver) {
            return;
        }
        new MutationObserver(function (records) {
            for (var i = 0; i < records.length; i++) {
                var form = records[i].target;
                if (records[i].oldValue && !form.hasAttribute('data-digg-pending') && form.closest && form.closest(ROOT)) {
                    refresh(keyOf(form));
                    return;
                }
            }
        }).observe(document.body, { subtree: true, attributes: true, attributeOldValue: true, attributeFilter: ['data-digg-pending'] });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', watch);
    } else {
        watch();
    }
}());

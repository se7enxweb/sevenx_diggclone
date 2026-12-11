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
 */
(function () {
    'use strict';
    if (!window.fetch || !window.DOMParser || !document.querySelector) {
        return;
    }
    var ROOT = '[data-digg-order="diggs"]';
    var REGION = '[data-digg-order-region]';
    var LINE = '.content-view-line';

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
    function apply(doc) {
        var oldRegions = document.querySelectorAll(REGION);
        var newRegions = doc.querySelectorAll(REGION);
        if (!oldRegions.length || oldRegions.length !== newRegions.length || !doc.querySelector(ROOT)) {
            return false; // not the same page: leave it as it is
        }
        var kept = linesByKey(document);
        var focused = document.activeElement;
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
        if (focused && focused !== document.body && focused.isConnected && document.activeElement !== focused) {
            focused.focus({ preventScroll: true });
        }
        document.dispatchEvent(new CustomEvent('digg:list-ordered'));
        return true;
    }

    function refresh() {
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
                apply(new DOMParser().parseFromString(html, 'text/html'));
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
                    refresh();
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

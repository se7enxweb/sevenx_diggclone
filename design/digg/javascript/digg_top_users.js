/*
 * digg.one top users (/tools/top-users, design digg, full/topusers.tpl). Turns the anchor links above the two
 * rankings into tabs (WAI-ARIA tabs pattern): one list shows at a time, click/tap or Enter selects, Left/Right/Home/End
 * move between tabs, the address keeps #top-submitters / #top-commenters so a tab can be linked. Without this script
 * both lists show one below the other and the links jump to them. Look: stylesheets/digg_top_users.css.
 * Loaded through design.ini [JavaScriptSettings] FrontendJavaScriptList.
 */
(function () {
    'use strict';
    function init() {
        var root = document.querySelector('[data-digg-top-users]'), tabs, panels, list;
        if (!root) {
            return;
        }
        tabs = Array.prototype.slice.call(root.querySelectorAll('[data-digg-tab]'));
        panels = tabs.map(function (t) {
            return root.querySelector('[data-digg-panel="' + t.getAttribute('data-digg-tab') + '"]');
        });
        if (tabs.length < 2 || panels.indexOf(null) !== -1) {
            return;
        }
        list = tabs[0].closest('ul');
        list.setAttribute('role', 'tablist');
        tabs.forEach(function (t, i) {
            t.parentNode.setAttribute('role', 'presentation');
            t.setAttribute('role', 'tab');
            t.id = 'tab-' + panels[i].id;
            t.setAttribute('aria-controls', panels[i].id);
            panels[i].setAttribute('role', 'tabpanel');
            panels[i].setAttribute('aria-labelledby', t.id);
            panels[i].setAttribute('tabindex', '0');
        });
        function select(i, focus, push) {
            tabs.forEach(function (t, j) {
                var on = j === i;
                t.setAttribute('aria-selected', on ? 'true' : 'false');
                t.setAttribute('tabindex', on ? '0' : '-1');
                panels[j].hidden = !on;
            });
            if (focus) {
                tabs[i].focus();
            }
            if (push && window.history && history.replaceState) {
                history.replaceState(null, '', '#' + panels[i].id);
            }
        }
        function fromHash() {
            var i = panels.map(function (p) { return '#' + p.id; }).indexOf(location.hash);
            return i === -1 ? 0 : i;
        }
        tabs.forEach(function (t, i) {
            t.addEventListener('click', function (e) {
                e.preventDefault();
                select(i, false, true);
            });
            t.addEventListener('keydown', function (e) {
                var n = null;
                if (e.key === 'ArrowRight') { n = (i + 1) % tabs.length; }
                if (e.key === 'ArrowLeft') { n = (i - 1 + tabs.length) % tabs.length; }
                if (e.key === 'Home') { n = 0; }
                if (e.key === 'End') { n = tabs.length - 1; }
                if (e.key === ' ') { n = i; }
                if (n !== null) {
                    e.preventDefault();
                    select(n, true, true);
                }
            });
        });
        window.addEventListener('hashchange', function () {
            select(fromHash(), false, false);
        });
        select(fromHash(), false, false);
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
}());

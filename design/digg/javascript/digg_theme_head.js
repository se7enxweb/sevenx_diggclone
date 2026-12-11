/*!
 * digg.one light and dark mode (owner request 2026-12-09), design digg. Loaded by page_head_style.tpl before the
 * stylesheets, so the mode is on <html> before the first paint (no flash). A file of its own, not an inline script.
 *
 * html[data-digg-theme] = light | dark is what stylesheets/digg_theme.css reads; html[data-digg-theme-choice] =
 * light | dark | system says where it came from. The choice of the header switch (#digg-theme-toggle) is kept in this
 * browser's localStorage "digg-theme"; without one the system setting (prefers-color-scheme) is used and followed
 * while the page is open. A press switches to the other mode and remembers it; other open tabs follow
 * (storage event). Printing uses the light mode. Same behaviour as admin4's switch (a4_head.js), without the server
 * preference: digg's visitors are mostly anonymous.
 *
 * Copyright (C) 1998 - 2026 7x and the Exponential Foundation. GNU General Public License v2.0 (or any later version).
 */
(function () {
    'use strict';
    var KEY = 'digg-theme';
    var root = document.documentElement;
    var mq = window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)') : null;
    function stored() {
        try {
            var v = window.localStorage.getItem(KEY);
            return v === 'light' || v === 'dark' ? v : '';
        } catch (e) {
            return '';
        }
    }
    function store(v) {
        try {
            window.localStorage.setItem(KEY, v);
        } catch (e) { /* blocked storage: the choice lasts for this page */ }
    }
    function resolved(choice) {
        if (choice === 'light' || choice === 'dark') {
            return choice;
        }
        return mq && mq.matches ? 'dark' : 'light';
    }
    function label(button) {
        var dark = root.getAttribute('data-digg-theme') === 'dark';
        button.setAttribute('aria-pressed', dark ? 'true' : 'false');
        var text = dark ? (button.getAttribute('data-label-dark') || 'Dark mode') : (button.getAttribute('data-label-light') || 'Light mode');
        var title = dark ? (button.getAttribute('data-title-dark') || 'Switch to light mode') : (button.getAttribute('data-title-light') || 'Switch to dark mode');
        button.setAttribute('title', title);
        var span = button.querySelector('.digg-theme-label');
        if (span) {
            span.textContent = text;
        }
    }
    function apply(choice) {
        root.setAttribute('data-digg-theme', resolved(choice));
        root.setAttribute('data-digg-theme-choice', choice || 'system');
        var button = document.getElementById('digg-theme-toggle');
        if (button) {
            label(button);
        }
    }
    apply(stored());
    // the collapsible welcome text above the story lists (parts/digg_intro.tpl, 2026-12-10): with JavaScript it starts
    // collapsed, or open when this visitor opened it before; set before the first paint, so nothing moves
    root.classList.add('digg-js');
    // the same for the What's Digg box (parts/whats_digg_sidebar.tpl)
    try {
        if (window.localStorage.getItem('digg-intro') === 'open') {
            root.classList.add('digg-intro-open');
        }
        if (window.localStorage.getItem('digg-whats') === 'open') {
            root.classList.add('digg-whats-open');
        }
    } catch (e) { /* blocked storage: collapsed */ }
    if (mq) {
        var follow = function () {
            if (root.getAttribute('data-digg-theme-choice') === 'system') {
                apply('');
            }
        };
        if (mq.addEventListener) {
            mq.addEventListener('change', follow);
        } else if (mq.addListener) {
            mq.addListener(follow);
        }
    }
    document.addEventListener('DOMContentLoaded', function () {
        var button = document.getElementById('digg-theme-toggle');
        if (!button) {
            return;
        }
        label(button);
        button.addEventListener('click', function () {
            var next = root.getAttribute('data-digg-theme') === 'dark' ? 'light' : 'dark';
            store(next);
            apply(next);
            var status = document.getElementById('digg-theme-status');
            if (status) {
                status.textContent = next === 'dark' ? 'Dark mode' : 'Light mode';
            }
        });
    });
    window.addEventListener('storage', function (e) {
        if (e.key === KEY) {
            apply(e.newValue === 'light' || e.newValue === 'dark' ? e.newValue : '');
        }
    });
    window.addEventListener('beforeprint', function () { root.setAttribute('data-digg-theme', 'light'); });
    window.addEventListener('afterprint', function () { apply(stored()); });
}());

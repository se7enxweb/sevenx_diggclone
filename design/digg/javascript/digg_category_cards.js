/*!
 * digg.one category cards (owner request 2026-12-09), design digg: progressive enhancement of /c
 * (full/category_index.tpl) and of the figures elsewhere.
 *
 * - The filter box: shown only with JavaScript; typing hides the cards whose name, address, description or items do not
 *   contain every word typed; a status line says how many match. Without JavaScript the page is the plain list.
 * - "5 minutes ago": every <time data-dc-ago="<unix time>"> is kept current (the cards come from a shared cache).
 * - Member Follow buttons (form[data-dm-follow], cards and profiles): their state is asked once per page
 *   (diggcat::memberstate), presses go through diggcat::memberfollow; without JavaScript they post diggcat/followmember.
 * - The member directory (/users/members, full/members.tpl): typing in the find box filters the member cards of the
 *   page at once; Find still posts the form, which searches every member.
 * - Follow buttons (form.dc-follow-form[data-dc-follow]): sent to ezjscore (diggcat::follow) instead of posting the
 *   form; the button changes in place. If the call fails for any reason, the form is posted as without JavaScript.
 *
 * No library. Copyright (C) 1998 - 2026 7x and the Exponential Foundation. GNU General Public License v2.0 (or any
 * later version).
 */
(function () {
    'use strict';
    if (!document.querySelector || !document.addEventListener) {
        return;
    }
    // the bundle is loaded in <head>: wait for the page
    var ready = function (fn) {
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', fn);
        } else {
            fn();
        }
    };
    ready(function () {

    // filter
    var form = document.querySelector('[data-dc-filter-form]');
    var grid = document.querySelector('[data-dc-grid]');
    if (form && grid) {
        var input = form.querySelector('input[type=search]');
        var status = form.querySelector('.dc-filter-status');
        var none = document.querySelector('[data-dc-none]');
        var cards = grid.querySelectorAll('.dc-card');
        var matches = function (text, words) {
            for (var j = 0; j < words.length; j++) {
                if (text.indexOf(words[j]) === -1) {
                    return false;
                }
            }
            return true;
        };
        // a card shows when its name, address or description matches, or one of its items (all of the card's items
        // stay listed when the card itself matches; only the matching ones, with the list opened, when it matches
        // through its items); clearing the box puts every card and item back and closes the lists it opened
        var apply = function () {
            var words = input.value.toLowerCase().split(/\s+/).filter(function (w) { return w !== ''; });
            var shown = 0;
            var items = 0;
            for (var i = 0; i < cards.length; i++) {
                var card = cards[i];
                var own = matches(card.getAttribute('data-dc-filter') || '', words);
                var list = card.querySelector('[data-dc-items]');
                var rows = list ? list.querySelectorAll('[data-dc-item]') : [];
                var hits = 0;
                for (var k = 0; k < rows.length; k++) {
                    var hit = words.length > 0 && matches(rows[k].getAttribute('data-dc-item') || '', words);
                    rows[k].hidden = !own && words.length > 0 && !hit;
                    if (hit) {
                        hits++;
                    }
                }
                if (list) {
                    if (!own && hits > 0) {
                        if (!list.hasAttribute('data-dc-opened')) {
                            list.setAttribute('data-dc-opened', list.open ? 'was-open' : 'by-filter');
                        }
                        list.open = true;
                    } else if (list.getAttribute('data-dc-opened') === 'by-filter') {
                        list.open = false;
                        list.removeAttribute('data-dc-opened');
                    } else {
                        list.removeAttribute('data-dc-opened');
                    }
                }
                var match = own || hits > 0;
                card.hidden = !match;
                if (match) {
                    shown++;
                }
                items += hits;
            }
            if (none) {
                none.hidden = shown > 0;
            }
            if (status) {
                status.textContent = words.length ? shown + ' of ' + cards.length + ' categories' + (items ? ', ' + items + ' matching item' + (items === 1 ? '' : 's') : '') : '';
            }
        };
        form.hidden = false;
        form.addEventListener('submit', function (event) {
            event.preventDefault();
            apply();
        });
        input.addEventListener('input', apply);
        var start = /(?:^|[?&])filter=([^&]*)/.exec(window.location.search);
        if (start) {
            input.value = decodeURIComponent(start[1].replace(/\+/g, ' '));
        }
        if (input.value) {
            apply();
        }
    }

    // the sitemap, content/view/sitemap/2 (2026-12-10): typing hides the links whose text does not match, and the
    // groups left without a link (a group whose title matches keeps every link); clearing shows everything again
    var smForm = document.querySelector('[data-sm-filter-form]');
    var smGroups = document.querySelector('[data-sm-groups]');
    if (smForm && smGroups) {
        var smInput = smForm.querySelector('[data-sm-filter-input]');
        var smStatus = smForm.querySelector('[data-sm-filter-status]');
        var smNone = document.querySelector('[data-sm-none]');
        var groups = smGroups.querySelectorAll('[data-sm-group]');
        var smApply = function () {
            var words = smInput.value.toLowerCase().split(/\s+/).filter(function (w) { return w !== ''; });
            var has = function (text) {
                for (var j = 0; j < words.length; j++) {
                    if (text.indexOf(words[j]) === -1) {
                        return false;
                    }
                }
                return true;
            };
            var shownLinks = 0;
            var allLinks = 0;
            var shownGroups = 0;
            for (var g = 0; g < groups.length; g++) {
                var title = groups[g].querySelector('h2');
                var own = words.length > 0 && has((title ? title.textContent : '').toLowerCase());
                var items = groups[g].querySelectorAll('li');
                var hits = 0;
                for (var i = 0; i < items.length; i++) {
                    var hit = !words.length || own || has(items[i].textContent.toLowerCase());
                    items[i].hidden = !hit;
                    if (hit) {
                        hits++;
                    }
                }
                allLinks += items.length;
                shownLinks += hits;
                groups[g].hidden = words.length > 0 && !own && hits === 0;
                if (!groups[g].hidden) {
                    shownGroups++;
                }
            }
            if (smNone) {
                smNone.hidden = shownGroups > 0;
            }
            smStatus.textContent = words.length ? shownLinks + ' of ' + allLinks + ' links' : '';
        };
        smForm.hidden = false;
        smForm.addEventListener('submit', function (event) {
            event.preventDefault();
            smApply();
        });
        smInput.addEventListener('input', smApply);
    }

    // the header's categories mega menu (menu/digg_mega_categories.tpl, 2026-12-10): main.js opens and closes the
    // drop-down with the .active class (and hover from 900px); this keeps aria-expanded in step, closes it with
    // Escape (focus back on the button) and when the focus leaves it
    var megaToggle = document.querySelector('[data-digg-mega-toggle]');
    if (megaToggle) {
        var mega = megaToggle.closest('.dropdown');
        var sync = function () {
            megaToggle.setAttribute('aria-expanded', mega.classList.contains('active') ? 'true' : 'false');
        };
        if (window.MutationObserver) {
            new MutationObserver(sync).observe(mega, { attributes: true, attributeFilter: ['class'] });
        }
        mega.addEventListener('keydown', function (event) {
            if ((event.key === 'Escape' || event.key === 'Esc') && mega.classList.contains('active')) {
                mega.classList.remove('active');
                sync();
                megaToggle.focus();
                event.stopPropagation();
            }
        });
        mega.addEventListener('focusout', function (event) {
            if (event.relatedTarget && !mega.contains(event.relatedTarget)) {
                mega.classList.remove('active');
                sync();
            }
        });
    }

    // the welcome text above the story lists (parts/digg_intro.tpl, 2026-12-10): the button opens and closes it,
    // keeps aria-expanded in step and remembers the choice for this visitor (localStorage "digg-intro")
    var introToggle = document.querySelector('[data-digg-intro-toggle]');
    if (introToggle) {
        var html = document.documentElement;
        var introSync = function () {
            introToggle.setAttribute('aria-expanded', html.classList.contains('digg-intro-open') ? 'true' : 'false');
        };
        introSync();
        introToggle.addEventListener('click', function () {
            var open = !html.classList.contains('digg-intro-open');
            html.classList.toggle('digg-intro-open', open);
            introSync();
            try { window.localStorage.setItem('digg-intro', open ? 'open' : 'closed'); } catch (e) { /* blocked storage */ }
        });
    }

    // the What's Digg box (parts/whats_digg_sidebar.tpl, 2026-12-10): the whole bar is the button; the same as the
    // welcome text: html.digg-whats-open, aria-expanded in step, the choice remembered (localStorage "digg-whats")
    var whatsToggle = document.querySelector('[data-digg-whats-toggle]');
    if (whatsToggle) {
        var whatsSync = function () {
            whatsToggle.setAttribute('aria-expanded', document.documentElement.classList.contains('digg-whats-open') ? 'true' : 'false');
        };
        whatsSync();
        whatsToggle.addEventListener('click', function () {
            var open = !document.documentElement.classList.contains('digg-whats-open');
            document.documentElement.classList.toggle('digg-whats-open', open);
            whatsSync();
            try { window.localStorage.setItem('digg-whats', open ? 'open' : 'closed'); } catch (e) { /* blocked storage */ }
        });
    }

    // the member directory, /users/members (2026-12-10): typing filters the cards of this page at once; the form
    // still posts (Find), which looks through all members (diggcat/members redirects to /(filter)/<words>)
    var dmForm = document.querySelector('[data-dm-filter-form]');
    var dmGrid = document.querySelector('[data-dm-grid]');
    if (dmForm && dmGrid) {
        var dmInput = dmForm.querySelector('[data-dm-filter-input]');
        var dmStatus = dmForm.querySelector('[data-dm-filter-status]');
        var dmNone = document.querySelector('[data-dm-none]');
        var dmCards = dmGrid.querySelectorAll('.dm-card');
        var dmStart = dmInput ? dmInput.value : '';
        var dmApply = function () {
            var words = dmInput.value.toLowerCase().split(/[^0-9a-z\u00c0-\uffff]+/).filter(function (w) { return w !== ''; });
            var shown = 0;
            for (var i = 0; i < dmCards.length; i++) {
                var text = dmCards[i].getAttribute('data-dm-filter') || '';
                var match = true;
                for (var j = 0; j < words.length; j++) {
                    if (text.indexOf(words[j]) === -1) {
                        match = false;
                        break;
                    }
                }
                dmCards[i].hidden = !match;
                if (match) {
                    shown++;
                }
            }
            if (dmNone) {
                dmNone.hidden = shown > 0;
            }
            if (dmStatus) {
                dmStatus.textContent = words.length && dmInput.value !== dmStart
                    ? shown + ' of ' + dmCards.length + ' on this page. Press Find to look through every member.'
                    : '';
            }
        };
        if (dmInput) {
            dmInput.addEventListener('input', dmApply);
        }
    }

    // "ago"
    var units = [[31536000, 'year'], [2592000, 'month'], [86400, 'day'], [3600, 'hour'], [60, 'minute']];
    var ago = function (seconds) {
        for (var i = 0; i < units.length; i++) {
            if (seconds >= units[i][0]) {
                var n = Math.floor(seconds / units[i][0]);
                return n + ' ' + units[i][1] + (n === 1 ? '' : 's') + ' ago';
            }
        }
        return 'just now';
    };
    var refresh = function () {
        var now = Math.floor(Date.now() / 1000);
        var times = document.querySelectorAll('time[data-dc-ago]');
        for (var i = 0; i < times.length; i++) {
            var t = parseInt(times[i].getAttribute('data-dc-ago'), 10);
            if (t > 0) {
                times[i].textContent = ago(Math.max(0, now - t));
            }
        }
    };
    refresh();
    window.setInterval(refresh, 60000);
    });

    // follow / unfollow
    if (!window.fetch || !window.FormData || !Element.prototype.closest) {
        return;
    }
    var statusBox = null;
    var say = function (text) {
        if (!text) {
            return;
        }
        if (!statusBox) {
            statusBox = document.createElement('div');
            statusBox.className = 'dc-follow-status';
            statusBox.setAttribute('role', 'status');
            statusBox.setAttribute('aria-live', 'polite');
            document.body.appendChild(statusBox);
        }
        statusBox.textContent = text;
    };
    var callURL = function (followForm) {
        var action = followForm.getAttribute('action') || '/diggcat/follow';
        return action.replace(/diggcat\/follow\/?$/, '') + 'ezjscore/call';
    };
    var show = function (nodeID, following, followers) {
        var forms = document.querySelectorAll('form[data-dc-follow]');
        for (var i = 0; i < forms.length; i++) {
            var f = forms[i];
            var node = f.querySelector('input[name=NodeID]');
            if (!node || node.value !== String(nodeID)) {
                continue;
            }
            var action = f.querySelector('input[name=FollowAction]');
            var button = f.querySelector('button');
            if (action) {
                action.value = following ? 'unfollow' : 'follow';
            }
            if (button) {
                button.setAttribute('aria-pressed', following ? 'true' : 'false');
                button.textContent = following ? 'Following' : 'Follow';
                button.title = following ? 'Stop following ' + (f.getAttribute('data-dc-name') || '') : 'Follow ' + (f.getAttribute('data-dc-name') || '');
            }
            var count = f.closest('.dc-card') ? f.closest('.dc-card').querySelector('.dc-followers') : null;
            if (count && typeof followers === 'number') {
                count.textContent = followers + ' follower' + (followers === 1 ? '' : 's');
            }
        }
    };
    document.addEventListener('submit', function (event) {
        var f = event.target;
        if (!f || !f.matches || !f.matches('form[data-dc-follow]')) {
            return;
        }
        event.preventDefault();
        if (f.getAttribute('aria-busy') === 'true') {
            return;
        }
        var button = f.querySelector('button');
        f.setAttribute('aria-busy', 'true');
        if (button) {
            button.setAttribute('aria-busy', 'true');
        }
        var data = new FormData(f);
        data.append('ezjscServer_function_arguments', 'diggcat::follow');
        var headers = { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json' };
        var token = f.querySelector('input[name=ezxform_token]');
        if (token && token.value) {
            headers['X-CSRF-Token'] = token.value;
        }
        var done = function () {
            f.removeAttribute('aria-busy');
            if (button) {
                button.removeAttribute('aria-busy');
            }
        };
        fetch(callURL(f), { method: 'POST', body: data, headers: headers, credentials: 'same-origin' })
            .then(function (response) {
                if (!response.ok) {
                    throw new Error('HTTP ' + response.status);
                }
                return response.json();
            })
            .then(function (answer) {
                var result = answer && !answer.error_text ? answer.content : null;
                if (!result || typeof result !== 'object' || typeof result.following !== 'boolean') {
                    throw new Error('unexpected answer');
                }
                done();
                show(result.node_id, result.following, result.followers);
                say(result.message);
            })
            .catch(function () {
                done();
                HTMLFormElement.prototype.submit.call(f); // as without JavaScript
            });
    });

    // following members (2026-12-10): the pages are cached for everybody, so the buttons are drawn as "Follow"; one
    // call asks the state of every member button of the page (diggcat::memberstate), a press goes through
    // diggcat::memberfollow and flips every button of that member in place; if a call fails, the form is posted as
    // without JavaScript (diggcat/followmember)
    var memberForms = function (memberID) {
        var all = document.querySelectorAll('form[data-dm-follow]');
        var list = [];
        for (var i = 0; i < all.length; i++) {
            if (memberID === undefined || all[i].getAttribute('data-dm-member') === String(memberID)) {
                list.push(all[i]);
            }
        }
        return list;
    };
    var memberShow = function (memberID, following, followers) {
        var forms = memberForms(memberID);
        for (var i = 0; i < forms.length; i++) {
            var f = forms[i];
            var name = f.getAttribute('data-dm-name') || '';
            var action = f.querySelector('input[name=FollowAction]');
            var button = f.querySelector('button');
            if (action) {
                action.value = following ? 'unfollow' : 'follow';
            }
            if (button) {
                button.setAttribute('aria-pressed', following ? 'true' : 'false');
                button.textContent = following ? 'Following' : 'Follow';
                button.title = following ? 'Stop following ' + name : 'Follow ' + name;
            }
        }
        if (typeof followers === 'number') {
            var counts = document.querySelectorAll('[data-dm-followers="' + memberID + '"]');
            for (var j = 0; j < counts.length; j++) {
                counts[j].textContent = followers + ' follower' + (followers === 1 ? '' : 's');
            }
        }
    };
    var memberToken = function (f) {
        var input = f.querySelector('input[name=ezxform_token]');
        if (input && input.value) {
            return input.value;
        }
        var meta = document.querySelector('meta[name=csrf-token]');
        return meta ? meta.getAttribute('content') : '';
    };
    var memberCall = function (f, fn, data) {
        data.append('ezjscServer_function_arguments', fn);
        var headers = { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json' };
        var token = memberToken(f);
        if (token) {
            headers['X-CSRF-Token'] = token;
            if (!data.has('ezxform_token')) {
                data.append('ezxform_token', token);
            }
        }
        var url = (f.getAttribute('action') || '/diggcat/followmember').replace(/diggcat\/followmember\/?$/, '') + 'ezjscore/call';
        return fetch(url, { method: 'POST', body: data, headers: headers, credentials: 'same-origin' })
            .then(function (response) {
                if (!response.ok) {
                    throw new Error('HTTP ' + response.status);
                }
                return response.json();
            })
            .then(function (answer) {
                if (!answer || answer.error_text || !answer.content || typeof answer.content !== 'object') {
                    throw new Error('unexpected answer');
                }
                return answer.content;
            });
    };
    ready(function () {
        var initialForms = memberForms();
        if (initialForms.length) {
            var ids = [];
            for (var k = 0; k < initialForms.length && ids.length < 60; k++) {
                var id = initialForms[k].getAttribute('data-dm-member');
                if (id && ids.indexOf(id) === -1) {
                    ids.push(id);
                }
            }
            var stateData = new FormData();
            stateData.append('MemberIDs', ids.join(','));
            memberCall(initialForms[0], 'diggcat::memberstate', stateData).then(function (state) {
                var following = state.following || [];
                for (var i = 0; i < ids.length; i++) {
                    var n = parseInt(ids[i], 10);
                    var counts = state.followers || {};
                    memberShow(n, following.indexOf(n) !== -1, typeof counts[n] === 'number' ? counts[n] : undefined);
                    if (state.self && n === state.self) {
                        var own = memberForms(n);
                        for (var j = 0; j < own.length; j++) {
                            own[j].hidden = true;
                        }
                    }
                }
            }).catch(function () { /* the buttons keep working as forms */ });
        }
    });
    document.addEventListener('submit', function (event) {
        var f = event.target;
        if (!f || !f.matches || !f.matches('form[data-dm-follow]')) {
            return;
        }
        event.preventDefault();
        if (f.getAttribute('aria-busy') === 'true') {
            return;
        }
        var button = f.querySelector('button');
        f.setAttribute('aria-busy', 'true');
        if (button) {
            button.setAttribute('aria-busy', 'true');
        }
        var done = function () {
            f.removeAttribute('aria-busy');
            if (button) {
                button.removeAttribute('aria-busy');
            }
        };
        memberCall(f, 'diggcat::memberfollow', new FormData(f)).then(function (result) {
            if (typeof result.following !== 'boolean' || !result.ok) {
                throw new Error('not changed');
            }
            done();
            memberShow(result.member_id, result.following, result.followers);
            say(result.message);
        }).catch(function () {
            done();
            HTMLFormElement.prototype.submit.call(f); // as without JavaScript
        });
    });
}());

/* digg spy live updates (owner request 2026-12-09), design digg, digg/overview.tpl + parts/digg_spy_activity.tpl.
 * Polls /spy/feed/<bucket> at the chosen rate (Off, 5, 10, 30, 60 s; kept in localStorage), the bucket being
 * floor( now / 5 s ), so every reader in the same 5 seconds asks for the same address and the server's page cache
 * answers them all. New cards (those whose data-key the list does not hold yet) go on top with a short highlight;
 * while paused they wait behind an "N new" button. Stops while the tab is hidden, backs off on errors and 429,
 * keeps at most 50 cards, and keeps "x minutes ago" current. No libraries. Without script the page is the
 * server-rendered list. Loaded through design.ini [JavaScriptSettings] FrontendJavaScriptList. */
(function () {
  'use strict';
  function start() {
  var root = document.getElementById('digg-spy-live');
  var list = document.querySelector('.digg-spy-feed');
  if (!root || !list || !window.fetch) {
    return;
  }
  var BUCKET = 5000, MIN_RATE = 5, MAX_CARDS = 50, MAX_BACKOFF = 300000, STORE = 'digg.spy.rate';
  var feed = root.getAttribute('data-feed');
  var version = parseInt(root.getAttribute('data-version'), 10) || 0;
  var rateSelect = root.querySelector('.digg-spy-rate');
  var pauseButton = root.querySelector('.digg-spy-pause');
  var newButton = root.querySelector('.digg-spy-new');
  var status = root.querySelector('.digg-spy-status');
  var rate = 10, paused = false, waiting = [], timer = null, failures = 0, busy = false;

  try {
    var stored = window.localStorage.getItem(STORE);
    if (stored !== null && /^(0|5|10|30|60)$/.test(stored)) {
      rate = parseInt(stored, 10);
    }
  } catch (ignore) {}
  rateSelect.value = String(rate);
  root.hidden = false;

  function have(key) {
    return !!list.querySelector('[data-key="' + key.replace(/[^0-9-]/g, '') + '"]');
  }

  function say(text) {
    status.textContent = text;
  }

  function plural(n, one, many) {
    return n + ' ' + (n === 1 ? one : many);
  }

  function ago(ts) {
    var s = Math.max(0, Math.floor(Date.now() / 1000) - ts);
    var units = [[31536000, 'year'], [2592000, 'month'], [86400, 'day'], [3600, 'hour'], [60, 'minute']];
    for (var i = 0; i < units.length; i++) {
      if (s >= units[i][0]) {
        var n = Math.floor(s / units[i][0]);
        return plural(n, units[i][1], units[i][1] + 's') + ' ago';
      }
    }
    return 'just now';
  }

  function refreshTimes() {
    list.querySelectorAll('time[data-ts]').forEach(function (t) {
      t.textContent = ago(parseInt(t.getAttribute('data-ts'), 10) || 0);
    });
  }

  function insert(cards) {
    if (!cards.length) {
      return;
    }
    var tpl = document.createElement('template');
    tpl.innerHTML = cards.join('');
    var nodes = Array.prototype.slice.call(tpl.content.children);
    for (var i = nodes.length - 1; i >= 0; i--) {
      var key = nodes[i].getAttribute('data-key') || '';
      if (!key || have(key)) {
        continue;
      }
      nodes[i].classList.add('is-new');
      list.insertBefore(nodes[i], list.firstElementChild);
      (function (el) {
        window.setTimeout(function () { el.classList.remove('is-new'); }, 4000);
      })(nodes[i]);
    }
    while (list.children.length > MAX_CARDS) {
      list.removeChild(list.lastElementChild);
    }
    refreshTimes();
  }

  function showWaiting() {
    if (waiting.length) {
      newButton.textContent = plural(waiting.length, 'new digg', 'new diggs') + ', show';
      newButton.hidden = false;
    } else {
      newButton.hidden = true;
    }
  }

  function flush() {
    var cards = waiting;
    waiting = [];
    showWaiting();
    insert(cards);
  }

  function handle(data) {
    if (!data || !Array.isArray(data.entries)) {
      return;
    }
    if ((parseInt(data.version, 10) || 0) === version) {
      return;
    }
    version = parseInt(data.version, 10) || version;
    var fresh = [];
    var queued = {};
    waiting.forEach(function (c) { queued[c] = true; });
    data.entries.forEach(function (e) {
      if (e && e.key && e.card && !have(String(e.key)) && !queued[e.card]) {
        fresh.push(e.card);
      }
    });
    if (!fresh.length) {
      return;
    }
    if (paused) {
      waiting = fresh.concat(waiting).slice(0, MAX_CARDS);
      showWaiting();
      say(plural(waiting.length, 'new digg', 'new diggs') + ' waiting');
    } else {
      insert(fresh);
      say(plural(fresh.length, 'new digg', 'new diggs'));
    }
  }

  function schedule(delay) {
    window.clearTimeout(timer);
    timer = null;
    if (!rate || document.hidden) {
      return;
    }
    var base = typeof delay === 'number' ? delay : rate * 1000;
    var jitter = base * (0.85 + Math.random() * 0.3);
    timer = window.setTimeout(poll, Math.max(MIN_RATE * 1000, jitter));
  }

  function poll() {
    if (busy || !rate || document.hidden) {
      return;
    }
    busy = true;
    var bucket = Math.floor(Date.now() / BUCKET);
    fetch(feed + '/' + bucket, {
      credentials: 'same-origin',
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
    }).then(function (r) {
      if (r.status === 304) {
        return null;
      }
      if (!r.ok) {
        var err = new Error('HTTP ' + r.status);
        err.status = r.status;
        throw err;
      }
      return r.json();
    }).then(function (data) {
      failures = 0;
      busy = false;
      if (data) {
        handle(data);
      }
      refreshTimes();
      schedule();
    }).catch(function () {
      busy = false;
      failures++;
      say('Live updates paused for a moment after an error.');
      schedule(Math.min(MAX_BACKOFF, rate * 1000 * Math.pow(2, failures)));
    });
  }

  rateSelect.addEventListener('change', function () {
    rate = parseInt(rateSelect.value, 10) || 0;
    if (rate && rate < MIN_RATE) {
      rate = MIN_RATE;
    }
    try { window.localStorage.setItem(STORE, String(rate)); } catch (ignore) {}
    failures = 0;
    say(rate ? 'Live updates every ' + plural(rate, 'second', 'seconds') + '.' : 'Live updates off.');
    schedule(rate ? MIN_RATE * 1000 : 0);
  });

  pauseButton.addEventListener('click', function () {
    paused = !paused;
    pauseButton.setAttribute('aria-pressed', paused ? 'true' : 'false');
    pauseButton.textContent = paused ? 'Resume' : 'Pause';
    if (!paused) {
      flush();
      say('Live updates resumed.');
    } else {
      say('Paused: new diggs wait until you resume.');
    }
  });

  newButton.addEventListener('click', function () {
    flush();
    var first = list.querySelector('a.digg-spy-story');
    if (first) {
      first.focus();
    }
  });

  document.addEventListener('visibilitychange', function () {
    if (document.hidden) {
      window.clearTimeout(timer);
      timer = null;
    } else {
      failures = 0;
      schedule(MIN_RATE * 1000);
    }
  });

  refreshTimes();
  schedule();
  }
  // the packed scripts load in the page head: start once the list is there
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start);
  } else {
    start();
  }
})();

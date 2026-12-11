{* What's Digg box above the page content: the short introduction with its minimize toggle (remembered in localStorage)
   and the green link to the upcoming stories (Click "digg it" on stories to upvote!; 2026-12-10). Shared by pagelayout.tpl (category pages such as /tools/top-stories),
   content/search.tpl and digg/overview.tpl (/spy/overview), so those pages carry the same layout. *}
          <div id="whats-digg-sidebar"><div class="note-temp">
            <div class="note-temp-header">
            <strong>What's Digg?</strong>
            <button type="button" class="note-temp-toggle" aria-expanded="true" aria-label="Minimize What's Digg section">x</button>
            </div>

            <p class="note-temp-copy">
            digg.one is a community news site. Members submit stories and digg the ones they like, so the community, not an editor, decides what rises to the top. <a href="https://digg.one/about">Learn more</a>.</p>
            </div>
            <ul class="main-menu dull"><li id="main-digg"><a href="https://digg.one/all/upcoming">Click "digg it" on stories to upvote! <img src={"digg/digger.png"|ezimage()} alt="" width="40" height="40"></a></li>
            </ul></div>

<script>
{literal}
(function () {
  var storageKey = 'digg.sidebar.whats_digg_collapsed';
  var blocks = document.querySelectorAll('#whats-digg-sidebar .note-temp');
  if (!blocks.length) {
    return;
  }

  var collapsed = false;
  try {
    collapsed = window.localStorage.getItem(storageKey) === '1';
  } catch (ignoreStorageReadError) {
    collapsed = false;
  }

  function applyState(root, toggle, copy, isCollapsed) {
    if (isCollapsed) {
      root.classList.add('is-collapsed');
      copy.hidden = true;
      toggle.textContent = '+';
      toggle.setAttribute('aria-expanded', 'false');
      toggle.setAttribute('aria-label', "Expand What's Digg section");
    } else {
      root.classList.remove('is-collapsed');
      copy.hidden = false;
      toggle.textContent = 'x';
      toggle.setAttribute('aria-expanded', 'true');
      toggle.setAttribute('aria-label', "Minimize What's Digg section");
    }
  }

  blocks.forEach(function (root) {
    if (root.getAttribute('data-note-temp-init') === '1') {
      return;
    }
    var toggle = root.querySelector('.note-temp-toggle');
    var copy = root.querySelector('.note-temp-copy');
    if (!toggle || !copy) {
      return;
    }

    root.setAttribute('data-note-temp-init', '1');
    applyState(root, toggle, copy, collapsed);

    function onToggle(event) {
      if (event) {
        event.preventDefault();
        event.stopPropagation();
      }
      collapsed = !root.classList.contains('is-collapsed');
      applyState(root, toggle, copy, collapsed);
      try {
        window.localStorage.setItem(storageKey, collapsed ? '1' : '0');
      } catch (ignoreStorageWriteError) {
        // no-op
      }
    }

    var skipNextClick = false;
    if (window.PointerEvent) {
      toggle.addEventListener('pointerdown', function (event) {
        onToggle(event);
        skipNextClick = true;
      });
    }
    toggle.addEventListener('click', function (event) {
      if (skipNextClick) {
        skipNextClick = false;
        return;
      }
      onToggle(event);
    });
    toggle.addEventListener('keydown', function (event) {
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault();
        onToggle(event);
      }
    });
  });
})();
{/literal}
</script>

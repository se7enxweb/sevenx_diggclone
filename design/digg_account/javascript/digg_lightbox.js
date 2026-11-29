/*
 * digg.one lightbox (design digg_account): a link with data-digg-lightbox to a large image opens it over the page.
 * Without JavaScript the link simply opens the image. Closes with the big X, a click or tap outside the image, or
 * Escape; the focus goes back to the link. The dialog is aria-modal and keeps the focus inside. A click or tap on the
 * image switches between "fit the screen" and full size (then it scrolls, and phones can pinch-zoom as usual).
 * Look: stylesheets/digg_lightbox.css. Loaded through design.ini [JavaScriptSettings] FrontendJavaScriptList.
 */
(function () {
    'use strict';
    var overlay = null, opener = null, lastFocus = null;

    function close() {
        if (!overlay) {
            return;
        }
        document.removeEventListener('keydown', onKey, true);
        overlay.parentNode.removeChild(overlay);
        overlay = null;
        document.documentElement.classList.remove('digg-lightbox-open');
        if (lastFocus && typeof lastFocus.focus === 'function') {
            lastFocus.focus();
        }
        lastFocus = null;
    }

    function onKey(event) {
        if (!overlay) {
            return;
        }
        if (event.key === 'Escape' || event.key === 'Esc') {
            event.preventDefault();
            close();
        } else if (event.key === 'Tab') {
            // one control inside: the focus stays on it
            event.preventDefault();
            overlay.querySelector('.digg-lightbox-close').focus();
        }
    }

    function open(link) {
        close();
        lastFocus = link;
        var img = link.querySelector('img');
        var label = link.getAttribute('data-digg-lightbox-caption') || (img && img.getAttribute('alt')) || '';

        overlay = document.createElement('div');
        overlay.className = 'digg-lightbox';
        overlay.setAttribute('role', 'dialog');
        overlay.setAttribute('aria-modal', 'true');
        overlay.setAttribute('aria-label', label || 'Image');

        var stage = document.createElement('div');
        stage.className = 'digg-lightbox-stage';
        var big = document.createElement('img');
        big.className = 'digg-lightbox-image';
        big.src = link.getAttribute('href');
        big.alt = label;
        stage.appendChild(big);

        var caption = document.createElement('p');
        caption.className = 'digg-lightbox-caption';
        caption.textContent = label;

        var button = document.createElement('button');
        button.type = 'button';
        button.className = 'digg-lightbox-close';
        button.setAttribute('aria-label', 'Close');
        button.innerHTML = '<span aria-hidden="true">&times;</span>';

        overlay.appendChild(stage);
        if (label) {
            overlay.appendChild(caption);
        }
        overlay.appendChild(button);

        button.addEventListener('click', close);
        overlay.addEventListener('click', function (event) {
            if (event.target === big) {
                overlay.classList.toggle('is-zoomed');
                return;
            }
            if (event.target !== button && !button.contains(event.target)) {
                close();
            }
        });

        document.documentElement.classList.add('digg-lightbox-open');
        document.body.appendChild(overlay);
        document.addEventListener('keydown', onKey, true);
        button.focus();
    }

    document.addEventListener('click', function (event) {
        if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) {
            return;
        }
        var link = event.target.closest ? event.target.closest('a[data-digg-lightbox]') : null;
        if (!link) {
            return;
        }
        event.preventDefault();
        open(link);
    });
})();

/*!
 * digg.one sign-up form (user/register.tpl; owner request 2026-12-10), design digg. Linked from that template only.
 * Progressive enhancement: without this file the form posts as it is and the server checks every field.
 *
 * - hints as you go: a required field left empty, an e-mail address that is not one, a password shorter than
 *   [UserSettings] MinPasswordLength and a confirmation that differs say so under the field (aria-invalid,
 *   aria-describedby) once the field was left, and again on sending; sending stops at the first such field;
 * - the password: a show/hide button (aria-pressed) and a strength meter with a spoken level (aria-live);
 * - the picture: drop a file on the drop zone or choose one, see it at once (object URL, nothing is uploaded before
 *   sending), with a check of type and size and a Clear button;
 * - the server's error summary gets the focus when the page comes back with errors;
 * - one submit at a time: the buttons are disabled once the form is sent.
 * The texts come from data-text-* attributes of the form (translated in the template).
 *
 * Copyright (C) 1998 - 2026 7x and the Exponential Foundation. GNU General Public License v2.0 (or any later version).
 */
(function () {
    'use strict';
    var form = document.querySelector('.digg-register-form');
    if (!form) {
        return;
    }
    function t(key, fallback) {
        return form.getAttribute('data-text-' + key) || fallback;
    }
    function each(list, fn) {
        Array.prototype.forEach.call(list, fn);
    }
    function labelOf(input) {
        var label = input.id ? form.querySelector('label[for="' + input.id + '"]') : null;
        return label ? label.textContent.replace(/[*()]|optional/g, '').trim() : '';
    }

    /* --- hints as you go ------------------------------------------------------------------------------------- */
    function hintFor(input) {
        var id = (input.id || input.name) + '_live';
        var hint = document.getElementById(id);
        if (!hint) {
            hint = document.createElement('p');
            hint.id = id;
            hint.className = 'digg-register-error digg-register-live';
            hint.hidden = true;
            var field = input.closest('.digg-register-field, .digg-register-toggle, .digg-register-image') || input.parentNode;
            field.appendChild(hint);
        }
        return hint;
    }
    function setHint(input, message) {
        var hint = hintFor(input);
        var described = (input.getAttribute('aria-describedby') || '').split(/\s+/).filter(function (x) {
            return x && x !== hint.id;
        });
        if (message) {
            hint.textContent = message;
            hint.hidden = false;
            input.setAttribute('aria-invalid', 'true');
            described.push(hint.id);
        } else {
            hint.textContent = '';
            hint.hidden = true;
            if (!input.hasAttribute('data-digg-server-error')) {
                input.removeAttribute('aria-invalid');
            }
        }
        if (described.length) {
            input.setAttribute('aria-describedby', described.join(' '));
        } else {
            input.removeAttribute('aria-describedby');
        }
    }
    function problem(input) {
        var value = input.value;
        if (input.type === 'checkbox') {
            return input.required && !input.checked ? t('required', 'Please fill in this field.') : '';
        }
        if (input.required && value.trim() === '') {
            return t('required-named', 'Please fill in %name.').replace('%name', labelOf(input) || t('this-field', 'this field'));
        }
        if (value === '') {
            return '';
        }
        if (input.type === 'email' && input.validity && input.validity.typeMismatch) {
            return t('email', 'Enter an e-mail address like name@example.com.');
        }
        var min = parseInt(input.getAttribute('minlength') || '0', 10);
        if (min && value.length < min) {
            return t('short', 'Use at least %count characters.').replace('%count', min);
        }
        var match = input.getAttribute('data-digg-match');
        if (match) {
            var other = document.getElementById(match);
            if (other && other.value !== value) {
                return input.type === 'password' ? t('password-match', 'The passwords do not match.') : t('email-match', 'The e-mail addresses do not match.');
            }
        }
        return '';
    }
    var fields = form.querySelectorAll('.digg-register-input, .digg-register-switch[required]');
    each(form.querySelectorAll('[aria-invalid="true"]'), function (input) {
        input.setAttribute('data-digg-server-error', '1');
    });
    each(fields, function (input) {
        input.addEventListener('blur', function () {
            input.setAttribute('data-digg-touched', '1');
            setHint(input, problem(input));
        });
        input.addEventListener('input', function () {
            input.removeAttribute('data-digg-server-error');
            if (input.hasAttribute('data-digg-touched')) {
                setHint(input, problem(input));
            }
            // the confirmation follows its original
            each(form.querySelectorAll('[data-digg-match="' + input.id + '"][data-digg-touched]'), function (confirm) {
                setHint(confirm, problem(confirm));
            });
        });
    });

    /* --- password: show/hide and strength --------------------------------------------------------------------- */
    function strength(value, min) {
        if (!value) {
            return 0;
        }
        var score = 0;
        if (value.length >= min) {
            score += 1;
        }
        if (value.length >= min + 4) {
            score += 1;
        }
        var kinds = [/[a-z]/, /[A-Z]/, /[0-9]/, /[^A-Za-z0-9]/].filter(function (re) {
            return re.test(value);
        }).length;
        score += kinds >= 3 ? 2 : (kinds === 2 ? 1 : 0);
        if (/^(.)\1+$/.test(value) || /(password|passwort|123456|qwerty|digg)/i.test(value)) {
            score = Math.min(score, 1);
        }
        return Math.max(1, Math.min(4, score));
    }
    var levels = [t('strength-0', ''), t('strength-1', 'Weak'), t('strength-2', 'Fair'), t('strength-3', 'Good'), t('strength-4', 'Strong')];
    each(form.querySelectorAll('input[type=password][autocomplete="new-password"]'), function (input) {
        var wrap = document.createElement('div');
        wrap.className = 'digg-register-password';
        input.parentNode.insertBefore(wrap, input);
        wrap.appendChild(input);
        var button = document.createElement('button');
        button.type = 'button';
        button.className = 'digg-register-reveal';
        button.setAttribute('aria-pressed', 'false');
        button.setAttribute('aria-controls', input.id);
        button.textContent = t('show', 'Show');
        button.setAttribute('aria-label', t('show-password', 'Show password') + (labelOf(input) ? ': ' + labelOf(input) : ''));
        wrap.appendChild(button);
        button.addEventListener('click', function () {
            var shown = input.type === 'text';
            input.type = shown ? 'password' : 'text';
            button.setAttribute('aria-pressed', shown ? 'false' : 'true');
            button.textContent = shown ? t('show', 'Show') : t('hide', 'Hide');
        });
        if (input.hasAttribute('data-digg-match')) {
            return;
        }
        var min = parseInt(input.getAttribute('minlength') || '8', 10);
        var meter = document.createElement('div');
        meter.className = 'digg-register-meter';
        meter.setAttribute('data-level', '0');
        meter.innerHTML = '<span class="digg-register-meter-bar"><span></span><span></span><span></span><span></span></span>' +
            '<span class="digg-register-meter-text" id="' + input.id + '_strength" aria-live="polite"></span>';
        wrap.parentNode.insertBefore(meter, wrap.nextSibling);
        var text = meter.querySelector('.digg-register-meter-text');
        input.setAttribute('aria-describedby', ((input.getAttribute('aria-describedby') || '') + ' ' + input.id + '_strength').trim());
        input.addEventListener('input', function () {
            var level = strength(input.value, min);
            meter.setAttribute('data-level', String(level));
            text.textContent = level ? t('strength', 'Password strength: %level').replace('%level', levels[level]) : '';
        });
    });

    /* --- picture: drop zone and live preview ------------------------------------------------------------------ */
    each(form.querySelectorAll('[data-digg-drop]'), function (zone) {
        var input = document.getElementById(zone.getAttribute('data-digg-drop'));
        var preview = zone.querySelector('.digg-register-preview');
        if (!input || !preview) {
            return;
        }
        var img = preview.querySelector('img');
        var name = preview.querySelector('.digg-register-preview-name');
        var clear = preview.querySelector('[data-digg-clear]');
        var url = '';
        var max = parseInt(input.getAttribute('data-digg-max-bytes') || '0', 10);
        function show() {
            if (url) {
                URL.revokeObjectURL(url);
                url = '';
            }
            var file = input.files && input.files[0];
            if (!file) {
                preview.hidden = true;
                setHint(input, '');
                return;
            }
            if (!/^image\/(jpeg|png|webp|gif)$/.test(file.type)) {
                setHint(input, t('image-type', 'Choose a JPEG, PNG, WebP or GIF picture.'));
                preview.hidden = true;
                return;
            }
            if (max && file.size > max) {
                setHint(input, t('image-size', 'This picture is too large; choose one of at most %size MB.').replace('%size', Math.round(max / 1048576)));
                preview.hidden = true;
                return;
            }
            setHint(input, '');
            url = URL.createObjectURL(file);
            img.src = url;
            img.alt = t('preview-alt', 'Preview of the picture you chose');
            name.textContent = file.name + ' (' + Math.max(1, Math.round(file.size / 1024)) + ' KB)';
            preview.hidden = false;
        }
        input.addEventListener('change', show);
        clear.addEventListener('click', function () {
            input.value = '';
            show();
            input.focus();
        });
        ['dragenter', 'dragover'].forEach(function (type) {
            zone.addEventListener(type, function (e) {
                e.preventDefault();
                zone.classList.add('is-dragover');
            });
        });
        ['dragleave', 'drop'].forEach(function (type) {
            zone.addEventListener(type, function (e) {
                e.preventDefault();
                zone.classList.remove('is-dragover');
            });
        });
        zone.addEventListener('drop', function (e) {
            if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length) {
                try {
                    input.files = e.dataTransfer.files;
                } catch (err) {
                    return;
                }
                show();
            }
        });
    });

    /* --- the server's summary, sending ------------------------------------------------------------------------ */
    var summary = document.getElementById('digg-register-errors');
    if (summary) {
        summary.focus();
    }
    form.addEventListener('submit', function (e) {
        var submitter = e.submitter || document.activeElement;
        var checking = !submitter || submitter.id === 'PublishButton';
        if (checking) {
            var first = null;
            each(fields, function (input) {
                input.setAttribute('data-digg-touched', '1');
                var message = problem(input);
                setHint(input, message);
                if (message && !first) {
                    first = input;
                }
            });
            if (first) {
                e.preventDefault();
                first.focus();
                return;
            }
        }
        window.setTimeout(function () {
            each(form.querySelectorAll('input[type=submit]'), function (b) {
                b.disabled = true;
            });
        }, 1);
    });
}());

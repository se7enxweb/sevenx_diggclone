/*!
 * digg.one sign-up form (user/register.tpl; owner request 2026-12-10), design digg. Linked from that template only.
 * Progressive enhancement: the form works without this file.
 *
 * - one submit at a time: the buttons are disabled once the form is sent (the kernel refuses a second post).
 *
 * Copyright (C) 1998 - 2026 7x and the Exponential Foundation. GNU General Public License v2.0 (or any later version).
 */
(function () {
    'use strict';
    var form = document.querySelector('.digg-register-form');
    if (!form) {
        return;
    }
    form.addEventListener('submit', function () {
        window.setTimeout(function () {
            Array.prototype.forEach.call(form.querySelectorAll('input[type=submit]'), function (b) {
                b.disabled = true;
            });
        }, 1);
    });
}());

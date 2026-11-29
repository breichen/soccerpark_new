// Installieren der Web-App (PWA) auf dem Startbildschirm.
//
// Stellt window.soccerparkInstall bereit, das der Dart-Code aufruft
// (lib/utils/install_web.dart). Chrome/Edge auf Android und am Computer
// melden mit "beforeinstallprompt", dass sie installieren können; das Ereignis
// wird hier gleich beim Laden aufgefangen, weil es oft kommt, bevor Flutter
// fertig ist. iPhone/iPad kennen das nicht: dort zeigt die App eine Anleitung.
(function () {
  'use strict';

  var deferred = null;
  var changed = null;

  function notify() {
    if (typeof changed === 'function') {
      try { changed(); } catch (e) { /* egal */ }
    }
  }

  window.addEventListener('beforeinstallprompt', function (e) {
    e.preventDefault(); // eigener Knopf statt Browser-Leiste
    deferred = e;
    notify();
  });

  window.addEventListener('appinstalled', function () {
    deferred = null;
    notify();
  });

  function standalone() {
    return (window.matchMedia && window.matchMedia('(display-mode: standalone)').matches) ||
      window.navigator.standalone === true;
  }

  function platform() {
    var ua = navigator.userAgent || '';
    var ios = /iPad|iPhone|iPod/.test(ua) ||
      (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
    if (ios) return /CriOS|FxiOS|EdgiOS|OPiOS|GSA\//.test(ua) ? 'ios-other' : 'ios-safari';
    if (/Android/.test(ua)) return 'android';
    return 'other';
  }

  window.soccerparkInstall = {
    standalone: standalone,
    platform: platform,
    canPrompt: function () { return deferred !== null; },
    // Öffnet den Installationsdialog des Browsers.
    // Ergebnis: 'accepted', 'dismissed' oder 'unavailable'.
    prompt: function () {
      if (!deferred) return Promise.resolve('unavailable');
      var e = deferred;
      deferred = null;
      e.prompt();
      return e.userChoice
        .then(function (c) { notify(); return c && c.outcome ? c.outcome : 'dismissed'; })
        .catch(function () { return 'dismissed'; });
    },
    set onChange(fn) { changed = fn; }
  };
})();

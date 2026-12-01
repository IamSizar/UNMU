/* UNMU legal pages: language toggle only. Shares the 'unmu.lang' key with the
 * landing page so the chosen language follows the visitor between pages. */
(function () {
  var H = document.documentElement;
  var TITLES = { en: H.getAttribute('data-title-en'), ar: H.getAttribute('data-title-ar') };
  function setLang(l) {
    H.lang = l;
    H.dir = l === 'ar' ? 'rtl' : 'ltr';
    if (TITLES[l]) document.title = TITLES[l];
    try { localStorage.setItem('unmu.lang', l); } catch (e) { /* storage blocked: toggle still works for this view */ }
  }
  setLang(H.lang === 'ar' ? 'ar' : 'en');
  var btn = document.getElementById('langBtn');
  if (btn) btn.addEventListener('click', function () { setLang(H.lang === 'ar' ? 'en' : 'ar'); });
})();

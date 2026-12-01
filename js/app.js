/* =============================================================================
 * UNMU / أنمو landing: engine
 *   1. helpers + i18n            7. feature bento minis
 *   2. screening ladder (port)   8. zakat + DCA calculators
 *   3. wordmark (static + hero)  9. market pulse
 *   4. phone screens            10. experts, premium, FAQ
 *   5. hero                     11. reveals, counters, nav, Lenis
 *   6. screening demo           12. language switch + boot
 * ========================================================================== */
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const H = document.documentElement;
  const REDUCED = H.classList.contains('reduced');
  const NS = 'http://www.w3.org/2000/svg';
  const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
  const lerp = (a, b, t) => a + (b - a) * t;
  const easeOut = (t) => 1 - Math.pow(1 - t, 3);
  const easeOutQ = (t) => 1 - Math.pow(1 - t, 4);
  const easeInOut = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);
  const svgEl = (tag, attrs = {}, parent) => { const e = document.createElementNS(NS, tag); for (const k in attrs) e.setAttribute(k, attrs[k]); if (parent) parent.appendChild(e); return e; };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const fmt = (s, o) => String(s).replace(/\{(\w+)\}/g, (_, k) => (o[k] ?? ''));
  const money = (v, d = 0) => '$' + Number(v).toLocaleString('en-US', { minimumFractionDigits: d, maximumFractionDigits: d });
  const pct = (v, d = 1) => Number(v).toFixed(d) + '%';
  const ltr = (s) => `<bdi dir="ltr">${s}</bdi>`;

  /* ======================================================== 1. i18n */
  let LANG = H.lang === 'ar' ? 'ar' : 'en';
  const get = (o, p) => p.split('.').reduce((x, k) => (x == null ? x : x[k]), o);
  const T = (p) => { const v = get(I18N[LANG], p); return v == null ? (get(I18N.en, p) ?? '') : v; };
  // numbers (with $ and %) read left to right inside Arabic sentences
  const numWrap = (html) => String(html).replace(/(^|[\s(«“>=])(\$?\d[\d.,]*(?:\s?[–-]\s?\d[\d.,]*)?%?)(?![^<]*>)/g, '$1<bdi>$2</bdi>');
  function applyStatic() {
    $$('[data-i18n]').forEach((el) => { const v = T(el.dataset.i18n); if (/\d/.test(v)) el.innerHTML = `<span>${numWrap(esc(v))}</span>`; else el.textContent = v; });
    $$('[data-i18n-html]').forEach((el) => { el.innerHTML = numWrap(T(el.dataset.i18nHtml)); });
    $$('[data-i18n-aria]').forEach((el) => el.setAttribute('aria-label', T(el.dataset.i18nAria)));
    document.title = T('meta.title');
    const md = $('meta[name="description"]'); if (md) md.content = T('meta.description');
  }

  /* ======================================================== 2. the screening ladder
   * A line-by-line port of backend/internal/shariah/screener.go (Screen) with
   * rules.go DefaultThresholds: DebtFail 33, DebtWarn 30, DebtPass 20, DebtGood 10,
   * HaramFail 10, HaramWarn 5, HaramPass 3, HaramGood 1. Debt ratio = total debt / total assets.
   */
  const TH = { DebtFail: 33, DebtWarn: 30, DebtPass: 20, DebtGood: 10, HaramFail: 10, HaramWarn: 5, HaramPass: 3, HaramGood: 1 };
  function screen(s) {
    if (s.activity) return { status: 'haram', grade: 'F', stop: 0 };
    const d = s.debt, h = s.inc;
    if (d > TH.DebtFail) return { status: 'haram', grade: 'F', stop: 1 };
    if (h > TH.HaramFail) return { status: 'haram', grade: 'F', stop: 2 };
    if (d > TH.DebtWarn || h > TH.HaramWarn) return { status: 'mixed', grade: 'D', warn: d > TH.DebtWarn ? 1 : 2 };
    if (d > TH.DebtPass || h > TH.HaramPass) return { status: 'halal', grade: 'C' };
    if (d > TH.DebtGood || h > TH.HaramGood) return { status: 'halal', grade: 'B' };
    return { status: 'halal', grade: 'A' };
  }
  // Invented companies (illustrative only). Colours are logo placeholders, not status.
  const STOCKS = {
    NKHL: { sector: 'food', region: 'GCC', debt: 14.2, inc: 2.1, c: '#2E5E4E', px: 42.18, ch: 1.12 },
    SDRA: { sector: 'pharma', region: 'MENA', debt: 8.6, inc: 0.7, c: '#4B5BA6', px: 67.40, ch: 0.54 },
    BARQ: { sector: 'telecom', region: 'MENA', debt: 31.4, inc: 1.2, c: '#9A5B2E', px: 18.92, ch: -0.83 },
    BRVO: { sector: 'brewery', region: 'EU', activity: 'alcohol', c: '#7A3B4F', px: 23.10, ch: 0.21 },
    SAFA: { sector: 'solar', region: 'US', debt: 22.5, inc: 3.8, c: '#B07A1E', px: 31.75, ch: 2.34 },
    SAHB: { sector: 'cloud', region: 'US', debt: 4.1, inc: 0.3, c: '#1F4E79', px: 128.60, ch: 1.48 },
    RMAL: { sector: 'estate', region: 'GCC', debt: 27.9, inc: 1.9, c: '#6D5A3F', px: 9.84, ch: -0.40 },
    DANA: { sector: 'logistics', region: 'GCC', debt: 12.3, inc: 0.8, c: '#2F6F7A', px: 15.36, ch: 0.66 },
    KYRA: { sector: 'robotics', region: 'ASIA', debt: 6.2, inc: 0.4, c: '#3C3F58', px: 54.02, ch: 3.05 },
    MOSO: { sector: 'textiles', region: 'ASIA', debt: 18.9, inc: 2.6, c: '#8C4A6B', px: 7.45, ch: -1.20 },
    LWEI: { sector: 'autos', region: 'CN', debt: 24.1, inc: 2.2, c: '#5E3A2A', px: 12.90, ch: 0.95 },
    QHEF: { sector: 'food', region: 'CN', debt: 9.5, inc: 0.9, c: '#40704A', px: 5.62, ch: 0.18 },
    NORD: { sector: 'health', region: 'EU', debt: 11.8, inc: 1.4, c: '#35607F', px: 88.30, ch: -0.27 },
  };
  for (const k in STOCKS) STOCKS[k].res = screen(STOCKS[k]);
  const stName = (k) => T('names.' + k) || k;
  const stSector = (k) => T('sectors.' + STOCKS[k].sector);
  const stLabel = (st) => T('ph.' + st);
  const GRADE_FILL = { A: 1, B: 0.8, C: 0.6, D: 0.4, F: 0.18 };
  const GRADE_COL = { A: '#10B981', B: '#84CC16', C: '#F59E0B', D: '#FB923C', F: '#EF4444' };

  /* ======================================================== 3. wordmark */
  const WM = window.UNMU_WORDMARK;
  const TEAL = '#00B7B7';
  const ARC = { cx: 1710, cy: 630 };
  const wedge = (a0, a1, R = 470) => {
    const p = (a) => [ARC.cx + R * Math.cos((a * Math.PI) / 180), ARC.cy + R * Math.sin((a * Math.PI) / 180)];
    const [x0, y0] = p(a0), [x1, y1] = p(a1);
    return `M${ARC.cx} ${ARC.cy}L${x0.toFixed(1)} ${y0.toFixed(1)}A${R} ${R} 0 ${a1 - a0 > 180 ? 1 : 0} 1 ${x1.toFixed(1)} ${y1.toFixed(1)}Z`;
  };
  let uid = 0;
  function buildWord(svg, { latin = '#000', animated = false } = {}) {
    svg.innerHTML = '';
    const id = 'wm' + ++uid;
    const defs = svgEl('defs', {}, svg);
    const w = { dots: [], latin: [] };
    let inkMask = null, overMask = null;
    if (animated) {
      // right-to-left ink reveal: a soft-edged gradient that slides across the word
      const lg = svgEl('linearGradient', { id: id + 'g', gradientUnits: 'userSpaceOnUse', x1: 0, x2: 0, y1: 0, y2: 0 }, defs);
      svgEl('stop', { offset: 0, 'stop-color': '#000' }, lg); svgEl('stop', { offset: 1, 'stop-color': '#fff' }, lg);
      const m = svgEl('mask', { id: id + 'm', maskUnits: 'userSpaceOnUse', x: 0, y: 0, width: 2200, height: 900 }, defs);
      svgEl('rect', { x: 0, y: 0, width: 2200, height: 900, fill: `url(#${id}g)` }, m);
      w.grad = lg; inkMask = `url(#${id}m)`; overMask = inkMask;
      const floor = svgEl('clipPath', { id: id + 'f' }, defs); svgEl('rect', { x: 1500, y: 0, width: 700, height: WM.blocks.bbox[3] + 0.5 }, floor);
      const wc = svgEl('clipPath', { id: id + 'w' }, defs); w.wedge = svgEl('path', { d: wedge(-80, 5) }, wc);
      const gb = svgEl('g', { 'clip-path': `url(#${id}f)` }, svg);
      w.blocks = svgEl('path', { d: WM.blocks.d, fill: TEAL }, gb);
      const ga = svgEl('g', { 'clip-path': `url(#${id}w)` }, svg);
      w.arch = svgEl('path', { d: WM.arch.d, fill: TEAL }, ga);
    } else {
      svgEl('path', { d: WM.blocks.d, fill: TEAL }, svg);
      svgEl('path', { d: WM.arch.d, fill: TEAL }, svg);
    }
    const ink = svgEl('g', inkMask ? { mask: inkMask } : {}, svg);
    svgEl('path', { d: WM.body.d, fill: TEAL }, ink);
    svgEl('path', { d: WM.alef.d, fill: TEAL }, ink);
    WM.dots.forEach((p) => w.dots.push({ el: svgEl('path', { d: p.d, fill: TEAL }, svg), x: (p.bbox[0] + p.bbox[2]) / 2 }));
    WM.latin.forEach((p) => w.latin.push(svgEl('path', { d: p.d, fill: latin }, svg)));
    const ov = svgEl('g', overMask ? { mask: overMask } : {}, svg);
    WM.overlay.forEach((p) => svgEl('path', { d: p.d, fill: TEAL }, ov));
    return w;
  }
  // t in seconds. The Arabic ink writes right to left, the Latin serif letters settle onto the baseline.
  const SWEEP = { t0: 0.62, dur: 1.3, x0: 1720, x1: 20 };
  function poseWord(w, t) {
    const k1 = easeOutQ(clamp(t / 0.8)), k2 = easeOutQ(clamp((t - 0.12) / 0.8));
    w.blocks.setAttribute('transform', `translate(0 ${((1 - Math.min(k1, k2 + 0.15)) * 140).toFixed(2)})`);
    w.blocks.style.opacity = clamp(k1 * 2).toFixed(3);
    w.wedge.setAttribute('d', wedge(-80, -80 + 85 * easeInOut(clamp((t - 0.3) / 0.85))));
    const ks = easeInOut(clamp((t - SWEEP.t0) / SWEEP.dur));
    const X = lerp(SWEEP.x0, SWEEP.x1, ks);
    w.grad.setAttribute('x1', (X - 90).toFixed(1)); w.grad.setAttribute('x2', (X + 90).toFixed(1));
    // the time at which the ink edge passes a given x
    const tAt = (x) => { const target = clamp((SWEEP.x0 - x) / (SWEEP.x0 - SWEEP.x1)); let lo = 0, hi = 1; for (let i = 0; i < 18; i++) { const m = (lo + hi) / 2; if (easeInOut(m) < target) lo = m; else hi = m; } return SWEEP.t0 + lo * SWEEP.dur; };
    w.dots.forEach((d) => {
      if (d.t == null) d.t = tAt(d.x) + 0.1;
      const k = easeOut(clamp((t - d.t) / 0.45));
      d.el.style.opacity = k.toFixed(3);
      d.el.setAttribute('transform', `translate(0 ${((1 - k) * -26).toFixed(2)})`);
    });
    w.latin.forEach((p, i) => {
      const k = clamp((t - 1.3 - i * 0.1) / 0.75);
      const e = easeOutQ(k);
      p.setAttribute('transform', `translate(0 ${((1 - e) * -84).toFixed(2)})`);
      p.style.opacity = clamp(k * 2.6).toFixed(3);
    });
  }
  function buildStaticWords() {
    $$('svg[data-wordmark]').forEach((svg) => buildWord(svg, { latin: svg.hasAttribute('data-invert') ? '#FFFFFF' : '#000' }));
  }

  /* ======================================================== 4. phone screens */
  const IC = {
    back: '<svg viewBox="0 0 16 16"><path d="M10 3 5 8l5 5"/></svg>',
    bell: '<svg viewBox="0 0 16 16"><path d="M4 11V7a4 4 0 0 1 8 0v4l1.2 1.5H2.8zM6.5 14h3"/></svg>',
    star: '<svg viewBox="0 0 16 16"><path d="m8 2 1.8 3.8 4.1.5-3 2.8.8 4.1L8 11.2 4.3 13.2l.8-4.1-3-2.8 4.1-.5z"/></svg>',
    check: '<svg viewBox="0 0 16 16"><path d="M3.5 8.5 6.5 11.5 12.5 4.5"/></svg>',
    x: '<svg viewBox="0 0 16 16"><path d="m4.5 4.5 7 7m0-7-7 7"/></svg>',
    bang: '<svg viewBox="0 0 16 16"><path d="M8 3.5v5.5M8 12.2v.3"/></svg>',
    search: '<svg viewBox="0 0 16 16"><circle cx="7" cy="7" r="4.2"/><path d="m10.2 10.2 3 3"/></svg>',
    play: '<svg viewBox="0 0 10 10"><path d="M1.5 1v8L9 5z"/></svg>',
    verified: '<svg viewBox="0 0 16 16"><path fill="#00B7B7" d="m8 1 1.8 1.3 2.2-.1.7 2.1 1.8 1.3-.7 2.1.7 2.1-1.8 1.3-.7 2.1-2.2-.1L8 15l-1.8-1.3-2.2.1-.7-2.1-1.8-1.3.7-2.1-.7-2.1 1.8-1.3.7-2.1 2.2.1z"/><path d="m5.3 8.2 1.8 1.8 3.6-3.8" fill="none" stroke="#fff" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
    crown: '<svg viewBox="0 0 16 16"><path d="M2 12.5h12l1-8-4 3L8 2.5 5 7.5l-4-3z"/></svg>',
    people: '<svg viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.2"/><path d="M3.5 19c.6-3.2 2.8-5 5.5-5s4.9 1.8 5.5 5"/><circle cx="17" cy="9" r="2.4"/><path d="M16 14.2c2.2.1 3.9 1.6 4.4 4.3"/></svg>',
  };
  const TABS = [
    ['discover', '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/></svg>'],
    ['indexes', '<svg viewBox="0 0 24 24"><path d="M5 20V11M12 20V5M19 20v-6"/></svg>'],
    ['social', '<svg viewBox="0 0 24 24"><circle cx="9" cy="9" r="3"/><circle cx="17" cy="10" r="2.3"/><path d="M3.5 19c.6-3 2.8-4.6 5.5-4.6s4.9 1.6 5.5 4.6M15.5 14.6c2.2 0 3.8 1.4 4.3 3.9"/></svg>'],
    ['feed', '<svg viewBox="0 0 24 24"><rect x="4" y="4" width="16" height="7" rx="2"/><rect x="4" y="14" width="16" height="6" rx="2"/></svg>'],
    ['profile', '<svg viewBox="0 0 24 24"><circle cx="12" cy="8.5" r="3.5"/><path d="M5 20c.8-3.6 3.6-5.5 7-5.5s6.2 1.9 7 5.5"/></svg>'],
  ];
  const statusBar = () => '<div class="sb"><span>9:41</span><span class="sb-ic"><i style="width:17px;height:10px;border-radius:2px;opacity:.9"></i><i style="width:15px;height:10px;border-radius:5px 5px 2px 2px;opacity:.9"></i><i style="width:24px;height:11px;border-radius:3.5px"></i></span></div>';
  const tabBar = (on) => `<nav class="tabbar">${TABS.map(([k, s]) => `<span class="tab${k === on ? ' on' : ''}">${s}<span>${esc(T('ph.' + k))}</span></span>`).join('')}</nav><i class="home-ind"></i>`;
  const logoC = (k, cls = '') => `<span class="logo-c ${cls}" style="background:${STOCKS[k].c}">${k[0]}</span>`;
  const badgeSt = (st, g) => `<span class="badge-st st-${st}"><i></i>${esc(stLabel(st))} · ${esc(T('ph.grade'))} ${ltr(g)}</span>`;
  function ring(g, anim = true) {
    const C = 2 * Math.PI * 32;
    const off = C * (1 - GRADE_FILL[g]);
    return `<span class="ring" data-off="${off.toFixed(2)}"><svg viewBox="0 0 74 74"><circle class="trk" cx="37" cy="37" r="32"/><circle class="val" cx="37" cy="37" r="32" stroke="${GRADE_COL[g]}" stroke-dasharray="${C.toFixed(2)}" stroke-dashoffset="${anim ? C.toFixed(2) : off.toFixed(2)}"/></svg><b>${g}</b></span>`;
  }
  const fillRings = (root) => $$('.ring[data-off]', root).forEach((r) => { const c = $('.val', r); if (c) c.setAttribute('stroke-dashoffset', r.dataset.off); });

  function renderStockScreen(el, k, animRing) {
    const s = STOCKS[k], r = s.res;
    el.innerHTML = `${statusBar()}
      <div class="appbar"><span class="ab-btn back">${IC.back}</span><h4>${esc(T('ph.stockTitle'))}</h4><span class="ab-btn">${IC.bell}</span></div>
      <div class="sd">
        <div class="sd-head">${logoC(k)}<div><div class="sd-name">${esc(stName(k))}</div><div class="sd-tk">${k} • ${esc(stSector(k))}</div></div><span class="sd-follow">${esc(T('ph.following'))}</span></div>
        <div class="gcard">${ring(r.grade, animRing)}<div class="g-meta">${badgeSt(r.status, r.grade)}<p>${esc(T('ph.assessment'))}</p></div></div>
        <p class="sec-lab">${esc(T('ph.keyMetrics'))}</p>
        <div class="checks">
          <div class="ck"><span class="ck-i">${IC.check}</span><div><div class="ck-l">${esc(T('ph.activity'))}</div><div class="ck-s">${esc(stSector(k))}</div></div><span class="ck-v">${esc(T('ph.permissible'))}</span></div>
          <div class="ck"><span class="ck-i">${IC.check}</span><div><div class="ck-l">${esc(T('ph.debtRatio'))}</div><div class="ck-s">${numWrap(esc(T('ph.limit30')))}</div></div><span class="ck-v">${pct(s.debt)}</span></div>
          <div class="ck"><span class="ck-i">${IC.check}</span><div><div class="ck-l">${esc(T('ph.haramIncome'))}</div><div class="ck-s">${numWrap(esc(T('ph.limit5')))}</div></div><span class="ck-v">${pct(s.inc)}</span></div>
        </div>
        <div class="pur"><div><span>${esc(T('ph.purification'))}</span><small>${fmt(esc(T('ph.purifyLine')), { v: ltr(pct(s.inc, 2)) })}</small></div><b>${pct(s.inc, 2)}</b></div>
      </div>${tabBar('discover')}`;
  }
  const WATCH = [['SAHB', 60], ['NKHL', 180], ['SAFA', 120], ['DANA', 250]];
  function watchTotal() { return WATCH.reduce((a, [k, n]) => a + STOCKS[k].px * n, 0); }
  function watchRows(list) {
    return list.map(([k, n]) => { const s = STOCKS[k]; return `<div class="row-s">${logoC(k)}<div style="min-width:0"><div class="rs-n">${esc(stName(k))}</div><div class="rs-t" dir="ltr">${k} · ${n} × ${money(s.px, 2)}</div></div><div class="rs-r"><b style="font:600 12.5px/1 var(--f-num)" dir="ltr">${money(s.px * n, 0)}</b><span class="gb g-${s.res.grade}">${s.res.grade}</span></div></div>`; }).join('');
  }
  function renderWatchScreen(el) {
    el.innerHTML = `${statusBar()}
      <div class="appbar"><h4 style="font-size:20px">${esc(T('ph.myWatchlist'))}</h4><span class="ab-btn">${IC.bell}</span></div>
      <div class="wl"><div class="wl-total"><span>${esc(T('ph.total'))}</span><b>${money(watchTotal(), 2)}</b><em dir="ltr">+1.24% ${esc(T('feat.today'))}</em></div>
      <div class="list-card" style="margin-top:12px">${watchRows(WATCH)}</div></div>${tabBar('discover')}`;
  }

  /* ======================================================== 5. hero */
  const logoSvg = `<svg viewBox="1590 230 540 420"><path fill="${TEAL}" d="${WM ? WM.blocks.d : ''}"/><path fill="${TEAL}" d="${WM ? WM.arch.d : ''}"/></svg>`;
  function notifCard(kind, k, v) {
    const title = kind === 'status' ? T('ph.statusChanged') : T('ph.purifChanged');
    const body = kind === 'status' ? T('ph.notifBody') : T('ph.purifBody');
    return `<div class="n-card"><span class="n-ic">${logoSvg}</span><div class="n-top"><span>${esc(T('ph.notifApp'))}</span><span>${esc(T('ph.now'))}</span></div><div class="n-title">${esc(title)}</div><div class="n-body">${fmt(esc(body), { t: `<b>${ltr(k)}</b>`, v: `<b>${ltr(v)}</b>` })}</div></div>`;
  }
  function renderHero(first) {
    renderStockScreen($('#phHero'), 'NKHL', first && !REDUCED);
    $('#heroNotif').innerHTML = `<div class="glass">${notifCard('status', 'BARQ', pct(STOCKS.BARQ.debt))}</div>`;
    $('#heroFloat').innerHTML = `<div class="glass fc"><div class="fc-h"><span>${esc(T('hero.zkT'))}</span><span class="pill pill-teal" style="height:22px;font-size:11px">2.5%</span></div><div class="fc-v" dir="ltr">${money(250, 2)}</div><div class="fc-s">${fmt(numWrap(esc(T('hero.zkS'))), { a: ltr(money(10000)) })}</div><div class="fc-bar"><i></i></div></div>`;
    if (!first || REDUCED) fillRings($('#phHero'));
  }
  let heroWord = null;
  function heroIntro() {
    heroWord = buildWord($('#heroWord'), { animated: true });
    const stage = $('#heroStage');
    const hin = $$('.h-in');
    if (REDUCED) { poseWord(heroWord, 99); hin.forEach((e) => e.classList.add('on')); stage.classList.add('on', 'on2', 'on3'); fillRings(stage); return; }
    poseWord(heroWord, 0);
    const t0 = performance.now();
    hin.forEach((e, i) => setTimeout(() => e.classList.add('on'), 380 + i * 90));
    setTimeout(() => { stage.classList.add('on'); setTimeout(() => fillRings(stage), 350); }, 520);
    setTimeout(() => stage.classList.add('on2'), 1500);
    setTimeout(() => stage.classList.add('on3'), 1850);
    const step = (now) => { const t = (now - t0) / 1000; poseWord(heroWord, t); if (t < 2.7) requestAnimationFrame(step); else poseWord(heroWord, 99); };
    requestAnimationFrame(step);
  }
  // phone tilts a few degrees toward the pointer
  function heroTilt() {
    if (REDUCED || !matchMedia('(pointer: fine)').matches) return;
    const hero = $('.hero'), tilt = $('#heroTilt');
    let tx = 0, ty = 0, cx = 0, cy = 0, raf = 0;
    const loop = () => { cx = lerp(cx, tx, 0.08); cy = lerp(cy, ty, 0.08); tilt.style.transform = `rotateY(${cx.toFixed(2)}deg) rotateX(${cy.toFixed(2)}deg)`; raf = Math.abs(cx - tx) + Math.abs(cy - ty) > 0.01 ? requestAnimationFrame(loop) : 0; };
    hero.addEventListener('pointermove', (e) => { const r = hero.getBoundingClientRect(); if (!r.width || !r.height) return; tx = ((e.clientX - r.left) / r.width - 0.5) * 9; ty = -((e.clientY - r.top) / r.height - 0.5) * 6; if (!raf) raf = requestAnimationFrame(loop); });
    hero.addEventListener('pointerleave', () => { tx = 0; ty = 0; if (!raf) raf = requestAnimationFrame(loop); });
  }

  /* proof strip regions */
  const REGION_KEYS = ['GCC', 'MENA', 'US', 'EU', 'ASIA', 'CN', 'GLOBAL'];
  function renderRegions() {
    $('#regionList').innerHTML = T('proof.regions').map((n, i) => `<span class="rg"><code>${REGION_KEYS[i]}</code>${esc(n)}</span>`).join('');
  }

  /* ======================================================== 6. screening demo */
  const SAMPLES = ['SDRA', 'NKHL', 'BARQ', 'BRVO'];
  const demo = { k: 'SDRA', ran: false, timers: [], busy: false };
  function renderSampleSeg() {
    const seg = $('#sampleSeg');
    seg.innerHTML = SAMPLES.map((k) => `<button type="button" data-k="${k}" aria-pressed="${k === demo.k}" aria-selected="${k === demo.k}">${esc(T('screen.ex' + STOCKS[k].res.grade))}</button>`).join('') + '<i class="seg-knob"></i>';
    placeKnob(seg);
  }
  function placeKnob(seg) {
    const on = $('[aria-selected="true"]', seg), knob = $('.seg-knob', seg);
    if (!on || !knob) return;
    const r = seg.getBoundingClientRect(), b = on.getBoundingClientRect();
    if (!r.width) return;
    knob.style.width = b.width + 'px'; knob.style.transform = `translateX(${(b.left - r.left).toFixed(1)}px)`;
  }
  function renderLadder(active) {
    $('#ladder').innerHTML = ['A', 'B', 'C', 'D', 'F'].map((g) => `<div class="lad${g === active ? ' on' : ''}"><b style="background:${GRADE_COL[g]}">${g}</b><p>${numWrap(esc(T('screen.g' + g)))}</p></div>`).join('');
  }
  function checkRows(k) {
    const s = STOCKS[k];
    return [
      { lab: T('screen.r1t'), sub: stSector(k), val: s.activity ? T(s.activity) : T('ph.permissible'), meter: null },
      { lab: T('screen.r2t'), sub: T('ph.limit30'), val: s.activity ? '' : pct(s.debt), meter: s.activity ? null : { v: s.debt, max: 50, p1: 30, p2: 33 } },
      { lab: T('screen.r3t'), sub: T('ph.limit5'), val: s.activity ? '' : pct(s.inc), meter: s.activity ? null : { v: s.inc, max: 15, p1: 5, p2: 10 } },
    ];
  }
  function rowOutcome(k, i) {
    const s = STOCKS[k], r = s.res;
    if (i === 0) return s.activity ? 'bad' : 'ok';
    if (r.stop != null && i > r.stop) return 'skip';
    if (r.stop === i) return 'bad';
    if (i === 1) return s.debt > TH.DebtWarn ? 'mid' : 'ok';
    return s.inc > TH.HaramWarn ? 'mid' : 'ok';
  }
  function verdictLine(k) {
    const s = STOCKS[k], r = s.res;
    if (r.status === 'halal') return `${esc(T('screen.purify'))} <b>${ltr(pct(s.inc, 2))}</b> ${esc(T('screen.ofDividends'))}`;
    if (r.status === 'mixed') return fmt(esc(T(r.warn === 1 ? 'screen.vMixedDebt' : 'screen.vMixedInc')), { v: `<b>${ltr(pct(r.warn === 1 ? s.debt : s.inc))}</b>` });
    if (r.stop === 0) return fmt(esc(T('screen.vHaramAct')), { v: `<b>${esc(T(s.activity))}</b>` });
    return fmt(esc(T(r.stop === 1 ? 'screen.vHaramDebt' : 'screen.vHaramInc')), { v: `<b>${ltr(pct(r.stop === 1 ? s.debt : s.inc))}</b>` });
  }
  function renderCheckCard(k, instant) {
    const s = STOCKS[k], rows = checkRows(k);
    const card = $('#checkCard');
    card.innerHTML = `<div class="cc-head">${logoC(k)}<div><div class="cc-name">${esc(stName(k))}</div><div class="cc-meta"><bdi dir="ltr">${k}</bdi> · ${esc(stSector(k))}</div></div><span class="cc-tag">${esc(T('hero.demo'))}</span></div>
      <div class="cc-rows">${rows.map((r, i) => `<div class="cr idle" data-i="${i}"><span class="cr-i"><svg viewBox="0 0 16 16"><path d="M3.5 8.5 6.5 11.5 12.5 4.5"/></svg></span><div><div class="cr-l">${esc(r.lab)}</div><div class="cr-s">${numWrap(esc(r.sub))}</div></div><div class="cr-v"><span dir="ltr">${esc(r.val)}</span><small></small></div>${r.meter ? `<div class="meter" style="--p1:${(r.meter.p1 / r.meter.max) * 100}%;--p2:${(r.meter.p2 / r.meter.max) * 100}%"><i></i></div>` : ''}</div>`).join('')}</div>
      <div class="cc-foot wait">${ring(s.res.grade, true)}<div class="cc-verdict">${badgeSt(s.res.status, s.res.grade)}<p>${verdictLine(k)}</p></div></div>`;
    if (instant) finishRows(k, true);
  }
  const OUT_ICON = { ok: IC.check, mid: IC.bang, bad: IC.x };
  function setRow(k, i, out) {
    const row = $(`#checkCard .cr[data-i="${i}"]`); if (!row) return;
    const rows = checkRows(k);
    row.classList.remove('idle', 'run');
    const small = $('.cr-v small', row);
    if (out === 'skip') { row.classList.add('idle'); small.textContent = T('screen.notReached'); return; }
    row.classList.add(out, 'done');
    $('.cr-i', row).innerHTML = OUT_ICON[out].replace('<svg', '<svg style="stroke-dashoffset:0"');
    small.textContent = T(out === 'ok' ? 'screen.passed' : out === 'mid' ? 'screen.mixed' : 'screen.failed');
    const m = rows[i].meter; const dot = $('.meter i', row);
    if (m && dot) dot.style.left = (clamp(m.v / m.max) * 100).toFixed(1) + '%';
  }
  function finishRows(k) {
    for (let i = 0; i < 3; i++) setRow(k, i, rowOutcome(k, i));
    const foot = $('#checkCard .cc-foot'); foot.classList.remove('wait'); fillRings(foot);
    renderLadder(STOCKS[k].res.grade);
    $$('.rule').forEach((r) => r.classList.remove('act'));
  }
  function runDemo(k) {
    demo.timers.forEach(clearTimeout); demo.timers = [];
    demo.k = k; demo.ran = true;
    renderCheckCard(k, false); renderLadder(null);
    if (REDUCED) { finishRows(k); return; }
    const later = (ms, f) => demo.timers.push(setTimeout(f, ms));
    let t = 250;
    for (let i = 0; i < 3; i++) {
      const out = rowOutcome(k, i);
      if (out === 'skip') { later(t, () => setRow(k, i, 'skip')); continue; }
      later(t, () => { const row = $(`#checkCard .cr[data-i="${i}"]`); row.classList.remove('idle'); row.classList.add('run'); $$('.rule').forEach((r) => r.classList.toggle('act', +r.dataset.rule === i)); });
      t += 620;
      later(t, () => setRow(k, i, out));
      t += 160;
    }
    later(t + 120, () => finishRows(k));
  }
  function initDemo() {
    renderSampleSeg(); renderLadder(null); renderCheckCard(demo.k, false);
    $('#sampleSeg').addEventListener('click', (e) => { const b = e.target.closest('button[data-k]'); if (!b) return; $$('#sampleSeg button').forEach((x) => { x.setAttribute('aria-selected', x === b); x.setAttribute('aria-pressed', x === b); }); placeKnob($('#sampleSeg')); runDemo(b.dataset.k); });
    const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting && !demo.ran) { runDemo(demo.k); io.disconnect(); } }), { threshold: 0.45 });
    io.observe($('#checkCard'));
  }

  /* ======================================================== 7. feature bento */
  const bento = { div: 1200 };
  // Feature tiles are pictures of the app, not the app: no controls, no state changes.
  function renderDisc() {
    const el = $('#miniDisc');
    const list = ['NKHL', 'SDRA', 'SAHB'];
    el.innerHTML = `<p class="rg-tags">${REGION_KEYS.map((r) => esc(T('regionsShort.' + r))).join(' <i>·</i> ')}</p>
      <div class="shot disc-list">${list.map((k) => { const s = STOCKS[k]; return `<div class="row-s">${logoC(k)}<div style="min-width:0"><div class="rs-n">${esc(stName(k))}</div><div class="rs-t"><bdi dir="ltr">${k}</bdi> · ${esc(T('regionsShort.' + s.region))}</div></div><div class="rs-r" style="grid-auto-flow:column;align-items:center;gap:8px"><span class="badge-st st-${s.res.status}" style="height:22px;font-size:11px"><i></i>${esc(stLabel(s.res.status))}</span><span class="gb g-${s.res.grade}">${s.res.grade}</span></div></div>`; }).join('')}</div>`;
  }
  function renderAlerts() {
    $('#miniAlert').innerHTML = notifCard('status', 'BARQ', pct(STOCKS.BARQ.debt)) + notifCard('purif', 'RMAL', pct(STOCKS.RMAL.inc, 2));
  }
  function renderWatchMini() {
    $('#miniWatch').innerHTML = `<div class="shot"><div class="wl-total"><span>${esc(T('ph.total'))}</span><b>${money(watchTotal(), 2)}</b><em dir="ltr">+1.24% ${esc(T('feat.today'))}</em></div><div class="list-card">${watchRows(WATCH.slice(0, 2))}</div></div>`;
  }
  const PUR = [['NKHL', 0.45], ['SAFA', 0.35], ['RMAL', 0.2]];
  function purTotals() { return PUR.map(([k, w]) => ({ k, d: bento.div * w, r: STOCKS[k].inc, a: (bento.div * w * STOCKS[k].inc) / 100 })); }
  function renderPur() {
    const rows = purTotals(); const tot = rows.reduce((s, r) => s + r.a, 0);
    $('#miniPur').innerHTML = `<p class="pur-f">${numWrap(esc(T('feat.purFormula')))}</p>
      <div class="shot"><div class="pur-ex"><span>${esc(T('feat.purExample'))}</span><b dir="ltr">${money(bento.div)}</b></div>
      <div class="pur-rows">${rows.map((r) => `<div class="pur-row"><span>${esc(stName(r.k))}</span><span class="pr-r" dir="ltr">${pct(r.r, 2)}</span><span class="pr-v">${money(r.a, 2)}</span></div>`).join('')}</div>
      <div class="pur-tot"><span>${esc(T('feat.toDonate'))}</span><b>${money(tot, 2)}</b></div></div>`;
  }
  function gaugeSvg(id, big) {
    const seg = [['#EF4444', 0, 25], ['#F59E0B', 25, 45], ['#94A3B8', 45, 55], ['#84CC16', 55, 75], ['#10B981', 75, 100]];
    const R = 80, sw = big ? 14 : 13, P = (v, r = R) => { const a = Math.PI * (1 - v / 100); return [100 + r * Math.cos(a), 100 - r * Math.sin(a)]; };
    const arcs = seg.map(([c, a, b]) => { const [x0, y0] = P(a + 0.9), [x1, y1] = P(b - 0.9); return `<path d="M${x0.toFixed(2)} ${y0.toFixed(2)}A${R} ${R} 0 0 1 ${x1.toFixed(2)} ${y1.toFixed(2)}" stroke="${c}" stroke-width="${sw}" fill="none" stroke-linecap="butt" opacity="${big ? 0.95 : 0.9}"/>`; }).join('');
    const ticks = big ? [0, 25, 50, 75, 100].map((v) => { const [x0, y0] = P(v, 62), [x1, y1] = P(v, 66); return `<line x1="${x0.toFixed(1)}" y1="${y0.toFixed(1)}" x2="${x1.toFixed(1)}" y2="${y1.toFixed(1)}" stroke="rgba(255,255,255,.25)" stroke-width="1.2"/>`; }).join('') : '';
    const nc = big ? '#FFFFFF' : '#152033';
    return `<svg viewBox="4 6 192 104" id="${id}">${arcs}${ticks}<g class="needle" style="transform-box:view-box;transform:rotate(-90deg)"><path d="M100 100 L98 48 L100 40 L102 48Z" fill="${nc}"/><circle cx="100" cy="100" r="6.5" fill="${nc}"/><circle cx="100" cy="100" r="2.5" fill="${big ? '#111C2E' : '#fff'}"/></g></svg>`;
  }
  const FNG = { v: 62, prev: 58, week: 49, month: 41 };
  const fngLabel = (v) => T('market.s' + (v < 25 ? 0 : v < 45 ? 1 : v <= 55 ? 2 : v <= 75 ? 3 : 4));
  function renderFngMini() {
    $('#miniFng').innerHTML = `<div class="gauge-w">${gaugeSvg('gMini', false)}<div class="gauge-v"><b dir="ltr">${FNG.v}</b><span>${esc(fngLabel(FNG.v))}</span></div></div>
      <div class="fng-rows"><div>${esc(T('market.prev'))}<b>${FNG.prev}</b></div><div>${esc(T('market.week'))}<b>${FNG.week}</b></div><div>${esc(T('market.month'))}<b>${FNG.month}</b></div></div>`;
  }
  const setNeedle = (svg, v) => { const n = svg && $('.needle', svg); if (n) n.style.transform = `rotate(${((v / 100) * 180 - 90).toFixed(1)}deg)`; };
  function reelArt(i) {
    // abstract, calm posters (no photos): a rising line, bars, a ring, a candlestick row
    const arts = [
      '<svg class="pv-art" viewBox="0 0 100 80" preserveAspectRatio="none"><path d="M0 70 C20 62 28 66 40 50 S62 40 70 30 88 18 100 10" fill="none" stroke="#5EEAD4" stroke-width="2"/><path d="M0 70 C20 62 28 66 40 50 S62 40 70 30 88 18 100 10 V80 H0Z" fill="rgba(94,234,212,.15)"/></svg>',
      '<svg class="pv-art" viewBox="0 0 100 80" preserveAspectRatio="none"><g fill="rgba(165,180,252,.55)"><rect x="6" y="46" width="12" height="34" rx="2"/><rect x="26" y="34" width="12" height="46" rx="2"/><rect x="46" y="52" width="12" height="28" rx="2"/><rect x="66" y="22" width="12" height="58" rx="2"/><rect x="86" y="12" width="12" height="68" rx="2"/></g></svg>',
      '<svg class="pv-art" viewBox="0 0 100 80"><circle cx="50" cy="40" r="26" fill="none" stroke="rgba(253,230,138,.25)" stroke-width="7"/><circle cx="50" cy="40" r="26" fill="none" stroke="#FCD34D" stroke-width="7" stroke-dasharray="120 200" transform="rotate(-90 50 40)" stroke-linecap="round"/></svg>',
      '<svg class="pv-art" viewBox="0 0 100 80" preserveAspectRatio="none"><g stroke="#6EE7B7" stroke-width="1.5"><line x1="10" y1="20" x2="10" y2="60"/><line x1="30" y1="30" x2="30" y2="70"/><line x1="50" y1="15" x2="50" y2="50"/><line x1="70" y1="25" x2="70" y2="55"/><line x1="90" y1="8" x2="90" y2="40"/></g><g fill="#6EE7B7"><rect x="6" y="30" width="8" height="18"/><rect x="26" y="40" width="8" height="20"/><rect x="46" y="22" width="8" height="18"/><rect x="66" y="32" width="8" height="14"/><rect x="86" y="14" width="8" height="18"/></g></svg>',
    ];
    return arts[i % 4];
  }
  function renderExpMini() {
    const items = [['reel', 'reelTitle', 'pv1'], ['video', 'vidTitle', 'pv2'], ['article', 'artTitle', 'pv3'], ['community', 'comTitle', 'pv4']];
    $('#miniExp').innerHTML = `<div class="exp-row">${items.map(([kind, k, c], i) => `<div class="reel-th ${c}">${reelArt(i)}<small class="th-kind">${esc(T('experts.' + kind))}</small><span>${esc(T('experts.' + k))}</span></div>`).join('')}</div>`;
  }
  function renderLangMini() {
    const k = 'NKHL', s = STOCKS[k];
    const card = (lang, dark) => { const L = I18N[lang]; return `<figure class="lp-f"><div class="lp${dark ? ' dk' : ''}" dir="${lang === 'ar' ? 'rtl' : 'ltr'}" lang="${lang}"><div class="lp-h"><span>${esc(L.names[k])}</span><span class="gb g-${s.res.grade}">${s.res.grade}</span></div><div class="lp-r"><span>${esc(L.ph.debtRatio)}</span><b dir="ltr">${pct(s.debt)}</b></div><div class="lp-r"><span>${esc(L.ph.haramIncome)}</span><b dir="ltr">${pct(s.inc)}</b></div><div class="lp-r"><span>${esc(L.ph.purification)}</span><b dir="ltr">${pct(s.inc, 2)}</b></div><span class="badge-st st-halal" style="height:22px;font-size:10.5px;justify-self:start"><i></i>${esc(L.ph.halal)}</span></div><figcaption>${esc(T(dark ? 'feat.capAr' : 'feat.capEn'))}</figcaption></figure>`; };
    $('#miniLang').innerHTML = `<div class="lang-pair">${card('en', false)}${card('ar', true)}</div>`;
  }
  function initBento() {
    renderDisc(); renderAlerts(); renderWatchMini(); renderPur(); renderFngMini(); renderExpMini(); renderLangMini();
    onceVisible($('#miniFng'), () => setNeedle($('#gMini'), FNG.v));
  }

  /* ======================================================== 8. calculators */
  function tweenText(el, to, f, ms = 600) {
    if (!el) return;
    const from = el._v == null ? 0 : el._v; el._v = to;
    if (REDUCED || from === to) { el.textContent = f(to); return; }
    const t0 = performance.now(); cancelAnimationFrame(el._raf);
    const step = (now) => { const k = easeOut(clamp((now - t0) / ms)); el.textContent = f(lerp(from, to, k)); if (k < 1) el._raf = requestAnimationFrame(step); };
    el._raf = requestAnimationFrame(step);
  }
  const setRange = (r) => { const p = ((r.value - r.min) / (r.max - r.min)) * 100; r.style.setProperty('--v', p + '%'); };
  const Z = { cash: 25000, gold: 8000, shares: 12000, other: 5000 };
  const ZMAX = 250000;
  function renderZakat() {
    $('#zFields').innerHTML = Object.keys(Z).map((k) => `<div class="fld"><div class="fld-top"><label for="z_${k}">${esc(T('tools.' + k))}</label><span class="money"><span>$</span><input id="z_${k}" data-z="${k}" type="text" inputmode="decimal" value="${Z[k].toLocaleString('en-US')}"></span></div><input type="range" min="0" max="${ZMAX}" step="500" value="${Math.min(Z[k], ZMAX)}" data-zr="${k}" aria-label="${esc(T('tools.' + k))}"></div>`).join('');
    $$('#zFields input[type=range]').forEach(setRange);
    updZakat(true);
  }
  function updZakat(instant) {
    const tot = Object.values(Z).reduce((a, b) => a + b, 0);
    const f0 = (x) => money(Math.round(x)), f2 = (x) => money(x, 2);
    if (instant) { $('#zTotal')._v = tot; $('#zTotal').textContent = f0(tot); $('#zDue')._v = tot * 0.025; $('#zDue').textContent = f2(tot * 0.025); }
    else { tweenText($('#zTotal'), tot, f0); tweenText($('#zDue'), tot * 0.025, f2); }
    const cols = ['#00B7B7', '#4FCFC9', '#94E2DD', '#C9EFEC'];
    const bar = $('.z-bar');
    bar.innerHTML = Object.keys(Z).map((k, i) => `<i style="width:${tot ? ((Z[k] / tot) * 100).toFixed(2) : 0}%;background:${cols[i]}"></i>`).join('');
  }
  function initZakat() {
    renderZakat();
    const box = $('#zFields');
    box.addEventListener('input', (e) => {
      const t = e.target;
      if (t.dataset.zr) { Z[t.dataset.zr] = +t.value; setRange(t); const inp = $(`#z_${t.dataset.zr}`); inp.value = (+t.value).toLocaleString('en-US'); }
      else if (t.dataset.z) { const v = Math.min(parseFloat(t.value.replace(/[^\d.]/g, '')) || 0, 1e9); Z[t.dataset.z] = v; const r = $(`[data-zr="${t.dataset.z}"]`); r.value = Math.min(v, ZMAX); setRange(r); }
      updZakat(false);
    });
    box.addEventListener('focusout', (e) => { const t = e.target; if (t.dataset.z) t.value = Z[t.dataset.z].toLocaleString('en-US'); });
  }
  // DCA: the app's formula, FV of an annuity with monthly deposits (dca_calculator_screen.dart)
  const D = { m: 500, y: 15, r: 7 };
  const fv = (m, r, months) => { const i = r / 100 / 12; return i === 0 ? m * months : (m * (Math.pow(1 + i, months) - 1)) / i; };
  const NPTS = 61;
  const dcaSeries = () => { const v = [], inv = []; for (let j = 0; j < NPTS; j++) { const mo = (j / (NPTS - 1)) * D.y * 12; v.push(fv(D.m, D.r, mo)); inv.push(D.m * mo); } return { v, inv }; };
  let dcaCur = null, dcaRaf = 0;
  function renderDcaFields() {
    const f = (key, lab, min, max, step, val, show) => `<div class="fld"><div class="fld-top"><label for="d_${key}">${esc(T('tools.' + lab))}</label>${key === 'm' ? `<span class="money"><span>$</span><input id="d_m_in" data-dn="m" type="text" inputmode="decimal" value="${val.toLocaleString('en-US')}"></span>` : `<span class="val" id="d_${key}_v">${show}</span>`}</div><input id="d_${key}" type="range" min="${min}" max="${max}" step="${step}" value="${val}" data-d="${key}" aria-label="${esc(T('tools.' + lab))}"></div>`;
    $('#dFields').innerHTML = f('m', 'monthly', 50, 5000, 50, D.m) + f('y', 'years', 1, 40, 1, D.y, D.y) + f('r', 'ret', 0, 15, 0.5, D.r, D.r.toFixed(1) + '%');
    $$('#dFields input[type=range]').forEach(setRange);
  }
  const shortMoney = (v) => (v >= 1e6 ? '$' + (v / 1e6).toFixed(v >= 1e7 ? 0 : 1) + 'M' : v >= 1e3 ? '$' + Math.round(v / 1e3) + 'k' : '$' + Math.round(v));
  function niceMax(v) { if (v <= 0) return 1; const p = Math.pow(10, Math.floor(Math.log10(v))); const n = v / p; return (n <= 1 ? 1 : n <= 2 ? 2 : n <= 2.5 ? 2.5 : n <= 5 ? 5 : 10) * p; }
  function drawDca(s, yMax) {
    const box = $('#dChart'); const W = box.clientWidth, Hh = box.clientHeight;
    if (!W || !Hh) return; // zero-size viewport guard
    const padL = 46, padR = 8, padT = 10, padB = 24;
    const w = W - padL - padR, h = Hh - padT - padB;
    const X = (j) => padL + (j / (NPTS - 1)) * w, Y = (v) => padT + h - (v / yMax) * h;
    const line = (arr) => arr.map((v, j) => `${j ? 'L' : 'M'}${X(j).toFixed(1)} ${Y(v).toFixed(1)}`).join('');
    let svg = box._svg;
    if (!svg) {
      box.innerHTML = `<svg><defs><linearGradient id="dcaFill" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#00B7B7" stop-opacity=".24"/><stop offset="1" stop-color="#00B7B7" stop-opacity="0"/></linearGradient></defs><g class="grid"></g><g class="ax"></g><path class="area"/><path class="line-i"/><path class="line-v"/><g class="hov"><line/><circle r="4.5"/></g></svg><div class="tip"></div>`;
      svg = box._svg = $('svg', box);
    }
    svg.setAttribute('viewBox', `0 0 ${W} ${Hh}`);
    let g = '', ax = '';
    for (let i = 0; i <= 4; i++) { const v = (yMax / 4) * i, y = Y(v); g += `<line x1="${padL}" x2="${W - padR}" y1="${y.toFixed(1)}" y2="${y.toFixed(1)}"/>`; ax += `<text x="${padL - 8}" y="${(y + 4).toFixed(1)}" text-anchor="end">${shortMoney(v)}</text>`; }
    const yrs = D.y, stepY = yrs <= 10 ? 1 : yrs <= 20 ? 5 : 10;
    for (let yv = 0; yv <= yrs; yv += stepY) { if (yrs > 10 && yv === 0) continue; const x = padL + (yv / yrs) * w; ax += `<text x="${x.toFixed(1)}" y="${Hh - 6}" text-anchor="middle">${yv === 0 ? '0' : yv + 'y'}</text>`; }
    $('.grid', svg).innerHTML = g; $('.ax', svg).innerHTML = ax;
    const lv = line(s.v);
    $('.line-v', svg).setAttribute('d', lv);
    $('.area', svg).setAttribute('d', `${lv}L${X(NPTS - 1).toFixed(1)} ${Y(0).toFixed(1)}L${X(0).toFixed(1)} ${Y(0).toFixed(1)}Z`);
    $('.line-i', svg).setAttribute('d', line(s.inv));
    box._geo = { X, Y, padL, w, s };
  }
  function updDca(instant) {
    const target = dcaSeries(); const tMax = niceMax(target.v[NPTS - 1]);
    const endV = target.v[NPTS - 1], endI = target.inv[NPTS - 1];
    $('#dLabel').innerHTML = fmt(esc(T('tools.projected')), { n: numWrap(esc(T('years')(D.y))) });
    if (instant || REDUCED || !dcaCur) {
      dcaCur = { s: target, max: tMax }; drawDca(target, tMax);
      ['#dValue', '#dInv', '#dGain'].forEach((s, i) => { const v = [endV, endI, endV - endI][i]; $(s)._v = v; $(s).textContent = (i === 2 ? '+' : '') + money(Math.round(v)); });
      return;
    }
    tweenText($('#dValue'), endV, (x) => money(Math.round(x)));
    tweenText($('#dInv'), endI, (x) => money(Math.round(x)));
    tweenText($('#dGain'), endV - endI, (x) => '+' + money(Math.round(x)));
    const from = { v: dcaCur.s.v.slice(), inv: dcaCur.s.inv.slice(), max: dcaCur.max }; const t0 = performance.now();
    cancelAnimationFrame(dcaRaf);
    const step = (now) => {
      const k = easeOut(clamp((now - t0) / 520));
      const s = { v: from.v.map((v, j) => lerp(v, target.v[j], k)), inv: from.inv.map((v, j) => lerp(v, target.inv[j], k)) };
      const m = lerp(from.max, tMax, k); dcaCur = { s, max: m }; drawDca(s, m);
      if (k < 1) dcaRaf = requestAnimationFrame(step);
    };
    dcaRaf = requestAnimationFrame(step);
  }
  function initDca() {
    renderDcaFields(); updDca(true);
    $('#dFields').addEventListener('input', (e) => {
      const t = e.target;
      if (t.dataset.d) {
        D[t.dataset.d] = +t.value; setRange(t);
        if (t.dataset.d === 'm') $('#d_m_in').value = D.m.toLocaleString('en-US');
        if (t.dataset.d === 'y') $('#d_y_v').textContent = D.y;
        if (t.dataset.d === 'r') $('#d_r_v').textContent = D.r.toFixed(1) + '%';
      } else if (t.dataset.dn) { D.m = Math.min(parseFloat(t.value.replace(/[^\d.]/g, '')) || 0, 1e7); const r = $('#d_m'); r.value = clamp(D.m, 50, 5000); setRange(r); }
      updDca(false);
    });
    $('#dFields').addEventListener('focusout', (e) => { if (e.target.dataset.dn) e.target.value = D.m.toLocaleString('en-US'); });
    const box = $('#dChart');
    const hover = (clientX) => {
      const g = box._geo; if (!g) return; const r = box.getBoundingClientRect(); if (!r.width) return;
      const j = Math.round(clamp((clientX - r.left - g.padL) / g.w) * (NPTS - 1));
      const x = g.X(j), y = g.Y(g.s.v[j]);
      const hv = $('.hov', box); $('line', hv).setAttribute('x1', x); $('line', hv).setAttribute('x2', x); $('line', hv).setAttribute('y1', 8); $('line', hv).setAttribute('y2', box.clientHeight - 24);
      $('circle', hv).setAttribute('cx', x); $('circle', hv).setAttribute('cy', y);
      const yr = (j / (NPTS - 1)) * D.y;
      const tip = $('.tip', box); tip.innerHTML = `${money(Math.round(g.s.v[j]))} <span>· ${T('tools.yearAxis')} ${yr.toFixed(yr % 1 ? 1 : 0)}</span><br><span>${esc(T('tools.legendI'))} ${money(Math.round(g.s.inv[j]))}</span>`;
      tip.style.left = clamp(x, 90, box.clientWidth - 90) + 'px'; tip.style.top = Math.max(0, y - 58) + 'px';
    };
    box.addEventListener('pointermove', (e) => hover(e.clientX));
    box.addEventListener('pointerdown', (e) => { box.classList.add('touch'); hover(e.clientX); });
    box.addEventListener('pointerleave', () => box.classList.remove('touch'));
    new ResizeObserver(() => { if (dcaCur) drawDca(dcaCur.s, dcaCur.max); }).observe(box);
  }

  /* ======================================================== 9. market pulse */
  const IDX = [
    ['SPY', 'iSPY', 'benchmarks', 5612.4, 0.62, 11], ['QQQ', 'iQQQ', 'benchmarks', 19874.15, 0.94, 23], ['DIA', 'iDIA', 'benchmarks', 41208.32, 0.21, 37],
    ['TNX', 'iTNX', 'macro', 4.18, -0.72, 41], ['CL', 'iCL', 'macro', 71.26, -1.12, 53], ['VIX', 'iVXX', 'health', 15.42, -3.1, 67],
  ];
  function rnd(seed) { let s = seed; return () => ((s = (s * 16807) % 2147483647) / 2147483647); }
  function sparkPath(seed, up) {
    const r = rnd(seed * 7919 + 13), n = 32, pts = []; let v = 50;
    for (let i = 0; i < n; i++) { v += (r() - 0.5) * 12 + (up ? 0.9 : -0.9); pts.push(v); }
    const mn = Math.min(...pts), mx = Math.max(...pts);
    const P = pts.map((p, i) => [(i / (n - 1)) * 200, 42 - ((p - mn) / (mx - mn || 1)) * 38]);
    const d = P.map(([x, y], i) => `${i ? 'L' : 'M'}${x.toFixed(1)} ${y.toFixed(1)}`).join('');
    let len = 0; for (let i = 1; i < P.length; i++) len += Math.hypot(P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]);
    return { d, len: Math.ceil(len) + 2, last: P[P.length - 1] };
  }
  function renderMarket() {
    $('#fngCard').innerHTML = `<div class="fng-h"><span>${esc(T('market.fng'))}</span><span class="illu">${esc(T('market.illu'))}</span></div>
      <div class="gauge-w">${gaugeSvg('gBig', true)}<div class="gauge-v"><b dir="ltr">${FNG.v}</b><span>${esc(fngLabel(FNG.v))}</span></div></div>
      <div class="fng-hist">${[['prev', FNG.prev], ['week', FNG.week], ['month', FNG.month]].map(([k, v]) => `<div><span>${esc(T('market.' + k))}</span><b><bdi dir="ltr">${v}</bdi><small>${esc(fngLabel(v))}</small></b></div>`).join('')}</div>`;
    $('#idxGrid').innerHTML = IDX.map(([sym, key, cat, val, ch, seed]) => {
      const up = ch >= 0, sp = sparkPath(seed, sym === 'VIX' || sym === 'TNX' || sym === 'CL' ? !up : up);
      const col = up ? '#34D399' : '#F87171';
      const v = sym === 'TNX' ? val.toFixed(2) + '%' : sym === 'CL' ? '$' + val.toFixed(2) : val.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
      return `<article class="idx" data-rv><span class="idx-cat">${esc(T('market.' + cat))}</span><span class="idx-n">${esc(T('market.' + key))}</span><span class="idx-sym">${sym}</span><div class="idx-v"><b>${v}</b><span class="chg ${up ? 'up' : 'dn'}">${up ? '+' : ''}${ch.toFixed(2)}%</span></div><div class="spark"><svg viewBox="0 0 200 46" preserveAspectRatio="none"><defs><linearGradient id="sg${sym}" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="${col}" stop-opacity=".22"/><stop offset="1" stop-color="${col}" stop-opacity="0"/></linearGradient></defs><path class="a" d="${sp.d}L200 46L0 46Z" fill="url(#sg${sym})"/><path class="l" d="${sp.d}" stroke="${col}" style="--len:${sp.len}" vector-effect="non-scaling-stroke"/></svg></div></article>`;
    }).join('');
  }
  function initMarket() {
    renderMarket();
    onceVisible($('#fngCard'), () => setNeedle($('#gBig'), FNG.v));
  }

  /* ======================================================== 10. experts, premium, FAQ */
  function renderFeedScreen(el) {
    el.innerHTML = `${statusBar()}
      <div class="appbar"><h4 style="font-size:20px">${esc(T('ph.feed'))}</h4><span class="ab-btn">${IC.bell}</span></div>
      <div class="fd">
        <div class="fd-reel pv1">${reelArt(0)}<div class="fd-reel-t"><small>${esc(T('experts.reel'))} · <bdi dir="ltr">0:58</bdi></small><b>${esc(T('experts.reelTitle'))}</b><span class="fd-by"><i class="av" style="background:#2B7A78">${esc(T('experts.e1').replace(/^(Dr\.|د\.)\s*/, '').trim()[0])}</i>${esc(T('experts.e1'))} ${IC.verified}</span></div></div>
        <div class="fd-card"><small>${esc(T('experts.article'))} · ${numWrap(esc(T('experts.minRead')))}</small><b>${esc(T('experts.artTitle'))}</b><span class="fd-by"><i class="av" style="background:#4B5BA6">${esc(T('experts.e2')[0])}</i>${esc(T('experts.e2'))} ${IC.verified}</span></div>
        <div class="fd-card fd-com"><span class="com-ic">${IC.people}</span><div><small>${esc(T('experts.community'))}</small><b>${esc(T('experts.comTitle'))}</b></div></div>
      </div>${tabBar('feed')}`;
  }
  function renderExperts() {
    renderFeedScreen($('#phFeed'));
    const icons = ['<svg viewBox="0 0 24 24"><rect x="5" y="3.5" width="14" height="17" rx="2.5"/><path d="M8.5 8h7M8.5 12h7M8.5 16h4"/></svg>', IC.people, IC.verified];
    $('#expPoints').innerHTML = [1, 2, 3].map((n, i) => `<li><span class="bi">${icons[i]}</span><div><h3>${esc(T('experts.b' + n + 't'))}</h3><p>${numWrap(esc(T('experts.b' + n)))}</p></div></li>`).join('');
  }
  function initExperts() { renderExperts(); }
  function renderPlans() {
    const rows = T('premium.rows');
    const cell = (v) => (v === true ? `<span class="yes">${IC.check}</span>` : v === false ? `<span class="no" aria-label="${esc(T('premium.notIncluded'))}"></span>` : `<span class="txt">${esc(v)}</span>`);
    $('#plans').innerHTML = `
      <div class="pl-col pl-feat"><div class="pl-h"></div>${rows.map((r) => `<div><span>${numWrap(esc(r[0]))}</span></div>`).join('')}</div>
      <div class="pl-col pl-plan"><div class="pl-h"><span class="pl-name">${esc(T('premium.free'))}</span><span class="pl-price">${esc(T('premium.freeSub'))}</span></div>${rows.map((r) => `<div>${cell(r[1])}</div>`).join('')}</div>
      <div class="pl-col pl-plan pl-prem"><div class="pl-h"><span class="pl-name">${IC.crown}${esc(T('premium.prem'))}</span><span class="pl-bill">${esc(T('premium.plans'))}</span><span class="pl-price">${esc(T('premium.price'))}</span></div>${rows.map((r) => `<div>${cell(r[2])}</div>`).join('')}</div>`;
  }
  function initPremium() { renderPlans(); }
  let FAQ_OPEN = 0;
  function renderMethod() {
    $('#methodList').innerHTML = T('faq.m').map(([a, b]) => `<div><dt>${numWrap(esc(a))}</dt><dd>${numWrap(esc(b))}</dd></div>`).join('');
  }
  function renderFaq() {
    renderMethod();
    $('#faqList').innerHTML = T('faq.items').map(([q, a], i) => `<div class="qa${i === FAQ_OPEN ? ' open' : ''}" data-rv><button type="button" aria-expanded="${i === FAQ_OPEN}" aria-controls="qa${i}" id="qb${i}"><span>${esc(q)}</span><i class="pm" aria-hidden="true"></i></button><div class="qa-a" id="qa${i}" role="region" aria-labelledby="qb${i}"><div><p>${numWrap(esc(a))}</p></div></div></div>`).join('');
  }
  function initFaq() {
    renderFaq();
    $('#faqList').addEventListener('click', (e) => {
      const b = e.target.closest('.qa button'); if (!b) return;
      const qa = b.parentElement, i = $$('#faqList .qa').indexOf(qa), open = !qa.classList.contains('open');
      $$('#faqList .qa').forEach((x) => { x.classList.remove('open'); $('button', x).setAttribute('aria-expanded', 'false'); });
      if (open) { qa.classList.add('open'); b.setAttribute('aria-expanded', 'true'); FAQ_OPEN = i; } else FAQ_OPEN = -1;
    });
  }

  /* ======================================================== 11. reveals, counters, nav, scroll */
  function onceVisible(el, f, th = 0.35) {
    if (!el) return;
    if (REDUCED) { f(); return; }
    const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { f(); io.disconnect(); } }), { threshold: th });
    io.observe(el);
  }
  let rvIO = null;
  function observeReveals() {
    if (REDUCED) { $$('[data-rv]').forEach((e) => e.classList.add('in')); return; }
    if (!rvIO) rvIO = new IntersectionObserver((es) => {
      const vis = es.filter((e) => e.isIntersecting).sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top || a.boundingClientRect.left - b.boundingClientRect.left);
      vis.forEach((e, i) => { e.target.style.setProperty('--d', Math.min(i * 80, 480) + 'ms'); e.target.classList.add('in'); rvIO.unobserve(e.target); if (e.target.classList.contains('stat')) countUp(e.target); });
    }, { threshold: 0.12, rootMargin: '0px 0px -6% 0px' });
    $$('[data-rv]:not(.in)').forEach((e) => rvIO.observe(e));
  }
  function countUp(stat) {
    const b = $('.num[data-count]', stat); if (!b || b._done) return; b._done = true;
    const to = +b.dataset.count, suf = b.dataset.suffix || '';
    const t0 = performance.now();
    const step = (now) => { const k = easeOutQ(clamp((now - t0) / 1300)); b.textContent = Math.round(to * k).toLocaleString('en-US') + suf; if (k < 1) requestAnimationFrame(step); };
    requestAnimationFrame(step);
  }
  let lenis = null;
  function initScroll() {
    if (!REDUCED && window.Lenis) {
      try {
        lenis = new window.Lenis({ lerp: 0.1, wheelMultiplier: 1, smoothWheel: true });
        const raf = (t) => { lenis.raf(t); requestAnimationFrame(raf); };
        requestAnimationFrame(raf);
      } catch (e) { lenis = null; }
    }
    const nav = $('#nav');
    const onScroll = () => nav.classList.toggle('scrolled', (lenis ? lenis.scroll : scrollY) > 12);
    if (lenis) lenis.on('scroll', onScroll); else addEventListener('scroll', onScroll, { passive: true });
    onScroll();
    document.addEventListener('click', (e) => {
      const a = e.target.closest('a[href^="#"]'); if (!a) return;
      const id = a.getAttribute('href');
      if (id === '#') { e.preventDefault(); return; } // TODO(store links): placeholder hrefs
      const target = id === '#top' ? document.body : $(id); if (!target) return;
      e.preventDefault(); closeMenu();
      if (lenis) lenis.scrollTo(id === '#top' ? 0 : target, { offset: -72, duration: 1.2 });
      else window.scrollTo({ top: id === '#top' ? 0 : target.getBoundingClientRect().top + scrollY - 72, behavior: REDUCED ? 'auto' : 'smooth' });
    });
  }
  function closeMenu() { const b = $('#menuBtn'); b.setAttribute('aria-expanded', 'false'); $('#sheet').hidden = true; }
  function initMenu() {
    $('#menuBtn').addEventListener('click', () => { const open = $('#menuBtn').getAttribute('aria-expanded') !== 'true'; $('#menuBtn').setAttribute('aria-expanded', open); $('#sheet').hidden = !open; });
  }

  /* ======================================================== 12. language + boot */
  function renderAll(first) {
    applyStatic();
    renderHero(first); renderRegions();
    renderSampleSeg(); if (demo.ran) renderCheckCard(demo.k, true), finishRows(demo.k); else renderCheckCard(demo.k, false);
    if (!demo.ran) renderLadder(null);
    renderDisc(); renderAlerts(); renderWatchMini(); renderPur(); renderFngMini(); renderExpMini(); renderLangMini();
    renderZakat(); renderDcaFields(); updDca(true);
    renderMarket(); renderExperts(); renderPlans(); renderFaq();
    renderWatchScreen($('#phWatch'));
  }
  function setLang(l, animate) {
    if (l === LANG) return;
    const swap = () => {
      // keep the reader where they are: remember the section on screen and its offset
      const secs = $$('main > section, footer'); const anchor = secs.find((s) => s.getBoundingClientRect().bottom > 80) || secs[0];
      const before = anchor.getBoundingClientRect().top;
      LANG = l; H.lang = l; H.dir = l === 'ar' ? 'rtl' : 'ltr';
      try { localStorage.setItem('unmu.lang', l); } catch (e) {}
      try { const u = new URL(location.href); if (u.searchParams.has('lang')) { u.searchParams.set('lang', l); history.replaceState(null, '', u); } } catch (e) {}
      renderAll(false);
      // dynamic children are already revealed if their section was
      $$('[data-rv]').forEach((e) => { const sec = e.closest('section, footer'); if (sec && $('.in', sec)) e.classList.add('in'); });
      if (!demo.ran) {} // demo waits for its observer
      fillRings(document);
      setNeedle($('#gMini'), FNG.v); setNeedle($('#gBig'), FNG.v);
      $$('.idx').forEach((e) => e.classList.add('in'));
      observeReveals();
      const delta = anchor.getBoundingClientRect().top - before;
      if (Math.abs(delta) > 1) { if (lenis) lenis.scrollTo(lenis.scroll + delta, { immediate: true, force: true }); else scrollBy(0, delta); }
    };
    if (!animate || REDUCED) { swap(); return; }
    H.classList.add('swapping');
    setTimeout(() => { swap(); requestAnimationFrame(() => requestAnimationFrame(() => H.classList.remove('swapping'))); }, 230);
  }

  function boot() {
    if (!window.I18N || !WM) return;
    buildStaticWords();
    renderAll(true);
    heroIntro(); heroTilt();
    initDemo(); initBento(); initZakat(); initDca(); initMarket(); initExperts(); initPremium(); initFaq();
    renderWatchScreen($('#phWatch'));
    initScroll(); initMenu();
    observeReveals();
    // sparklines draw when the market section arrives
    onceVisible($('#idxGrid'), () => $$('.idx').forEach((e, i) => setTimeout(() => e.classList.add('in'), i * 80)), 0.2);
    $('#langBtn').addEventListener('click', () => setLang(LANG === 'ar' ? 'en' : 'ar', true));
    addEventListener('resize', () => { ['#sampleSeg'].forEach((s) => placeKnob($(s))); }, { passive: true });
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => ['#sampleSeg'].forEach((s) => placeKnob($(s))));
    window.__unmu = { setLang, runDemo, poseHero: (t) => heroWord && poseWord(heroWord, t), get lang() { return LANG; } };
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
})();

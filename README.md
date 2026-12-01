# UNMU / أنمو landing site (v2)

A static, bilingual (English / Arabic) landing page for UNMU, the halal stock screener and Islamic investing app.
There is no build step. The site is `index.html`, `css/styles.css`, `js/*.js`, `fonts/` and `assets/`.

## What's on the page
1. **Hero:** the animated wordmark. The stepped-arch mark rises, the Arabic ink «أنمو» writes right to left (its dots and diacritics drop in as the ink passes them), and the serif "unmu" settles onto the baseline. Beside it is a live HTML phone with the stock-detail screen: grade ring, "Halal · Grade B", the three checks with ratios, and purification. A status-change notification and a zakat card overlap the phone, and the phone tilts slightly with the pointer.
2. **Coverage strip:** 18,000+ listings screened (from `_app-source/SCREENING_COMPLETE.md`: 18,746), 6 regions plus Global, 3 checks and grades A–F.
3. **How screening works:** the three rules with their real thresholds. A worked stock card runs the checks one by one when it scrolls into view, and a "See an example" switch (Grade A / B / Mixed D / Haram F) replays it for another sample. The grade ladder A–F sits underneath.
4. **Feature tiles:** region coverage, status alerts, watchlist, a worked purification example, market sentiment, experts and reels, and Arabic/English. Each is a headline, a short description and a static picture of the app, with no controls.
5. **Tools ("Try it"):** zakat (2.5%) and DCA calculators, framed as estimates, with animated numbers and an area chart you can hover.
6. **Market pulse** (the one dark section): the Fear & Greed gauge and six index cards with sparklines, marked Illustrative.
7. **Experts and community:** an editorial feature with a phone screenshot of the Feed and three benefits (expert content, expert-led communities, the verified expert programme), plus one "Get the app" button.
8. **Premium:** a Free vs Premium table ("Monthly or annual", no prices) with one "Get the app" button.
9. **FAQ accordion** and a methodology summary card.
10. **Download** section with hand-drawn store badges, and the **footer** with the legal disclaimer.

**Website, not app.** Phone screens and tiles are pictures of the app: they have `pointer-events: none`, no hover states and no fake buttons. The only interactive parts are:
- nav links and the language toggle;
- the screening example switch;
- the two calculators;
- the FAQ;
- the download and "Get the app" links.

The screening logic in `js/app.js` (`screen()`) is a line-by-line port of `backend/internal/shariah/screener.go` with the `DefaultThresholds` from `rules.go`:
- Debt is total debt ÷ total assets. Up to 30% passes, 30–33% is D (Mixed), above 33% is F.
- Non-halal income is interest income ÷ revenue. Up to 5% passes and is purified, 5–10% is D, above 10% is F.
- Passing stocks get A (≤10 / ≤1), B (≤20 / ≤3) or C.

The DCA formula is the app's (`dca_calculator_screen.dart`): `m·((1+r)^n − 1)/r`.

## The wordmark
`js/wordmark-data.js` is vectorised from `assets/unmu_wordmark.png` by `_build/v2/vectorise.py` and `gen_data.py` (potrace at 4×). The page draws it in three layers:
- the teal ink, with the kashida filled in behind the letters;
- the black serif letters;
- the teal strokes that cross in front of the serif.

Together these recomposite the PNG: the mean pixel difference is under 1/255 (see `shots/wordmark_compare.png`). The same vector is used for the nav and the footer (white Latin letters on dark). It is never mirrored.

## Editing copy
- **All copy lives in `js/i18n.js`** (`window.I18N = { en, ar }`). Always edit both languages.
- In the HTML, `data-i18n="section.key"` is plain text and `data-i18n-html` allows `<em>` (the teal accent).
- Lists such as the FAQ, the premium rows and the methodology are arrays in the same file.
- Strings under `ph` are the app's own strings from `lib/localization`, and the phone screens use them.
- Numbers use Western digits in both languages, following the app's `LocaleFormat` rule. Numbers and ranges are wrapped in `<bdi>` automatically so they read correctly inside Arabic.
- Demo companies are **invented**. They live in `STOCKS` in `js/app.js`, with their names and sectors in `I18N.*.names` and `I18N.*.sectors`. Grades are computed by the ported screener, so a sample can never show an inconsistent grade.
- Language is chosen in this order: `?lang=ar|en`, then `localStorage` (`unmu.lang`), then `navigator.language`. The EN / ع toggle crossfades and keeps your scroll position.

## Store links
The store URLs are not in the repo, so both badges are `href="#"`. Search `TODO(store links)` in `index.html`.
- iOS bundle: `com.easytech.stocksanalyzer`
- Android package: `com.easytech.stocks`

Once real URLs are in place, also remove the `if (id === '#')` guard in `initScroll()` in `js/app.js`. The footer's Privacy, Terms and Contact links are `#` TODOs too.

## Fonts
- Display: Medel (EN) and Kurdfont (AR) are the app's fonts, self-hosted as woff2 in `fonts/`.
- Body: Geist (EN) and IBM Plex Sans Arabic (AR), from Google Fonts.
- Medel lacks `%`, `&` and `()`, so Geist fills those glyphs.

## Deploy
Any static host works. Upload `index.html`, `css/`, `js/`, `fonts/` and `assets/`. `_app-source/`, `_v1-rejected/` and `_build/` are git-ignored, and `shots/` is only verification output.
- Local: `python3 -m http.server 4851 --bind 127.0.0.1`, then open `http://localhost:4851/?lang=ar`.
- CDN: Lenis 1.3.26 (jsDelivr) and Google Fonts. If Lenis fails to load, the page falls back to native scroll. With `prefers-reduced-motion`, everything renders in its final state with no smooth scroll.

## Verification
The scripts are in `_build/v2/`:
- `sheet.cjs`: full-page captures.
- `verify.cjs`: interactions, fps, the zero-size viewport check and reduced motion.
- `frames.cjs` and `wmfinal.cjs`: the wordmark frames and the final frame.

The outputs are in `shots/`: `desktop_en_sheet.png`, `desktop_ar_sheet.png`, `phone_en_sheet.png`, `phone_ar_sheet.png`, `wordmark_compare.png` and `wordmark_frames.png`.

// ==UserScript==
// @name        monospace
// @match       *://*/*
// @run-at      document-start
// @grant       none
// ==/UserScript==

  const MONO_FAMILY =
    '"SpaceMono Nerd Font Mono","JetBrains Mono",monospace';

  // Slide interiors keep their author-chosen fonts; only the static
  // chrome around them (menus, toolbars, filmstrip labels, nav bars...)
  // is forced to monospace. Excluding the slide containers from the
  // blanket rule -- rather than adding a counter-rule -- lets the
  // site's own font cascade apply inside, and CSS matching stays live
  // for slides inserted later (SPA navigation, slide changes).
  const SLIDE_INNERS = [
    // Google Slides editor (2026 structure, verified live): the slide
    // pages live in #pages inside #workspace, plus a sibling overlay
    // <svg> directly under #workspace. The old .punch-viewer-content
    // container no longer exists in the editor.
    "#workspace > #pages",
    "#workspace > svg",
    // Google Slides present / preview / embed: main canvas, SVG page
    // renderings, filmstrip thumbnails, presenter-view mini-slides.
    ".punch-viewer-content",
    '[class*="punch-viewer-svgpage"]',
    ".punch-viewer-speakernotes-page",
    ".punch-filmstrip-thumbnail",
    // reveal.js decks (slides.com presentations, local/embedded decks).
    // Controls/progress/slide-number live outside .slides, so they
    // stay monospace.
    ".reveal .slides",
    ".reveal .backgrounds",
  ];
  const isGoogleSlides =
    (/(^|\.)google\.com$/.test(location.hostname) &&
      location.pathname.startsWith("/presentation/")) ||
    location.hostname === "slides.google.com";
  if (isGoogleSlides) {
    // Text-box editing overlay: a contenteditable layer over the slide
    // text being edited, in a location that varies between Google's
    // editor/preview variants. Speaker notes are contenteditable too,
    // but they are chrome around the slide, re-asserted below.
    SLIDE_INNERS.push('[contenteditable="true"]', '[contenteditable=""]');
  }
  // Heavy Google apps (Sheets/Docs/Mail/Drive/Forms): clicking/typing
  // mutates their huge DOMs constantly, and evaluating the :not(...)
  // selector list plus the icon observer below (full stylesheet scans
  // per candidate) on every mutation is a major renderer cost. These
  // apps have no slide containers to exempt, so use the plain blanket
  // rule there and skip all detection scans/observer. Slides keeps the
  // :not(...) exclusion (needed for slide fonts) but also skips the
  // observer; static ICON_CSS below still covers known icon fonts.
  const isSheets =
    /(^|\.)google\.com$/.test(location.hostname) &&
    location.pathname.startsWith("/spreadsheets/");
  const isHeavyGoogle =
    /(^|\.)google\.com$/.test(location.hostname) &&
    ["/document/", "/spreadsheets/", "/forms/", "/drive/", "/mail/"].some(
      (p) => location.pathname.startsWith(p)
    );
  const SKIP_DYNAMIC = isSheets || isHeavyGoogle || isGoogleSlides;
  const NOT_SLIDE = `:not(${SLIDE_INNERS.concat(
    SLIDE_INNERS.map((s) => s + " *")
  ).join(",")})`;
  const MAIN = (isSheets || isHeavyGoogle)
    ? `*,*::before,*::after{font-family:${MONO_FAMILY}!important}`
    : `*${NOT_SLIDE},*${NOT_SLIDE}::before,*${NOT_SLIDE}::after{font-family:${MONO_FAMILY}!important}`;
  const SPEAKER_NOTES = isGoogleSlides
    ? `[class*="punch-viewer-speakernotes-text"],[class*="punch-viewer-speakernotes-text"] *,[class*="punch-viewer-speakernotes-text"]::before,[class*="punch-viewer-speakernotes-text"] *::before,[class*="punch-viewer-speakernotes-text"]::after,[class*="punch-viewer-speakernotes-text"] *::after{font-family:${MONO_FAMILY}!important}`
    : "";

  // Inheritance would otherwise leak monospace from MAIN-forced ancestors
  // (html/body/.reveal are matched by the blanket rule) into slide text
  // that relies on inheriting the container's theme font -- e.g. plain
  // paragraphs in a reveal.js section. So re-apply the site's own font
  // for each slide container, recovered from stylesheet rules (falling
  // back to the ancestor the theme sets it on: body for Google Slides,
  // .reveal for reveal.js). Only the container gets this rule; runs
  // with their own font keep it either way.
  const SLIDE_CONTAINER_FALLBACKS = [
    ["#workspace > #pages", ["body"]],
    ["#workspace > svg", ["body"]],
    [".punch-viewer-content", ["body"]],
    [".punch-filmstrip-thumbnail", ["body"]],
    [".punch-viewer-speakernotes-page", ["body"]],
    [".reveal .slides", [".reveal"]],
    [".reveal .backgrounds", [".reveal"]],
  ];
  function fontFromSheets(selectors) {
    let found = null;
    for (const sheet of document.styleSheets) {
      let rules;
      try {
        rules = sheet.cssRules;
      } catch {
        continue;
      }
      for (const rule of rules || []) {
        const fam = rule.style && rule.style.fontFamily;
        if (!fam || fam.includes("SpaceMono Nerd") || !rule.selectorText)
          continue;
        const sels = rule.selectorText.split(",").map((s) => s.trim());
        if (selectors.some((s) => sels.includes(s))) found = fam;
      }
    }
    return found;
  }
  function slideContainerCss() {
    let css = "";
    for (const [container, fallbacks] of SLIDE_CONTAINER_FALLBACKS) {
      const fam = fontFromSheets([container]) || fontFromSheets(fallbacks);
      if (fam) css += `${container}{font-family:${fam}!important}`;
    }
    return css;
  }
  let containerCssApplied = false;
  function applySlideContainerCss() {
    if (!injectedStyle || containerCssApplied) return;
    injectedStyle.textContent += slideContainerCss();
    containerCssApplied = true;
  }

  // Counter-rules for known icon font systems, so ligature/PUA icons are
  // not replaced by their text names. These also cover icons inserted
  // after page load (e.g. by SPAs), which dynamic detection cannot see.
  const ICON_STATIC = [
    [".material-icons", '"Material Icons"'],
    [".material-icons-extended", '"Material Icons Extended"'],
    [".google-material-icons", '"Google Material Icons"'],
    [".material-icons-round", '"Material Icons Round"'],
    [".material-icons-sharp", '"Material Icons Sharp"'],
    [".material-icons-two-tone", '"Material Icons Two Tone"'],
    [".material-symbols-outlined", '"Material Symbols Outlined"'],
    [".material-symbols-rounded", '"Material Symbols Rounded"'],
    [".material-symbols-sharp", '"Material Symbols Sharp"'],
    [
      '.fa,.fas,.far,.fab,.fal,.fad,.fat,.fa-solid,.fa-regular,.fa-brands,.fa-light,.fa-thin,.fa-duotone,i[class^="fa-"],i[class*=" fa-"],span[class^="fa-"],span[class*=" fa-"]',
      '"Font Awesome 6 Free","Font Awesome 6 Brands","Font Awesome 6 Pro","Font Awesome 5 Free","Font Awesome 5 Brands","Font Awesome 5 Pro",FontAwesome',
    ],
    [".bi", '"bootstrap-icons"'],
    [".octicon", "octicons"],
    [
      'i[class^="ri-"],i[class*=" ri-"],span[class^="ri-"],span[class*=" ri-"]',
      '"remixicon"',
    ],
    [".bx,.bxs,.bxl,.bxf", '"boxicons"'],
    [
      'i[class^="ion-"],i[class*=" ion-"],span[class^="ion-"],span[class*=" ion-"]',
      '"Ionicons"',
    ],
    [".glyphicon", '"Glyphicons Halflings"'],
  ];
  // MAIN's :not(...) carries ID-level specificity (from the slide
  // inners' #workspace selectors), which beats plain class selectors
  // even with !important and later order -- verified in QtWebEngine:
  // .material-icons lost to MAIN and rendered as literal text (e.g.
  // Classroom's assignment/book icons). Two dummy ID :not()s lift icon
  // rules above MAIN without touching MAIN itself.
  const ICON_BOOST = ":not(#qute-icon-a):not(#qute-icon-b)";
  const withPseudos = (sel) =>
    sel
      .split(",")
      .map((s) => s.trim())
      .flatMap((s) => [
        s + ICON_BOOST,
        s + ICON_BOOST + "::before",
        s + ICON_BOOST + "::after",
      ])
      .join(",");
  const ICON_CSS = ICON_STATIC.map(
    ([sel, fam]) => `${withPseudos(sel)}{font-family:${fam}!important}`
  ).join("");

  // Dynamically preserve custom icon fonts present at load: elements whose
  // computed font looks like an icon font, whose ::before carries a PUA
  // glyph, whose text is a lone PUA char, or which are leaf elements with
  // icon-ish classes and single-token (ligature) text.
  const ICON_FAMILY_RE =
    /icon|awesome|material|glyph|symbol|bootstrap|octicon|remix|boxicon|ionicons|fontello|icomoon|entypo|dashicon|weathericon|devicon|elusive|foundation/i;
  const ICON_CLASS_RE =
    /(?:^|[\s_-])(?:fa|fas|far|fab|fal|fad|fat|bi|ri|bx|bxs|bxl|bxf|ion|octicon|glyphicon|icon|icons|material-icons|material-symbols)(?:[\s_-]|$)/;
  const isPua = (ch) => {
    const c = ch.codePointAt(0);
    return c >= 0xe000 && c <= 0xf8ff;
  };
  const pseudoHasPua = (el) => {
    for (const pseudo of ["::before", "::after"]) {
      const content = getComputedStyle(el, pseudo).content || "";
      if (content.includes("\\")) return true;
      for (const ch of content) if (isPua(ch)) return true;
    }
    return false;
  };
  let taggedCount = 0;
  let injectedStyle = null;
  let observer = null;
  const emitted = new Set();

  function selectorFor(el, cls) {
    const safe = cls
      .split(/\s+/)
      .filter((c) => /^-?[A-Za-z_][A-Za-z0-9_-]*$/.test(c));
    if (safe.length) return "." + safe.join(".");
    const sel = `[data-qute-icon="${taggedCount}"]`;
    el.setAttribute("data-qute-icon", String(taggedCount++));
    return sel;
  }
  function iconRule(sel, family) {
    const key = sel + "|" + family;
    if (emitted.has(key)) return "";
    emitted.add(key);
    const selectors = [
      sel + ICON_BOOST,
      sel + ICON_BOOST + "::before",
      sel + ICON_BOOST + "::after",
    ];
    return `${selectors.join(",")}{font-family:${family}!important}`;
  }

  function detectIconCss() {
    const byFamily = new Map();
    for (const el of document.querySelectorAll("*")) {
      const cls = typeof el.className === "string" ? el.className : "";
      const family = getComputedStyle(el).fontFamily || "";
      if (!family || family.includes("SpaceMono Nerd")) continue;
      const text = (el.textContent || "").trim();
      const iconishClass = ICON_CLASS_RE.test(cls);
      const hit =
        ICON_FAMILY_RE.test(family) ||
        (text.length === 1 && isPua(text)) ||
        (iconishClass && pseudoHasPua(el)) ||
        (iconishClass && el.children.length === 0 && text.length > 0 && !/\s/.test(text) && text.length <= 30);
      if (!hit) continue;
      const sel = selectorFor(el, cls);
      if (!byFamily.has(family)) byFamily.set(family, new Set());
      byFamily.get(family).add(sel);
    }
    let css = "";
    for (const [family, sels] of byFamily)
      for (const sel of sels) css += iconRule(sel, family);
    return css;
  }

  // Icons inserted after load (SPAs on any site): their computed font is
  // already overridden by the blanket rule, so recover the intended family
  // from matching stylesheet rules instead, then append a preserving rule.
  function familyFromSheets(el) {
    for (const sheet of document.styleSheets) {
      let rules;
      try {
        rules = sheet.cssRules;
      } catch {
        continue;
      }
      for (const rule of rules || []) {
        const fam = rule.style && rule.style.fontFamily;
        if (!fam || fam.includes("SpaceMono Nerd") || !rule.selectorText)
          continue;
        const selText = rule.selectorText.replace(/::(before|after)\s*$/, "");
        try {
          if (el.matches(selText)) return fam;
        } catch {
          /* unsupported selector */
        }
      }
    }
    return null;
  }

  function handleIconCandidate(el) {
    if (!el || el.nodeType !== 1 || el._quteIconHandled) return;
    const cls = typeof el.className === "string" ? el.className : "";
    const text = (el.textContent || "").trim();
    if (!ICON_CLASS_RE.test(cls) && !(text.length === 1 && isPua(text)))
      return;
    if (
      !pseudoHasPua(el) &&
      !(
        el.children.length === 0 &&
        text.length > 0 &&
        !/\s/.test(text) &&
        text.length <= 30
      )
    )
      return;
    el._quteIconHandled = true;
    const family = familyFromSheets(el);
    if (!family || !injectedStyle) return;
    const rule = iconRule(selectorFor(el, cls), family);
    if (rule) injectedStyle.textContent += rule;
  }

  function startObserver() {
    if (observer || !injectedStyle || SKIP_DYNAMIC) return;
    observer = new MutationObserver((mutations) => {
      for (const m of mutations) {
        if (m.type === "attributes") {
          handleIconCandidate(m.target);
          continue;
        }
        for (const node of m.addedNodes) {
          if (node.nodeType !== 1) continue;
          handleIconCandidate(node);
          for (const el of node.querySelectorAll("*"))
            handleIconCandidate(el);
        }
      }
    });
    observer.observe(document.documentElement, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["class"],
    });
  }

  function inject(detect) {
    const existing = document.getElementById("qute-monospace");
    if (existing) {
      // Style landed at document-start; container fonts are only
      // recoverable once stylesheets have loaded, so append them on
      // the DOMContentLoaded pass.
      if (detect && !injectedStyle) injectedStyle = existing;
      if (detect && !isSheets && !isHeavyGoogle) {
        applySlideContainerCss();
        startObserver();
      }
      return;
    }
    const root = document.head || document.documentElement;
    if (!root) return;
    const s = document.createElement("style");
    s.id = "qute-monospace";
    s.textContent =
      MAIN +
      SPEAKER_NOTES +
      (detect && !isSheets && !isHeavyGoogle ? slideContainerCss() : "") +
      ICON_CSS +
      (detect && !SKIP_DYNAMIC ? detectIconCss() : "");
    if (detect) containerCssApplied = true;
    root.appendChild(s);
    injectedStyle = s;
    startObserver();
  }
  // @run-at document-start alone is unreliable in QtWebEngine: a <style>
  // appended to <html> before <head> exists can be dropped by the parser.
  // Re-assert on DOMContentLoaded so the style is guaranteed to land;
  // detection runs then, before the blanket rule is applied.
  document.addEventListener("DOMContentLoaded", () => inject(true), {
    once: true,
  });
  inject(false);

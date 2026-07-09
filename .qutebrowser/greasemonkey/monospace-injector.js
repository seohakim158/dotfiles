// ==UserScript==
// @name        monospace
// @match       *://*/*
// @grant       none
// ==/UserScript==

if (
  !(
    (location.hostname === "docs.google.com" &&
      [
        "/presentation/d/",
        "/document/d/",
        "/spreadsheets/d/",
        "/forms/d/",
      ].some((p) => location.pathname.startsWith(p))) ||
    location.hostname === "www.canva.com" ||
    location.hostname === "classroom.google.com"
  )
) {
  const s = document.createElement("style");
  s.textContent = "*,*::before,*::after{font-family:monospace!important}";
  document.documentElement.appendChild(s);
}

// ==UserScript==
// @name        Youtube AdBlocker
// @namespace   qutebrowser
// @match       *://*/*
// @grant       none
// ==/UserScript==

(function () {
  const skipAds = () => {
    const skipButton = document.querySelector(
      ".ytp-ad-skip-button, .ytp-ad-skip-button-modern",
    );
    if (skipButton) skipButton.click();
    document
      .querySelectorAll(".ytp-ad-overlay-close-button")
      .forEach((btn) => btn.click());
    const video = document.querySelector("video");
    const isAd = document.querySelector(".ad-showing");
    if (video && isAd) {
      video.muted = true;
      try {
        video.currentTime = video.duration;
      } catch (e) {}
    }
  };
  skipAds();
  setInterval(skipAds, 1000);
  document.addEventListener("yt-navigate-finish", skipAds);
})();

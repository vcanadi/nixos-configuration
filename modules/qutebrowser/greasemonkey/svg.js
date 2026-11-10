// ==UserScript==
// u/name         Auto Skip YouTube Ads
// u/version      1.0.0
// u/description  Reload svg images
// ==UserScript==
// @match file:///tmp/playground/assembly-outputs/svg/ghci.svg
// ==/UserScript==


setInterval(() => {
    console.log("Periodic");
    window.location.reload(1);

    // speed up add
    // document.querySelector('.ad-showing video').currentTime = 999

    // press skip button
    // let skipButton = document.querySelector('.ytp-ad-skip-button, .ytp-ad-skip-button-modern');
    // // If the skip button is found and visible
    // if (skipButton && skipButton.offsetParent !== null) {
    //     skipButton.click();
    //     console.log("Ad skipped!");
    // } else {
    //     console.log("Skip button not visible yet.");
    // }
}, 1000);


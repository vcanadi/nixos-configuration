
// ==UserScript==
// u/name         Auto Skip YouTube Ads
// u/version      1.0.0
// u/description  Speed up and skip YouTube ads automatically
// u/author       jso8910
// @match        *://music.youtube.com/*
// u/exclude      *://*.youtube.com/subscribe_embed?*
// ==/UserScript==
// @noframes

setInterval(() => {

    document.querySelector('.ad-showing video').currentTime = 999
    // let video = document.querySelector('.add-showing video');
    // if (video) { video.currentTime =999; }

    // if (video) {
    //   // speed up time
    //   video.currentTime = 999
    //   console.log("add showing video")
    //     let skipButton = document.querySelector("button[aria-label='Skip Ad']");
    //     if (skipButton) {
    //         setTimeout(() => {
    //             skipButton.click(); // Press skip button
    //             video.playbackRate = 1.0; // Reset speed
    //             video.currentTime = 0; // Restart video
    //             video.play();
    //         }, 1000);
    //     }
    // }

    // press skip button
    // let skipButton = document.querySelector('.ytp-ad-skip-button, .ytp-ad-skip-button-modern');
    // // If the skip button is found and visible
    // if (skipButton && skipButton.offsetParent !== null) {
    //     skipButton.click();
    //     console.log("Ad skipped!");
    // } else {
    //     console.log("Skip button not visible yet.");
    // }
}, 500);



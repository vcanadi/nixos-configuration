// ==UserScript==
// @name         YouTube Ad Speed-up
// @namespace    http://tampermonkey.net/
// @version      1.0
// @description  Speeds up video playback automatically when ads are playing
// @match        *://www.youtube.com/*
// @grant        none
// @run-at       document-idle
// ==/UserScript==

(function() {
    'use strict';

    const NORMAL_SPEED = 1.0;   // normal playback speed
    const AD_SPEED = 2.0;       // playback speed during ads
    var jump = false;

    const observePlayer = () => {
        const video = document.querySelector('video');
        if (!video) return;

        setInterval(() => {
            const adShowing = !!document.querySelector('.ad-showing');
            if(adShowing){
              if(!jump){
                video.currentTime = 1.0;
                jump = true;
              }
              video.playbackRate = AD_SPEED
              video.muted = true;
            } else {
              jump = false;
              video.playbackRate = NORMAL_SPEED
              video.muted = false;
            }
        }, 500);
    };

    const observer = new MutationObserver(() => {
        if (document.querySelector('video')) {
            observer.disconnect();
            observePlayer();
        }
    });

    observer.observe(document.body, { childList: true, subtree: true });
})();

(function() {
    'use strict';

    const clickSettings = () => {
        // Query the settings button using its CSS selector
        const settingsButton = document.querySelector('.ytp-ad-skip-button');
        if (settingsButton) {
            console.log('Settings button found:', settingsButton);
            // Safely click it
            settingsButton.click();
        }
    };

    // Observe DOM changes in case the button appears later
    const observer = new MutationObserver(clickSettings);
    observer.observe(document.body, { childList: true, subtree: true });

    // Also check periodically in case of dynamic player reloads
    setInterval(clickSettings, 1000);
})();

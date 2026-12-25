#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$(dirname analysis_options.yaml)"
cat > analysis_options.yaml <<'GHOSTLEAF_EOF'
include: package:flutter_lints/flutter.yaml
analyzer:
  language:
    strict-casts: true
    strict-raw-types: true
linter:
  rules:
    - avoid_print
    - prefer_const_constructors
    - unawaited_futures
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/AndroidManifest.xml)"
cat > android/app/src/main/AndroidManifest.xml <<'GHOSTLEAF_EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Camera, microphone and location are requested only when a site asks and you allow it. No storage, contacts or background location. -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <uses-feature android:name="android.hardware.microphone" android:required="false" />
    <uses-feature android:name="android.hardware.location" android:required="false" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC" />
    <uses-permission android:name="android.permission.HIDE_OVERLAY_WINDOWS" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <application
        android:label="GhostLeaf"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:allowBackup="false"
        android:dataExtractionRules="@xml/data_extraction_rules"
        android:networkSecurityConfig="@xml/network_security_config"
        android:usesCleartextTraffic="false"
        android:enableOnBackInvokedCallback="true">
        <service android:name=".MediaPlaybackService" android:exported="false" android:foregroundServiceType="mediaPlayback" />
        <activity android:name=".QrScanActivity" android:exported="false" android:screenOrientation="portrait" android:theme="@style/NormalTheme" />
        <provider
            android:name="androidx.core.content.FileProvider"
            android:authorities="${applicationId}.fileprovider"
            android:exported="false"
            android:grantUriPermissions="true">
            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/file_paths" />
        </provider>
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTask"
            android:taskAffinity=""
            android:excludeFromRecents="false"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:supportsPictureInPicture="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data android:name="io.flutter.embedding.android.NormalTheme"
                       android:resource="@style/NormalTheme" />
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="https" />
                <data android:scheme="http" />
            </intent-filter>
            <intent-filter>
                <action android:name="android.intent.action.SEND" />
                <category android:name="android.intent.category.DEFAULT" />
                <data android:mimeType="text/plain" />
            </intent-filter>
        </activity>
        <meta-data android:name="flutterEmbedding" android:value="2" />
    </application>
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT" />
            <data android:mimeType="text/plain" />
        </intent>
    </queries>
</manifest>
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/assets/ghostleaf/content.js)"
cat > android/app/src/main/assets/ghostleaf/content.js <<'GHOSTLEAF_EOF'
// YouTube: keep playing when the tab is in the background (switching tabs, screen off). The page is told it is still visible.
(function () {
  try {
    if (!/(^|\.)(youtube\.com|youtube-nocookie\.com)$/.test(location.hostname)) return;
    var w = window.wrappedJSObject;
    if (!w || typeof exportFunction !== 'function') return;
    var d = w.document;
    var proto = Object.getPrototypeOf(d);
    Object.defineProperty(d, 'hidden', { configurable: true, get: exportFunction(function () { return false; }, w) });
    Object.defineProperty(d, 'webkitHidden', { configurable: true, get: exportFunction(function () { return false; }, w) });
    Object.defineProperty(d, 'visibilityState', { configurable: true, get: exportFunction(function () { return 'visible'; }, w) });
    Object.defineProperty(d, 'webkitVisibilityState', { configurable: true, get: exportFunction(function () { return 'visible'; }, w) });
    var swallow = exportFunction(function (e) { e.stopImmediatePropagation(); }, w);
    d.addEventListener('visibilitychange', swallow, true);
    w.addEventListener('pagehide', swallow, true);
    w.addEventListener('blur', swallow, true);
  } catch (e) { /* page differs; leave as is */ }
})();
// YouTube: prefer H.264/AAC streams. They save as plain MP4 and are easy on the battery. (No 1440p/4K, which phones rarely show anyway.)
(function () {
  try {
    if (!/(^|\.)youtube\.com$/.test(location.hostname)) return;
    var w = window.wrappedJSObject;
    if (!w || typeof exportFunction !== 'function') return;
    if (w.MediaSource && w.MediaSource.isTypeSupported) {
      var origIts = w.MediaSource.isTypeSupported;
      w.MediaSource.isTypeSupported = exportFunction(function (t) {
        if (/vp0?9|av01/i.test(String(t))) return false;
        return origIts.call(w.MediaSource, t);
      }, w);
    }
    if (w.HTMLMediaElement && w.HTMLMediaElement.prototype && w.HTMLMediaElement.prototype.canPlayType) {
      var origCpt = w.HTMLMediaElement.prototype.canPlayType;
      w.HTMLMediaElement.prototype.canPlayType = exportFunction(function (t) {
        if (/vp0?9|av01/i.test(String(t))) return '';
        return origCpt.call(this, t);
      }, w);
    }
  } catch (e) { /* playback keeps working with the default codec choice */ }
})();
// Pop-up and pop-under control: a page may open a window only right after a real tap, once per tap, and not from an invisible full-page overlay.
(function () {
  try {
    var w = window.wrappedJSObject;
    if (!w || typeof exportFunction !== 'function' || window.top !== window) return;
    var lastTarget = null;
    var lastOpen = 0;
    var tap = function (ev) { lastTarget = ev.target; };
    window.addEventListener('pointerdown', tap, true);
    window.addEventListener('click', tap, true);
    var realOpen = w.open;
    w.open = exportFunction(function (url, name, features) {
      var now = Date.now();
      var active = false;
      try { active = !!(navigator.userActivation && navigator.userActivation.isActive); } catch (e1) { active = true; }
      var bad = !active || (now - lastOpen < 1500);
      if (!bad && lastTarget && lastTarget.nodeType === 1) {
        var t = lastTarget;
        var link = t.closest ? t.closest('a,button,input,select,summary,label,[role="button"],[role="link"]') : null;
        var r = t.getBoundingClientRect ? t.getBoundingClientRect() : null;
        var big = !link && r && r.width * r.height > 0.5 * window.innerWidth * window.innerHeight;
        var bare = t === document.body || t === document.documentElement;
        var target = '';
        try { target = new URL(String(url || ''), location.href).hostname; } catch (e2) { target = ''; }
        if ((big || bare) && target && target !== location.hostname) bad = true;
      }
      if (bad) return null;
      lastOpen = now;
      return realOpen.call(w, url, name, features);
    }, w);
  } catch (e) { /* the browser's own pop-up handling still applies */ }
})();
// Stand-ins for the flags anti-adblock scripts look at.
(function () {
  try {
    var w = window.wrappedJSObject;
    if (!w) return;
    var host = (location.hostname || '').toLowerCase();
    if (/(^|\.)(youtube|google|github|microsoft|apple)\./.test(host)) return;
    ['canRunAds', 'canShowAds', 'adsEnabled', 'adblockEnabled'].forEach(function (k) {
      try { if (!(k in w)) { Object.defineProperty(w, k, { value: k !== 'adblockEnabled', writable: true, configurable: true }); } } catch (e1) { /* page owns it */ }
    });
  } catch (e) { /* flags stay unset */ }
})();
(function () {
  'use strict';
  var port = null;
  var styleEl = null;
  var listStyleEl = null;
  var BANNERS = [
    '#onetrust-banner-sdk', '#onetrust-consent-sdk', '#CybotCookiebotDialog', '#cookie-banner', '#cookie-notice',
    '#cookieConsent', '#cookie-consent', '#gdpr-banner', '#gdpr-consent', '#usercentrics-root', '#sp_message_container_',
    '.cookie-banner', '.cookie-notice', '.cookie-consent', '.cookiebanner', '.cc-window', '.cc-banner',
    '.fc-consent-root', '.truste_overlay', '.qc-cmp2-container', '.osano-cm-window', '.termly-styles-root',
    '[id^="sp_message_container"]', '[class*="cookie-banner"]', '[class*="cookieBanner"]', '[class*="consent-banner"]',
    '[aria-label="cookieconsent"]'
  ];
  var GENERIC_ADS = [
    'ins.adsbygoogle', '.adsbygoogle', '[id^="google_ads_iframe"]', '[id^="div-gpt-ad"]', 'iframe[id^="aswift_"]',
    'iframe[src*="googlesyndication.com"]', 'iframe[src*="doubleclick.net"]', '[data-ad-slot]',
    '[id^="taboola-"]', '.OUTBRAIN', '[id^="outbrain"]',
    '.ad-banner', '.ad-container', '.ad-wrapper', '.ad-slot', '.ad-unit', '.adunit', '.advert', '.advertisement', '.ads-container',
    '.ad-box', '.sponsored-ad', '[id^="ad-container"]', '[id^="ad_slot"]', '[data-ad-unit]', '[data-google-query-id]',
    '[class*="ad-placeholder"]', 'ins[data-ad-client]', 'iframe[src*="adserver"]', 'iframe[src*="/ads/"]', '.taboola', '[id*="taboola"]',
    '[class*="outbrain"]', '.mgid', '[id^="mgid"]', '[data-widget-id^="mgid"]', 'div[id^="yandex_rtb"]', '.revcontent', '[id^="rcjsload"]',
    'amp-ad', 'amp-embed[type="taboola"]', '.dfp-ad', '.gpt-ad', '.google-auto-placed', 'iframe[id^="google_ads"]',
    'a[href*="doubleclick.net/click"]', 'a[href*="googleadservices.com"]', '[class*="sponsored-content"]', '[class*="native-ad"]',
    '[aria-label="Advertisement"]', '[aria-label="advertisement"]', '[data-testid="ad"]', '[data-ad-placeholder]'
  ];
  // Site-specific ad containers. Keys match the hostname and every subdomain of it.
  var SITE_ADS = {
    'youtube.com': [
      '#masthead-ad', 'ytd-ad-slot-renderer', 'ytd-in-feed-ad-layout-renderer', 'ytd-banner-promo-renderer',
      'ytd-promoted-sparkles-web-renderer', 'ytd-display-ad-renderer', 'ytd-companion-slot-renderer',
      'ytd-promoted-video-renderer', '#player-ads', '.ytp-ad-overlay-container', '.ytp-ad-image-overlay',
      'ytm-promoted-sparkles-web-renderer', 'ytm-companion-ad-renderer', 'ad-slot-renderer', 'ytm-promoted-video-renderer'
    ],
    'reddit.com': ['shreddit-ad-post', '.promotedlink'],
    'duckduckgo.com': ['li[data-layout="ad"]', '[data-testid="ad"]'],
    'bing.com': ['li.b_ad', '.b_adBlock']
  };
  var GOOGLE_SEARCH_ADS = ['#tads', '#tadsb', '#bottomads', '.commercial-unit-desktop-top', '[data-text-ad]'];
  function hostMatchesKey(host, key) { return host === key || host.slice(-(key.length + 1)) === '.' + key; }
  function siteAdSelectors() {
    var host = (location.hostname || '').toLowerCase();
    var out = [];
    for (var key in SITE_ADS) {
      if (Object.prototype.hasOwnProperty.call(SITE_ADS, key) && hostMatchesKey(host, key)) out = out.concat(SITE_ADS[key]);
    }
    if (/^(?:www\.)?google\.[a-z.]{2,6}$/.test(host)) out = out.concat(GOOGLE_SEARCH_ADS);
    return out;
  }
  var CSS = BANNERS.concat(GENERIC_ADS, siteAdSelectors()).join(',') + '{display:none !important;}';
  var BANNER_SELECTOR = BANNERS.join(',');
  var unlockStyle = null;
  // Hiding a consent pop-up can leave the page unscrollable; restore scrolling once a banner is actually present.
  function unlockScrollIfBannerPresent() {
    try {
      if (unlockStyle || !document.documentElement || !document.querySelector(BANNER_SELECTOR)) return;
      unlockStyle = document.createElement('style');
      unlockStyle.textContent = 'html,body{overflow-y:auto !important;}';
      (document.head || document.documentElement).appendChild(unlockStyle);
    } catch (e) { /* page without a document element yet */ }
  }
  var skipTimer = null;
  var mutedByUs = false;
  var prevMuted = false;
  // YouTube video ads: press "Skip", close overlays and jump an unskippable ad to its end. Fragile by nature:
  // YouTube changes its player markup, so this is best-effort.
  function youtubeTick() {
    try {
      var player = document.querySelector('.html5-video-player');
      if (!player) return;
      var skip = document.querySelector('.ytp-skip-ad-button, .ytp-ad-skip-button, .ytp-ad-skip-button-modern');
      if (skip) skip.click();
      var close = document.querySelector('.ytp-ad-overlay-close-button');
      if (close) close.click();
      var video = player.querySelector('video');
      if (!video) return;
      if (player.classList.contains('ad-showing') && player.classList.contains('ad-interrupting')) {
        if (!mutedByUs) { prevMuted = video.muted; video.muted = true; mutedByUs = true; }
        // Ads are short: never seek a long video, so a real video can never be skipped by mistake.
        if (isFinite(video.duration) && video.duration > 0 && video.duration <= 180 && video.currentTime < video.duration - 0.1) video.currentTime = video.duration;
      } else if (mutedByUs) {
        video.muted = prevMuted;
        mutedByUs = false;
      }
    } catch (e) { /* player not ready */ }
  }
  function setYoutubeSkipper(on) {
    var host = (location.hostname || '').toLowerCase();
    if (!hostMatchesKey(host, 'youtube.com')) return;
    if (on && !skipTimer) skipTimer = setInterval(youtubeTick, 400);
    else if (!on && skipTimer) { clearInterval(skipTimer); skipTimer = null; }
  }
  function loadListCosmetics() {
    try {
      if (typeof browser === 'undefined' || !browser.runtime || !browser.runtime.sendMessage) return;
      browser.runtime.sendMessage({ cmd: 'ghostleaf-cosmetic' }).then(function (res) {
        if (res && res.protected === false && styleEl && typeof ghostleafBehavior !== 'undefined') ghostleafBehavior.start();
        if (!res || !res.css || listStyleEl || !styleEl) return;
        listStyleEl = document.createElement('style');
        listStyleEl.textContent = res.css;
        (document.head || document.documentElement).appendChild(listStyleEl);
      }, function () { /* background not ready */ });
    } catch (e) { /* no messaging available */ }
  }
  function setCosmetic(on) {
    try {
      if (on && !styleEl) {
        styleEl = document.createElement('style');
        styleEl.textContent = CSS;
        (document.head || document.documentElement).appendChild(styleEl);
        loadListCosmetics();
        document.addEventListener('DOMContentLoaded', unlockScrollIfBannerPresent);
        setTimeout(unlockScrollIfBannerPresent, 800);
        setTimeout(unlockScrollIfBannerPresent, 2500);
        setTimeout(unlockScrollIfBannerPresent, 6000);
      } else if (!on && styleEl) {
        styleEl.remove();
        styleEl = null;
        if (typeof ghostleafBehavior !== 'undefined') ghostleafBehavior.stop();
        if (listStyleEl) { listStyleEl.remove(); listStyleEl = null; }
        if (unlockStyle) { unlockStyle.remove(); unlockStyle = null; }
      }
    } catch (e) { /* page without a document element yet */ }
    setYoutubeSkipper(on);
  }
  var accessibilityStyle = null;
  function setAccessibility(m) {
    try {
      if (accessibilityStyle) { accessibilityStyle.remove(); accessibilityStyle = null; }
      var scale = Math.max(100, Math.min(200, Number(m.textScale) || 100));
      var textColors = ['', '#ffffff', '#000000', '#ffff00', '#bfefff'];
      var backgrounds = ['', '#000000', '#ffffff', '#252525', '#fff4d6'];
      var color = textColors[Math.max(0, Math.min(4, Number(m.textColor) || 0))];
      var bg = backgrounds[Math.max(0, Math.min(4, Number(m.backgroundColor) || 0))];
      var high = m.highContrast === true;
      var dark = m.forceDark === true;
      if (scale === 100 && !color && !bg && !high && !dark) return;
      var factor = scale / 100;
      var textTargets = 'body :is(p,li,td,th,blockquote,figcaption,h1,h2,h3,h4,h5,h6,dd,dt)';
      var css = 'html{font-size:' + scale + '% !important;}';
      css += textTargets + '{font-size:calc(1em * ' + factor + ') !important;';
      css += '}';
      if (color) css += 'body,body *{color:' + color + ' !important;}';
      if (bg) css += 'html,body{background-color:' + bg + ' !important;}';
      if (dark) { css += 'html{filter:invert(1) hue-rotate(180deg) !important;background:#fff !important;}img,picture,video,canvas,iframe,svg image,[style*="background-image"]{filter:invert(1) hue-rotate(180deg) !important;}'; }
      if (high) css += textTargets + '{text-shadow:none !important;} a{text-decoration:underline !important;}';
      accessibilityStyle = document.createElement('style');
      accessibilityStyle.setAttribute('data-ghostleaf-accessibility','true');
      accessibilityStyle.textContent = css;
      (document.head || document.documentElement).appendChild(accessibilityStyle);
    } catch (e) { /* some pages restrict styling */ }
  }
  setCosmetic(true);
  function reader() {
    var out = [];
    var root = document.querySelector('article, main, [role=main]') || document.body;
    if (!root) { return { title: document.title, blocks: out }; }
    var els = root.querySelectorAll('h1,h2,h3,p,li,pre,blockquote');
    for (var k = 0; k < els.length && out.length < 600; k++) {
      var el = els[k];
      if (el.closest('nav,aside,footer,form,[role=navigation],[aria-hidden=true]')) { continue; }
      var t = (el.textContent || '').replace(/\s+/g, ' ').trim();
      if (el.tagName === 'PRE') { t = (el.textContent || '').trim(); }
      if (!t || (el.tagName === 'LI' && t.length < 25)) { continue; }
      out.push({ t: el.tagName, x: t.slice(0, 6000) });
    }
    return { title: document.title, blocks: out };
  }
  function report() {
    var hosts = {};
    try {
      var rs = performance.getEntriesByType('resource');
      for (var k = 0; k < rs.length && k < 1500; k++) {
        try { hosts[new URL(rs[k].name).hostname] = 1; } catch (e) { /* skip */ }
      }
    } catch (e) { /* no timing API */ }
    var cookies = 0;
    try { cookies = document.cookie ? document.cookie.split(';').length : 0; } catch (e) { /* sandboxed */ }
    return { host: location.hostname, hosts: Object.keys(hosts), cookies: cookies };
  }
  try {
    port = browser.runtime.connectNative('ghostleaf');
    // Tells the app when this page plays sound or video, so the tab stays awake in the background.
    var mediaState = false;
    function reportMedia() {
      var any = false;
      try {
        var els = document.querySelectorAll('video,audio');
        for (var q = 0; q < els.length; q++) {
          var m = els[q];
          if (!m.paused && !m.ended && m.readyState > 2 && !m.muted && m.volume > 0) { any = true; break; }
        }
      } catch (e) { any = false; }
      if (any !== mediaState) {
        mediaState = any;
        try { port.postMessage({ cmd: 'media', v: any }); } catch (e) { /* port closed */ }
      }
    }
    ['play', 'playing', 'pause', 'ended', 'emptied', 'volumechange'].forEach(function (name) {
      document.addEventListener(name, function () { setTimeout(reportMedia, 80); }, true);
    });
    // Tells the app whether a touch starts inside an inner scroller (YouTube description, chat boxes, modals)
    // so that pulling down there scrolls that box instead of refreshing the whole page.
    window.addEventListener('touchstart', function (ev) {
      var inner = false;
      try {
        var el = ev.target;
        var guard = 0;
        while (el && el.nodeType === 1 && guard++ < 40) {
          if (el === document.documentElement || el === document.body) { break; }
          var cs = getComputedStyle(el);
          var oy = cs.overflowY;
          var scrollable = (oy === 'auto' || oy === 'scroll' || oy === 'overlay') && el.scrollHeight > el.clientHeight + 1;
          if (scrollable && (el.scrollTop > 0 || cs.overscrollBehaviorY === 'contain' || cs.overscrollBehaviorY === 'none')) { inner = true; break; }
          el = el.parentElement;
        }
      } catch (e) { inner = false; }
      try { port.postMessage({ cmd: 'inner', v: inner }); } catch (e) { /* port closed */ }
    }, { capture: true, passive: true });
    port.onMessage.addListener(function (m) {
      if (!m || typeof m !== 'object') { return; }
      if (m.cmd === 'cfg') {
        setCosmetic(m.cosmetic !== false);
        try { browser.runtime.sendMessage({ cmd: 'ghostleaf-tab-config', config: m.filter || {} }); } catch (e) { /* background config bridge unavailable */ }
        return;
      }
      if (m.cmd === 'accessibility') { setAccessibility(m); return; }
      var res = null;
      if (m.cmd === 'reader') { res = reader(); }
      else if (m.cmd === 'report') {
        var base = report();
        base.rid = m.rid;
        try {
          browser.runtime.sendMessage({ cmd: 'ghostleaf-stats' }).then(function (st) {
            base.blocked = (st && st.blocked) || 0;
            base.byCategory = (st && st.byCategory) || {};
            port.postMessage(base);
          }, function () { port.postMessage(base); });
        } catch (e) { port.postMessage(base); }
        return;
      }
      else if (m.cmd === 'ytFormats') {
        try {
          var pageInfo = { cmd: 'ghostleaf-yt-formats', videoId: m.videoId, duration: 0, title: document.title || '' };
          try { var vel = document.querySelector('video'); if (vel && isFinite(vel.duration)) pageInfo.duration = vel.duration; } catch (e1) { /* no player */ }
          try {
            var ipr = window.wrappedJSObject && window.wrappedJSObject.ytInitialPlayerResponse;
            if (ipr && ipr.videoDetails && ipr.videoDetails.videoId === m.videoId && ipr.streamingData) {
              pageInfo.sd = JSON.parse(JSON.stringify(ipr.streamingData));
              pageInfo.vd = JSON.parse(JSON.stringify(ipr.videoDetails));
            }
          } catch (e2) { /* page data not readable */ }
          browser.runtime.sendMessage(pageInfo).then(function (r) {
            var out = r && typeof r === 'object' ? r : { error: 'No answer' };
            out.rid = m.rid;
            port.postMessage(out);
          }, function () { port.postMessage({ rid: m.rid, error: 'The downloader could not be reached' }); });
        } catch (e) { port.postMessage({ rid: m.rid, error: 'The downloader could not be reached' }); }
        return;
      }
      else if (m.cmd === 'probe' || m.cmd === 'rules' || m.cmd === 'rulesRemove' || m.cmd === 'rulesUpdate') {
        try {
          browser.runtime.sendMessage({ cmd: 'ghostleaf-' + (m.cmd === 'rulesRemove' ? 'rules-remove' : m.cmd === 'rulesUpdate' ? 'rules-update' : m.cmd), site: m.site }).then(function (r) {
            var out = r && typeof r === 'object' ? r : {};
            out.rid = m.rid;
            port.postMessage(out);
          }, function () { port.postMessage({ rid: m.rid, error: true }); });
        } catch (e) { port.postMessage({ rid: m.rid, error: true }); }
        return;
      }
      else if (m.cmd === 'findPage') {
        var found = false;
        try {
          if (!m.query) {
            var selection = window.getSelection();
            if (selection) { selection.removeAllRanges(); }
            found = true;
          } else {
            found = window.find(String(m.query), false, m.backward === true, true, false, false, false);
          }
        } catch (e) { found = false; }
        res = { found: found };
      }
      if (res) { res.rid = m.rid; port.postMessage(res); }
    });
  } catch (e) { /* no native port: cosmetic CSS still applies */ }
})();
GHOSTLEAF_EOF
mkdir -p tooling
cat > LICENSE <<'GHOSTLEAF_EOF'
GhostLeaf
Copyright (c) 2026 Vijay Kumar. All rights reserved.

This software, including its source code, filter rules, documentation and build scripts, is proprietary.
No licence is granted to copy, modify, distribute, sublicense, sell or reverse engineer it, except as the
author expressly permits in writing, or as the terms in TERMS.txt allow for use of the released app.

Third-party components keep their own licences. In particular, GeckoView is licensed under the Mozilla Public
License 2.0, and Flutter and its packages under their own (mostly permissive) licences. Nothing here changes
those licences. Their notices are shown in the app under Settings, Licences.
GHOSTLEAF_EOF
cat > TERMS.txt <<'GHOSTLEAF_EOF'
GhostLeaf terms of use (draft, to be reviewed before public release)

1. You may install and use the released GhostLeaf app for your own personal use.
2. You may not copy, redistribute, sell, rent or reverse engineer the app or its rules, except where the law
   allows it despite this term.
3. The app is provided as is, without warranty. The author is not liable for damages from its use, to the
   extent the law allows.
4. GhostLeaf blocks ads and trackers on a best-effort basis. It cannot guarantee that every ad or tracker is
   blocked or that every website works.
5. Open-source components in the app are covered by their own licences, shown in Settings, Licences.
GHOSTLEAF_EOF
cat > tooling/compile_filters.py <<'GHOSTLEAF_EOF'
#!/usr/bin/env python3
"""Compiles GhostLeaf's own filter rules (Adblock Plus rule syntax) into GhostLeaf's compact filters.json.

Only network-blocking rules and plain CSS element-hiding rules are kept. Anything the engine cannot honour exactly
(redirects, scriptlets, procedural cosmetics, regex rules, header/CSP rules, popups) is dropped instead of guessed.
The output can only block requests or hide elements; it never contains code.
"""
import argparse
import datetime
import json
import re
import sys

TYPE_BITS = {
    'script': 1, 'image': 2, 'stylesheet': 4, 'css': 4, 'object': 8, 'object-subrequest': 8,
    'xmlhttprequest': 16, 'xhr': 16, 'subdocument': 32, 'frame': 32, 'ping': 64, 'media': 128,
    'font': 256, 'websocket': 512, 'other': 1024,
}
ALL_TYPES = 2047
BAD_TOKENS = {'http', 'https', 'www', 'com', 'html', 'php'}
DOMAIN_RE = re.compile(r'[a-z0-9][a-z0-9.-]*[a-z0-9]')
PATTERN_OK = re.compile(r"^[a-z0-9\-._~:/?#\[\]@!$&'()*+,;=%^|]*$")
SELECTOR_OK = re.compile(r'^[A-Za-z0-9_\-#.\[\]=^$*~|:(),>+\s"\'/%&?]+$')
SELECTOR_BAD = (
    'url(', 'expression', 'javascript', 'image-set', 'import', ':-abp-', ':has-text', ':contains', ':matches',
    ':xpath', ':upward', ':nth-ancestor', ':remove', ':style', ':watch', ':min-text', ':others', ':if(', ':if-not',
    ':-js-', '+js(',
)
MAX_GENERIC = 6000


def parse_options(opt):
    types = 0
    negated = 0
    party = 0
    include = []
    exclude = []
    important = 0
    for raw in opt.split(','):
        o = raw.strip().lower()
        if not o:
            continue
        neg = o.startswith('~')
        name = o[1:] if neg else o
        if '=' in name:
            key, value = name.split('=', 1)
            if key != 'domain' or neg:
                return None
            for d in value.split('|'):
                d = d.strip()
                if not d:
                    continue
                ex = d.startswith('~')
                d = d[1:] if ex else d
                if not DOMAIN_RE.fullmatch(d) or '.' not in d:
                    return None  # entity (example.*) or malformed domains are not supported
                (exclude if ex else include).append(d)
            continue
        if name in ('third-party', '3p'):
            party = 2 if neg else 1
        elif name in ('first-party', '1p'):
            party = 1 if neg else 2
        elif name in TYPE_BITS:
            if neg:
                negated |= TYPE_BITS[name]
            else:
                types |= TYPE_BITS[name]
        elif name == 'important' and not neg:
            important = 1
        elif name == 'all' and not neg:
            pass
        else:
            return None
    if types:
        mask = types & ~negated
    elif negated:
        mask = ALL_TYPES & ~negated
    else:
        mask = ALL_TYPES
    if mask == 0:
        return None
    return mask, party, sorted(set(include)), sorted(set(exclude)), important


def convert_pattern(pat):
    """Returns (host_or_None, pattern, flags). flags: 1 start anchor, 2 end anchor, 4 wildcard host prefix, 8 after-host."""
    flags = 0
    if pat.startswith('||'):
        body = pat[2:]
        m = re.match(r'([a-z0-9][a-z0-9.-]*[a-z0-9])(.*)$', body, re.S)
        if m and '.' in m.group(1) and (m.group(2) == '' or m.group(2)[0] in '^/:?*|'):
            host, rest = m.group(1), m.group(2)
            if rest.endswith('|'):
                rest = rest[:-1]
                flags |= 2
            else:
                rest = rest.rstrip('*')
            return host, rest, flags | 8
        flags |= 4
        if body.endswith('|'):
            body = body[:-1]
            flags |= 2
        else:
            body = body.rstrip('*')
        return None, body, flags
    if pat.startswith('|'):
        flags |= 1
        pat = pat[1:]
    if pat.endswith('|'):
        flags |= 2
        pat = pat[:-1]
    if not flags & 1:
        pat = pat.lstrip('*')
    if not flags & 2:
        pat = pat.rstrip('*')
    return None, pat, flags


def pick_token(pat, flags):
    best = None
    for m in re.finditer(r'[a-z0-9%]{3,}', pat):
        s, e, tok = m.start(), m.end(), m.group()
        if tok in BAD_TOKENS:
            continue
        if s == 0 and not flags & 1:
            continue
        if e == len(pat) and not flags & 2:
            continue
        if s > 0 and pat[s - 1] == '*':
            continue
        if e < len(pat) and pat[e] == '*':
            continue
        if best is None or len(tok) > len(best):
            best = tok
    return best


def new_side():
    return {'h': {}, 't': {}, 'g': []}


def add_rule(side, host, token, rule):
    if host:
        bucket = side['h'].setdefault(host, [])
    elif token:
        bucket = side['t'].setdefault(token, [])
    else:
        bucket = side['g']
    if rule not in bucket:
        bucket.append(rule)


def parse_network(line, sides, stats):
    exception = line.startswith('@@')
    if exception:
        line = line[2:]
    opts = None
    idx = line.rfind('$')
    if idx >= 0 and re.fullmatch(r'[~\w,=|.*:-]+', line[idx + 1:] or '-'):
        opts = line[idx + 1:]
        line = line[:idx]
    if len(line) >= 2 and line.startswith('/') and line.endswith('/'):
        stats['skipped_regex'] += 1
        return
    parsed = parse_options(opts) if opts is not None else (ALL_TYPES, 0, [], [], 0)
    if parsed is None:
        stats['skipped_options'] += 1
        return
    mask, party, include, exclude, important = parsed
    pat = line.lower()
    if not PATTERN_OK.match(pat):
        stats['skipped_chars'] += 1
        return
    host, rest, flags = convert_pattern(pat)
    if not host and not rest and not include:
        stats['skipped_empty'] += 1
        return
    if exception and important:
        important = 0
    rule = [rest, flags, mask, party, include or 0, exclude or 0, important]
    side = sides['allow' if exception else 'block']
    token = None if host else pick_token(rest, flags)
    add_rule(side, host, token, rule)
    stats['allow' if exception else 'block'] += 1


def selector_ok(sel):
    if not sel or len(sel) > 400 or not SELECTOR_OK.match(sel):
        return False
    if sel.startswith('^'):
        return False
    low = sel.lower()
    if any(bad in low for bad in SELECTOR_BAD):
        return False
    return sel.count('[') == sel.count(']') and sel.count('(') == sel.count(')') and sel.count('"') % 2 == 0 and sel.count("'") % 2 == 0


def parse_cosmetic(line, cos, stats):
    m = re.match(r'^([^#\s/*|@"!]*?)(#@#|##)(.+)$', line)
    if not m:
        stats['skipped_cosmetic'] += 1
        return
    domains, op, sel = m.group(1), m.group(2), m.group(3).strip()
    if not selector_ok(sel):
        stats['skipped_cosmetic'] += 1
        return
    include, exclude = [], []
    for d in [x for x in domains.split(',') if x]:
        ex = d.startswith('~')
        d = (d[1:] if ex else d).lower()
        if not DOMAIN_RE.fullmatch(d) or '.' not in d:
            stats['skipped_cosmetic'] += 1
            return
        (exclude if ex else include).append(d)
    if op == '#@#':
        for d in include:
            cos['unhide'].setdefault(d, []).append(sel)
        return
    if include:
        for d in include:
            cos['hide'].setdefault(d, []).append(sel)
    elif exclude:
        cos['genericEx'].append([sel, exclude])
    else:
        if len(cos['generic']) < MAX_GENERIC and sel not in cos['_seen']:
            cos['generic'].append(sel)
            cos['_seen'].add(sel)
    stats['cosmetic'] += 1


def compile_lists(ads_text, priv_text):
    out = {'ads': {'block': new_side(), 'allow': new_side()}, 'priv': {'block': new_side(), 'allow': new_side()}}
    cos = {'generic': [], 'genericEx': [], 'hide': {}, 'unhide': {}, '_seen': set()}
    stats = {k: 0 for k in ('block', 'allow', 'cosmetic', 'skipped_regex', 'skipped_options', 'skipped_chars', 'skipped_empty', 'skipped_cosmetic')}
    for text, key in ((ads_text, 'ads'), (priv_text, 'priv')):
        for raw in text.splitlines():
            line = raw.strip()
            if not line or line.startswith('!') or line.startswith('['):
                continue
            if re.search(r'#[@?$%]{0,2}#', line):
                parse_cosmetic(line, cos, stats) if re.search(r'#@?#', line) and not re.search(r'#[?$%]', line) else stats.__setitem__('skipped_cosmetic', stats['skipped_cosmetic'] + 1)
                continue
            parse_network(line, out[key], stats)
    del cos['_seen']
    return {'v': 1, 'stamp': datetime.date.today().isoformat(), 'net': out, 'cos': cos}, stats


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--ads')
    ap.add_argument('--priv')
    ap.add_argument('--adult', help='file with one blockable domain per line')
    ap.add_argument('--own', help='GhostLeaf hand-written rules, merged with the advertising set')
    ap.add_argument('--out', required=True)
    ap.add_argument('--empty', action='store_true')
    ap.add_argument('--min-rules', type=int, default=0)
    ap.add_argument('--stamp', help='UTC version stamp YYYYMMDDHHMMSS (default: now)')
    a = ap.parse_args()
    if a.empty:
        data, stats = None, {}
    else:
        read = lambda p: open(p, encoding='utf-8', errors='ignore').read() if p else ''
        data, stats = compile_lists(read(a.own) + '\n' + read(a.ads), read(a.priv))
        if stats['block'] < a.min_rules:
            sys.exit('Too few network rules compiled (%d); refusing to ship a truncated list' % stats['block'])
    if data is not None and a.adult:
        domains = set()
        for raw in open(a.adult, encoding='utf-8'):
            d = raw.strip().lower()
            if not d or d.startswith('!'):
                continue
            if not DOMAIN_RE.fullmatch(d) or '.' not in d:
                sys.exit('Invalid domain in adult list: ' + d)
            domains.add(d)
        data['adult'] = sorted(domains)
        stats['adult'] = len(domains)
    if data is not None:
        data['stamp'] = a.stamp or datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%d%H%M%S')
        if not re.fullmatch(r'\d{14}', data['stamp']):
            sys.exit('--stamp must be 14 digits (YYYYMMDDHHMMSS)')
    body = 'null' if a.empty else json.dumps(data, separators=(',', ':'))
    with open(a.out, 'w', encoding='utf-8') as f:
        if a.out.endswith('.js'):
            f.write('var GHOSTLEAF_FILTERS = ' + body + ';\n')
        else:
            f.write(body)
    print('Compiled filter lists:', json.dumps(stats, sort_keys=True))


if __name__ == '__main__':
    main()
GHOSTLEAF_EOF
cat > tooling/ghostleaf-filters.txt <<'GHOSTLEAF_EOF'
! GhostLeaf own filter list. Written by hand for GhostLeaf, not derived from EasyList or any other list.
! Same syntax as Adblock Plus rules; compiled by tooling/compile_filters.py.
!
! Coverage target: the ~100 sites most used day to day (global plus India). Sites with no ads of their own
! (Wikipedia, GitHub, Netflix, Gmail, WhatsApp Web, Google Maps/Drive/Docs, ChatGPT, Claude, Zoom, Slack, Notion,
! banking sites) need no rules. Sites that rely on third-party ad networks are covered by the host and path rules
! built into background.js plus the general rules below.
!
! ---------- Ad and tracker endpoints served from the platform's own domain ----------
! Google
||google.com/pagead/$image,script,xmlhttprequest,ping,subdocument
||google.com/adsense/$script,xmlhttprequest,subdocument
||google.com/ads/measurement/$image,script,xmlhttprequest,ping
||google.com/ads/ga-audiences$image,xmlhttprequest,ping
||google.com/ads/user-lists/$image,xmlhttprequest,ping
||google.com/doubleclick/$image,script,xmlhttprequest,ping
||google.co.in/pagead/$image,script,xmlhttprequest,ping,subdocument
! YouTube
||youtube.com/pagead/$image,script,xmlhttprequest,ping
||youtube.com/api/stats/ads$image,xmlhttprequest,ping
||youtube.com/ptracking$image,xmlhttprequest,ping
||youtube.com/pcs/activeview$image,xmlhttprequest,ping
! Facebook / Instagram / Meta
||facebook.com/tr/$image,script,xmlhttprequest,ping,subdocument
||facebook.com/tr?$image,script,xmlhttprequest,ping
||connect.facebook.net/en_us/fbevents.js
||connect.facebook.net/signals/
||pixel.facebook.com^
||an.facebook.com^
! X (Twitter)
||ads-api.twitter.com^
||ads.twitter.com^
||analytics.twitter.com^
||static.ads-twitter.com^
||ads-twitter.com^
||twitter.com/i/adsct$image,xmlhttprequest,ping
||x.com/i/adsct$image,xmlhttprequest,ping
||t.co/i/adsct$image,xmlhttprequest,ping
||t.co/i/jot$image,xmlhttprequest,ping
! Reddit
||alb.reddit.com^
||events.reddit.com^
||pixel-config.reddit.com^
||ads.reddit.com^
||e.reddit.com^
||redditstatic.com/ads/
||reddit.com/api/v1/ads
! LinkedIn
||px.ads.linkedin.com^
||ads.linkedin.com^
||snap.licdn.com^
||linkedin.com/px/$image,script,xmlhttprequest,ping
||linkedin.com/li/track$image,xmlhttprequest,ping
||linkedin.com/litms/$xmlhttprequest,ping
! Microsoft / Bing
||bat.bing.com^
||c.bing.com^
||clarity.ms^
||c.clarity.ms^
||bing.com/fd/ls/$image,xmlhttprequest,ping
||ads.microsoft.com^
! Amazon
||aax.amazon-adsystem.com^
||c.amazon-adsystem.com^
||s.amazon-adsystem.com^
||z-na.amazon-adsystem.com^
||fls-na.amazon.in^
||amazon.in/gp/delivery-ad/
! Yahoo
||ads.yahoo.com^
||analytics.yahoo.com^
||sp.analytics.yahoo.com^
||udc.yahoo.com^
||yahoo.com/rapid-worker.js
! TikTok / ByteDance
||analytics.tiktok.com^
||analytics-sg.tiktok.com^
||business-api.tiktok.com^
||ads.tiktok.com^
||log.byteoversea.com^
! Snapchat
||tr.snapchat.com^
||sc-static.net/scevent.min.js
||ads.snapchat.com^
! Pinterest
||ct.pinterest.com^
||trk.pinterest.com^
||s.pinimg.com/ct/
||pinterest.com/ct.html
! Twitch
||edge.ads.twitch.tv^
||twitch.tv/r/s/ads$xmlhttprequest
! Spotify
||spclient.wg.spotify.com/ads/
||spclient.wg.spotify.com/ad-logic/
||spclient.wg.spotify.com/gabo-receiver-service/
||adeventtracker.spotify.com^
||spotify.com/ads/
! Quora
||q.quora.com^
||quora.com/_/ad/
! Times Internet and other Indian publishers
||colombiaonline.com^
||static.clmbtech.com^
||ade.clmbtech.com^
||mobile.clmbtech.com^
||ibeat.indiatimes.com^
||tvid.in^
||timesinternet.in/ads/
||inmobi.com^$third-party
||adcolony.com^$third-party
||vserv.mobi^$third-party
||komli.com^$third-party
||adgebra.in^$third-party
||adgebra.co.in^$third-party
||affinity.net.in^$third-party
||adsrvr.org^$third-party
! ---------- Self-hosted copies of ad scripts (served from the site's own domain) ----------
/adsbygoogle.js$script
||imasdk.googleapis.com/js/sdkloader/$script
/show_ads.js$script
/show_ads_impl.js$script
/pubads_impl.js$script
/pubads_impl_$script
/prebid.js$script
/prebid.min.js$script
/prebid-ads.js$script
/pbjs.js$script
/pagead/js/adsbygoogle.js$script
/pagead/viewthroughconversion/*$image,script,xmlhttprequest,ping
/gampad/ads?$image,script,xmlhttprequest,subdocument
/doubleclick/dfp/*$script,xmlhttprequest
! ---------- Page-hiding rules (only on sites named) ----------
! Search engines
google.com,google.co.in##div[data-text-ad]
google.com,google.co.in###tads
google.com,google.co.in###tadsb
google.com,google.co.in###bottomads
google.com,google.co.in##.commercial-unit-desktop-top
google.com,google.co.in##.commercial-unit-mobile-top
bing.com##li.b_ad
bing.com##.b_adBottom
bing.com##.b_adLastChild
duckduckgo.com##li[data-layout="ad"]
duckduckgo.com##.result--ad
yahoo.com##.searchCenterTopAds
yahoo.com##.searchCenterBottomAds
yahoo.com##li.ads
! Video and social
youtube.com,m.youtube.com##ytd-ad-slot-renderer
youtube.com,m.youtube.com##ytd-in-feed-ad-layout-renderer
youtube.com,m.youtube.com##ytd-banner-promo-renderer
youtube.com,m.youtube.com##ytd-promoted-sparkles-web-renderer
youtube.com,m.youtube.com##ytd-display-ad-renderer
youtube.com,m.youtube.com##ytd-companion-slot-renderer
youtube.com,m.youtube.com##ytd-player-legacy-desktop-watch-ads-renderer
youtube.com,m.youtube.com###masthead-ad
youtube.com,m.youtube.com###player-ads
youtube.com,m.youtube.com##.ytp-ad-overlay-container
youtube.com,m.youtube.com##.ytp-ad-module
reddit.com##shreddit-ad-post
reddit.com##ad-post
reddit.com##.promotedlink
reddit.com###ad_1
twitch.tv##.stream-display-ad__container
quora.com##.ad_wrapper
! Q and A, developer sites, reference
stackoverflow.com,stackexchange.com,superuser.com,serverfault.com,askubuntu.com##.js-sticky-leaderboard
stackoverflow.com,stackexchange.com,superuser.com,serverfault.com,askubuntu.com###dfp-tsb
stackoverflow.com,stackexchange.com,superuser.com,serverfault.com,askubuntu.com###dfp-ap
fandom.com##.top-ads-container
fandom.com##.bottom-ads-container
fandom.com###top_leaderboard
fandom.com###WikiaAdInContentPlaceholder
fandom.com##.mobile-top-leaderboard
! Indian news and media (Times Internet / Colombia ad slots)
timesofindia.indiatimes.com,economictimes.indiatimes.com,navbharattimes.indiatimes.com,maharashtratimes.com,iamgujarat.com##div[id^="div-clmb-ctn"]
timesofindia.indiatimes.com,economictimes.indiatimes.com,navbharattimes.indiatimes.com,maharashtratimes.com,iamgujarat.com##.colombia
timesofindia.indiatimes.com,economictimes.indiatimes.com,navbharattimes.indiatimes.com##[data-adtype]
timesofindia.indiatimes.com##.ad1
timesofindia.indiatimes.com##.ctn-workaround-div
hindustantimes.com##.adHolder
hindustantimes.com##.adsBox
hindustantimes.com##div[id^="div-gpt-ad"]
ndtv.com##.add_bx
ndtv.com##[class*="ad_wrapper"]
news18.com##.add_wrapper
news18.com##[class*="adbox"]
indiatoday.in,aajtak.in##.adMainContainer
indiatoday.in,aajtak.in##[class*="ad-container"]
thehindu.com##.artShowAd
thehindu.com##.dfp-ad
indianexpress.com##.ie-int-campign-ad
indianexpress.com##[class*="adsbygoogle"]
timesnownews.com##.addiv
firstpost.com##.adBox
! International news
cnn.com##.ad-slot-dynamic
cnn.com##.ad-slot-header
cnn.com##.ad-feedback-link
cnn.com##.ad-slot-rail
nytimes.com##[data-testid="StandardAd"]
nytimes.com###standard-dock
nytimes.com##.ad.top-wrapper
nytimes.com##[data-testid="top-wrapper"]
theguardian.com##.ad-slot
theguardian.com##.ad-slot-container
theguardian.com##.top-banner-ad-container
washingtonpost.com##[data-qa="article-body-ad"]
washingtonpost.com###leaderboard-wrapper
washingtonpost.com##.ad-slot
forbes.com##.top-ad-container
forbes.com##.fbs-ad
dailymail.co.uk##.mol-ads-label-sm
dailymail.co.uk##.js-ad-slot
reuters.com##[data-testid="ad"]
reuters.com##.ad-slot__container
weather.com##.ad-container
accuweather.com##.ad-container
accuweather.com##.adc-wrapper
! Generic ad wrappers that are safe on any site
##.advertisement-label
##.advert-label
##.ad-label
##[aria-label="advertisement"]
##[aria-label="Advertisement"]
##[data-google-query-id]
##[data-ad-client]
##[data-ad-unit]
##[data-adunit]
##.google-auto-placed
##ins[data-ad-status]
##amp-ad
##amp-embed[type="taboola"]
##amp-embed[type="outbrain"]
##.taboola-container
##.trc_related_container
##.OUTBRAIN
##[id^="outbrain_widget"]
##[id^="mgid_"]
##[id^="div-gpt-ad"]
##.sponsored-content-label
##.pub_300x250
##.pub_728x90
##.ad-300x250
##.ad-728x90
##.ad_300x250
##.ad_728x90
##.banner-ad-container
##.adthrive-ad
##[id^="adthrive-"]
##.mediavine-ad
##[id^="mv-ad-"]
##.ezoic-ad
##[id^="ezoic-pub-ad-placeholder"]
! ---------- Additions: shopping, regional commerce, media ----------
||ads.msn.com^
||wzrkt.com^$third-party
||clevertap-prod.com^$third-party
||webengage.com^$third-party
||moengage.com^$third-party
||netcore.in^$third-party
||pushengage.com^$third-party
amazon.com,amazon.in,amazon.co.uk##.AdHolder
amazon.com,amazon.in,amazon.co.uk##div[data-component-type="sp-sponsored-result"]
amazon.com,amazon.in,amazon.co.uk###sp_detail
amazon.com,amazon.in,amazon.co.uk###sp_detail2
bbc.com,bbc.co.uk##.bbccom_slot
bbc.com,bbc.co.uk###bbccom_leaderboard
bbc.com,bbc.co.uk###bbccom_mpu
bbc.com,bbc.co.uk##.bbccom_advert
! ---------- Ad networks that serve pop-unders and redirects on adult and streaming-piracy sites ----------
||exoclick.com^$third-party
||exosrv.com^$third-party
||exdynsrv.com^$third-party
||juicyads.com^$third-party
||trafficjunky.net^$third-party
||tsyndicate.com^$third-party
||popads.net^$third-party
||popcash.net^$third-party
||clickadu.com^$third-party
||propellerads.com^$third-party
||propellerclick.com^$third-party
||onclickads.net^$third-party
||adsterra.com^$third-party
||highperformanceformat.com^$third-party
||profitablegatecpm.com^$third-party
||adcash.com^$third-party
||hilltopads.net^$third-party
||trafficstars.com^$third-party
||realsrv.com^$third-party
||a-ads.com^$third-party
! ---------- Third-party ad, tracking and pop-under networks (expanded list, written for GhostLeaf) ----------
||2mdn.net^$third-party
||2o7.net^$third-party
||ad-maven.com^$third-party
||adbrite.com^$third-party
||adbureau.net^$third-party
||adcentriconline.com^$third-party
||addthisedge.com^$third-party
||adengage.com^$third-party
||adfarm1.adition.com^$third-party
||adform.net^$third-party
||adgear.com^$third-party
||adgebra.in^$third-party
||adhese.com^$third-party
||adingo.jp^$third-party
||adjug.com^$third-party
||adjuggler.com^$third-party
||adlegend.com^$third-party
||adlooxtracking.com^$third-party
||admanmedia.com^$third-party
||admarvel.com^$third-party
||admaven.com^$third-party
||admedo.com^$third-party
||admeld.com^$third-party
||admeta.com^$third-party
||admitad.com^$third-party
||admob.com^$third-party
||adnetworkperformance.com^$third-party
||adobedtm.com^$third-party
||adobetarget.com^$third-party
||adocean.pl^$third-party
||adotmob.com^$third-party
||adpone.com^$third-party
||adpushup.com^$third-party
||adpushup.io^$third-party
||adreactor.com^$third-party
||adriver.ru^$third-party
||adroll.com^$third-party
||adrta.com^$third-party
||ads-api.tiktok.com^$third-party
||ads.colombiaonline.com^$third-party
||ads.linkedin.com^$third-party
||ads.pinterest.com^$third-party
||ads.reddit.com^$third-party
||ads.tiktok.com^$third-party
||adscale.de^$third-party
||adscience.nl^$third-party
||adsco.re^$third-party
||adsense.com^$third-party
||adserver.com^$third-party
||adservice.google.com^$third-party
||adservinginternational.com^$third-party
||adsmobi.in^$third-party
||adsmoloco.com^$third-party
||adsnative.com^$third-party
||adsonar.com^$third-party
||adspeed.net^$third-party
||adspyglass.com^$third-party
||adsrvmedia.net^$third-party
||adsrvr.org^$third-party
||adsterra.net^$third-party
||adsymptotic.com^$third-party
||adtech.de^$third-party
||adtechus.com^$third-party
||adtelligent.com^$third-party
||adthrive.com^$third-party
||adtiger.de^$third-party
||adtng.com^$third-party
||adtoma.com^$third-party
||adtrue.com^$third-party
||aduptech.com^$third-party
||adv-adserver.com^$third-party
||advertising.com^$third-party
||advertserve.com^$third-party
||adview.com^$third-party
||advombat.ru^$third-party
||adx1.com^$third-party
||adxadserv.com^$third-party
||adxpansion.com^$third-party
||adxxx.com^$third-party
||adzerk.net^$third-party
||adzmedia.com^$third-party
||agkn.com^$third-party
||aiv-delivery.net^$third-party
||akamaihd-ads.net^$third-party
||alb.reddit.com^$third-party
||alexametrics.com^$third-party
||an.facebook.com^$third-party
||analytics.tiktok.com^$third-party
||aniview.com^$third-party
||anyclip.com^$third-party
||apester.com^$third-party
||applovin.com^$third-party
||appnexus.com^$third-party
||appsflyer.com^$third-party
||apptimize.com^$third-party
||atdmt.com^$third-party
||atemda.com^$third-party
||audienceinsights.net^$third-party
||audiencerepublic.com^$third-party
||avocet.io^$third-party
||axonix.com^$third-party
||ayads.co^$third-party
||bannerflow.com^$third-party
||basebanner.com^$third-party
||bat.bing.com^$third-party
||beachfront.com^$third-party
||bebi.com^$third-party
||bidgear.com^$third-party
||bidswitch.net^$third-party
||bidtheatre.com^$third-party
||bidvertiser.com^$third-party
||bidvol.com^$third-party
||bing-ads.com^$third-party
||bkrtx.com^$third-party
||blismedia.com^$third-party
||blueconic.net^$third-party
||bluekai.com^$third-party
||bluelithium.com^$third-party
||bmmetrix.com^$third-party
||bnmla.com^$third-party
||brealtime.com^$third-party
||brightcove-ads.com^$third-party
||brightroll.com^$third-party
||btrll.com^$third-party
||bttrack.com^$third-party
||business-api.tiktok.com^$third-party
||buysellads.com^$third-party
||buzzadnetwork.com^$third-party
||c3metrics.com^$third-party
||carbonads.net^$third-party
||casalemedia.com^$third-party
||cdn.carbonads.com^$third-party
||chartbeat.com^$third-party
||chartbeat.net^$third-party
||checkm8.com^$third-party
||chitika.net^$third-party
||cint.com^$third-party
||clickadilla.com^$third-party
||clickaine.com^$third-party
||clickbooth.com^$third-party
||clickcease.com^$third-party
||clickdimensions.com^$third-party
||clickequations.net^$third-party
||clicksor.com^$third-party
||clicktale.net^$third-party
||clickyab.com^$third-party
||clkmon.com^$third-party
||cmcore.com^$third-party
||cnnx.io^$third-party
||cognitivlabs.com^$third-party
||coinzilla.com^$third-party
||colombiaonline.com^$third-party
||colossusssp.com^$third-party
||comscore.com^$third-party
||connextra.com^$third-party
||contentabc.com^$third-party
||contentad.net^$third-party
||contextweb.com^$third-party
||converge-digital.com^$third-party
||conversantmedia.com^$third-party
||convertro.com^$third-party
||copacast.net^$third-party
||cpmstar.com^$third-party
||cpx.to^$third-party
||crispadvertising.com^$third-party
||criteo.com^$third-party
||criteo.net^$third-party
||crowdgravity.com^$third-party
||crwdcntrl.net^$third-party
||ct.pinterest.com^$third-party
||ctnsnet.com^$third-party
||cxense.com^$third-party
||cybba.com^$third-party
||dable.io^$third-party
||dashboardad.net^$third-party
||dataxu.net^$third-party
||datonics.com^$third-party
||dc-storm.com^$third-party
||deepintent.com^$third-party
||demdex.net^$third-party
||dianomi.com^$third-party
||digiseg.net^$third-party
||directrev.com^$third-party
||display.ad^$third-party
||disqusads.com^$third-party
||districtm.io^$third-party
||dmpcloud.net^$third-party
||dotomi.com^$third-party
||doubleclick.net^$third-party
||doubleverify.com^$third-party
||dpm.demdex.net^$third-party
||dsply.com^$third-party
||e-planning.net^$third-party
||eas.co.jp^$third-party
||easyads.bg^$third-party
||ebz.io^$third-party
||effectivemeasure.net^$third-party
||emxdgt.com^$third-party
||engagebdr.com^$third-party
||enlnks.com^$third-party
||eqads.com^$third-party
||ero-advertising.com^$third-party
||etargetnet.com^$third-party
||evadav.com^$third-party
||events.reddit.com^$third-party
||everesttech.net^$third-party
||exelator.com^$third-party
||exoclick.net^$third-party
||exosrv.com^$third-party
||exponential.com^$third-party
||eyeota.net^$third-party
||eyereturn.com^$third-party
||eyeviewdigital.com^$third-party
||ezoic.net^$third-party
||facebook-hardware-ads.com^$third-party
||fastclick.net^$third-party
||feedbackify.com^$third-party
||fidelity-media.com^$third-party
||flashtalking.com^$third-party
||flite.com^$third-party
||flurry.com^$third-party
||fout.jp^$third-party
||fqtag.com^$third-party
||freewheel.tv^$third-party
||fwmrm.net^$third-party
||galaksion.com^$third-party
||gemius.pl^$third-party
||geniee.co.jp^$third-party
||geoedge.be^$third-party
||getclicky.com^$third-party
||glance.inmobi.com^$third-party
||glbimg-ads.com^$third-party
||globalwebindex.net^$third-party
||go-mpulse.net^$third-party
||googleadservices.com^$third-party
||googlesyndication.com^$third-party
||googletagservices.com^$third-party
||gravitec.net^$third-party
||groundtruth.com^$third-party
||gumgum.com^$third-party
||h12-media.com^$third-party
||hellobar.com^$third-party
||hilltopads.com^$third-party
||hs-analytics.net^$third-party
||hsadspixel.net^$third-party
||i-mobile.co.jp^$third-party
||iasds01.com^$third-party
||ib.adnxs.com^$third-party
||id5-sync.com^$third-party
||igodigital.com^$third-party
||imedia.cz^$third-party
||imonomy.com^$third-party
||imrworldwide.com^$third-party
||inmobi-ads.com^$third-party
||inmobi.com^$third-party
||innovid.com^$third-party
||insightexpressai.com^$third-party
||inskinad.com^$third-party
||instinctiveads.com^$third-party
||intentiq.com^$third-party
||interclick.com^$third-party
||intergi.com^$third-party
||intermarkets.net^$third-party
||iponweb.net^$third-party
||ipredictive.com^$third-party
||iqm.com^$third-party
||iteratehq.com^$third-party
||ixiaa.com^$third-party
||izooto.com^$third-party
||jivox.com^$third-party
||jsrdn.com^$third-party
||juicyads.com^$third-party
||justpremium.com^$third-party
||justuno.com^$third-party
||kargo.com^$third-party
||kiosked.com^$third-party
||kissmetrics.com^$third-party
||komli.com^$third-party
||krxd.net^$third-party
||lijit.com^$third-party
||linkconnector.com^$third-party
||linksynergy.com^$third-party
||liveintent.com^$third-party
||liveramp.com^$third-party
||lkqd.net^$third-party
||lockerdome.com^$third-party
||log.byteoversea.com^$third-party
||loopme.com^$third-party
||lotame.com^$third-party
||lqm.io^$third-party
||lucidpress-ads.com^$third-party
||luminate.com^$third-party
||m6r.eu^$third-party
||madsone.com^$third-party
||magnetmail.net^$third-party
||marchex.com^$third-party
||marinsm.com^$third-party
||maxymiser.net^$third-party
||mediaiqdigital.com^$third-party
||mediamath.com^$third-party
||medianet.ad^$third-party
||mediavine.com^$third-party
||mediavoice.com^$third-party
||mgid.com^$third-party
||mmstat.com^$third-party
||moatads.com^$third-party
||moatpixel.com^$third-party
||mobfox.com^$third-party
||mondiad.com^$third-party
||monetag.com^$third-party
||mookie1.com^$third-party
||mopub.com^$third-party
||mxpnl.com^$third-party
||myvisualiq.net^$third-party
||nativeroll.tv^$third-party
||navdmp.com^$third-party
||nend.net^$third-party
||neustar.biz^$third-party
||nexac.com^$third-party
||notix.io^$third-party
||nr-data.net^$third-party
||nuggad.net^$third-party
||oadz.com^$third-party
||ofapi.link^$third-party
||omnitagjs.com^$third-party
||omniture.com^$third-party
||omtrdc.net^$third-party
||onaudience.com^$third-party
||onclicksuper.com^$third-party
||onetag-sys.com^$third-party
||onscroll.com^$third-party
||opentracker.net^$third-party
||openx.com^$third-party
||openx.net^$third-party
||orbsrv.com^$third-party
||outbrain.com^$third-party
||outbrainimg.com^$third-party
||owneriq.net^$third-party
||ozoneproject.com^$third-party
||pagead2.googlesyndication.com^$third-party
||pagefair.com^$third-party
||parsely.com^$third-party
||partner.googleadservices.com^$third-party
||pemsrv.com^$third-party
||permutive.com^$third-party
||petametrics.com^$third-party
||pixel-config.reddit.com^$third-party
||pixel.ad^$third-party
||pixel.quantserve.com^$third-party
||pixfuture.com^$third-party
||plista.com^$third-party
||polldaddy-ads.com^$third-party
||popads.net^$third-party
||popcash.net^$third-party
||postrelease.com^$third-party
||powerlinks.com^$third-party
||pro-market.net^$third-party
||programmatictrade.com^$third-party
||prreklama.com^$third-party
||pswec.com^$third-party
||pubfuture.com^$third-party
||pubmatic.com^$third-party
||pubmine.com^$third-party
||pubnation.com^$third-party
||pulsepoint.com^$third-party
||purch.com^$third-party
||pushalert.co^$third-party
||pushcrew.com^$third-party
||pushengage.com^$third-party
||pushground.com^$third-party
||pushhub.net^$third-party
||pushnami.com^$third-party
||pushpushgo.com^$third-party
||pushwoosh-ads.com^$third-party
||px.ads.linkedin.com^$third-party
||quantcast.com^$third-party
||quantcount.com^$third-party
||quantserve.com^$third-party
||quora-ads.com^$third-party
||rapidzer.com^$third-party
||rayjump.com^$third-party
||reachlocal.com^$third-party
||realytics.io^$third-party
||reklamport.com^$third-party
||reklamstore.com^$third-party
||relevant-digital.com^$third-party
||resonate.com^$third-party
||revcontent.com^$third-party
||revjet.com^$third-party
||rfihub.com^$third-party
||richaudience.com^$third-party
||richpush.co^$third-party
||rlcdn.com^$third-party
||rmtag.com^$third-party
||rnengage.com^$third-party
||rocketfuel.com^$third-party
||rollerads.com^$third-party
||rtbhouse.com^$third-party
||rtmark.net^$third-party
||rubiconproject.com^$third-party
||rundsp.com^$third-party
||sail-horizon.com^$third-party
||salesforceliveagent-ads.com^$third-party
||sas-ads.com^$third-party
||scorecardresearch.com^$third-party
||semasio.net^$third-party
||serving-sys.com^$third-party
||sharethrough.com^$third-party
||shinystat.com^$third-party
||simpli.fi^$third-party
||sitemeter.com^$third-party
||sitescout.com^$third-party
||sizmek.com^$third-party
||skimlinks.com^$third-party
||skimresources.com^$third-party
||smaato.net^$third-party
||smadex.com^$third-party
||smartadserver.com^$third-party
||smartclip.net^$third-party
||smetrics.com^$third-party
||snigelweb.com^$third-party
||sonobi.com^$third-party
||sovrn.com^$third-party
||sovrnadvisors.com^$third-party
||spotx.tv^$third-party
||spotxchange.com^$third-party
||springserve.com^$third-party
||sstats.adobe.com^$third-party
||stackadapt.com^$third-party
||steelhousemedia.com^$third-party
||stickyadstv.com^$third-party
||storygize.net^$third-party
||subscribers.com^$third-party
||sumome.com^$third-party
||supersonicads.com^$third-party
||syndication.exoclick.com^$third-party
||taboola.com^$third-party
||taboolasyndication.com^$third-party
||tag4arm.com^$third-party
||tapad.com^$third-party
||tapjoy.com^$third-party
||tapjoyads.com^$third-party
||tapsense.com^$third-party
||teads.tv^$third-party
||tealiumiq.com^$third-party
||tidaltv.com^$third-party
||tiqcdn.com^$third-party
||tns-counter.ru^$third-party
||toboads.com^$third-party
||tpc.googlesyndication.com^$third-party
||tr.snapchat.com^$third-party
||tracemyip.org^$third-party
||tradedoubler.com^$third-party
||tradetracker.net^$third-party
||trafficfactory.biz^$third-party
||trafficforce.com^$third-party
||trafficmanager-ads.net^$third-party
||trafmag.com^$third-party
||tremorhub.com^$third-party
||tribalfusion.com^$third-party
||triplelift.com^$third-party
||tru.am^$third-party
||truepush-ads.com^$third-party
||truoptik.com^$third-party
||trustx.org^$third-party
||turn.com^$third-party
||tvpixel.com^$third-party
||tynt.com^$third-party
||tyroo.com^$third-party
||ubembed.com^$third-party
||undertone.com^$third-party
||unrulymedia.com^$third-party
||upsellit.com^$third-party
||urbanairship-ads.com^$third-party
||valueclick.com^$third-party
||vdopia.com^$third-party
||vertamedia.com^$third-party
||vibrantmedia.com^$third-party
||vidcrunch.com^$third-party
||videoplaza.tv^$third-party
||vidoomy.com^$third-party
||viglink.com^$third-party
||vindicosuite.com^$third-party
||virtualmeasures.com^$third-party
||visualwebsiteoptimizer.com^$third-party
||vizu.com^$third-party
||vrtcal.com^$third-party
||vserv.mobi^$third-party
||vservdsp.com^$third-party
||vungle.com^$third-party
||w55c.net^$third-party
||weborama.com^$third-party
||weborama.fr^$third-party
||webpushr.com^$third-party
||webtrends.com^$third-party
||webtrendslive.com^$third-party
||wedolook.com^$third-party
||whitepages-ads.com^$third-party
||widespace.com^$third-party
||wigetmedia.com^$third-party
||wishabi.com^$third-party
||wunderloop.net^$third-party
||xad.com^$third-party
||xaxis.com^$third-party
||xg4ken.com^$third-party
||xiti.com^$third-party
||yandexadexchange.net^$third-party
||yieldbird.com^$third-party
||yieldlab.net^$third-party
||yieldmo.com^$third-party
||yieldoptimizer.com^$third-party
||yimg-ads.com^$third-party
||yldbt.com^$third-party
||yospace-ads.com^$third-party
||yume.com^$third-party
||zedo.com^$third-party
||zedoads.com^$third-party
||zemanta.com^$third-party
||zeotap.com^$third-party
||zerads.com^$third-party
||zergnet.com^$third-party
||zeropark.com^$third-party
||zeta-ads.com^$third-party
||ziffdavis-ads.com^$third-party
||zqtk.net^$third-party
||zucks.net^$third-party
||zypmedia.com^$third-party
GHOSTLEAF_EOF
cat > tooling/ghostleaf-adult.txt <<'GHOSTLEAF_EOF'
! GhostLeaf adult-site block list (starter list, one domain per line, subdomains included automatically).
! Used only when "Adult and piracy sites" blocking is switched on for an identity. Off by default.
! This is a starter list of the largest sites, written by hand. It is not complete and new sites appear daily.
pornhub.com
pornhubpremium.com
thumbzilla.com
xvideos.com
xvideos2.com
xnxx.com
xhamster.com
xhamster2.com
xhamsterlive.com
redtube.com
youporn.com
youjizz.com
spankbang.com
eporner.com
tube8.com
porn.com
pornone.com
pornpics.com
porntrex.com
beeg.com
tnaflix.com
drtuber.com
4tube.com
txxx.com
hclips.com
motherless.com
sex.com
brazzers.com
bangbros.com
realitykings.com
naughtyamerica.com
mofos.com
digitalplayground.com
twistys.com
kink.com
chaturbate.com
stripchat.com
bongacams.com
livejasmin.com
cam4.com
myfreecams.com
camsoda.com
flirt4free.com
onlyfans.com
fansly.com
manyvids.com
clips4sale.com
hotmovies.com
adultfriendfinder.com
nutaku.net
e-hentai.org
exhentai.org
nhentai.net
hanime.tv
rule34.xxx
rule34video.com
literotica.com
xxx.com
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/filters_data.js <<'GHOSTLEAF_EOF'
var GHOSTLEAF_FILTERS = null;
GHOSTLEAF_EOF
cat > tooling/verify_rules.js <<'GHOSTLEAF_EOF'
#!/usr/bin/env node
'use strict';
// Checks a compiled rule set before it is published or shipped: it must be big enough, must still block known
// ads, and must NOT block banking, government, sign-in, payment or ordinary first-party files.
// Usage: node tooling/verify_rules.js --rules rules.json [--assets android/app/src/main/assets/ghostleaf/] [--min-ads N] [--min-priv N]
const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');

const args = {};
for (let i = 2; i < process.argv.length; i += 2) args[process.argv[i].replace(/^--/, '')] = process.argv[i + 1];
const dir = (args.assets || 'android/app/src/main/assets/ghostleaf/').replace(/\/?$/, '/');
if (!args.rules) { console.error('--rules is required'); process.exit(2); }
const data = JSON.parse(fs.readFileSync(args.rules, 'utf8').replace(/^\s*var GHOSTLEAF_FILTERS\s*=\s*/, '').replace(/;\s*$/, ''));
const minAds = Number(args['min-ads'] || 50);
const minPriv = Number(args['min-priv'] || 0);

const count = (set) => {
  let n = 0;
  for (const side of [set.block]) {
    for (const k of Object.keys(side.h || {})) n += side.h[k].length;
    for (const k of Object.keys(side.t || {})) n += side.t[k].length;
    n += (side.g || []).length;
  }
  return n;
};
const ads = count(data.net.ads), priv = count(data.net.priv);
assert.ok(ads >= minAds, 'advertising rules: ' + ads + ' (need at least ' + minAds + ')');
assert.ok(priv >= minPriv, 'analytics rules: ' + priv + ' (need at least ' + minPriv + ')');
assert.ok(Array.isArray(data.adult) && data.adult.length > 20, 'adult list is missing');
assert.ok(/^\d{14}$/.test(String(data.stamp)), 'stamp must be a UTC timestamp, got ' + data.stamp);

let requestHandler = null, mh = null;
const browser = {
  runtime: { onMessage: { addListener(h) { mh = h; } } }, tabs: { onRemoved: { addListener() {} } },
  webRequest: { onBeforeRequest: { addListener(h) { requestHandler = h; } } }
};
const hostsFile = fs.existsSync(dir + 'blocked_hosts.js') ? fs.readFileSync(dir + 'blocked_hosts.js', 'utf8') : 'var GHOSTLEAF_RULES_BY_CATEGORY = {}; var GHOSTLEAF_BLOCKED_HOSTS = [];';
const source = hostsFile + '\nvar GHOSTLEAF_FILTERS = ' + JSON.stringify(data) + ';\n' + fs.readFileSync(dir + 'background.js', 'utf8');
vm.runInNewContext(source, { browser, URL, Set, Map, Object, String, Number, Math, Array, RegExp, Promise });
const hit = (url, type, origin) => requestHandler({ url, tabId: 1, type, originUrl: origin }).cancel === true;

assert.equal(hit('https://securepubads.g.doubleclick.net/tag/js/gpt.js', 'script', 'https://example.com/'), true, 'known ad script must be blocked');
assert.equal(hit('https://www.google-analytics.com/analytics.js', 'script', 'https://example.com/'), true, 'known tracker must be blocked');

const dnb = [
  'onlinesbi.sbi', 'sbi.co.in', 'hdfcbank.com', 'icicibank.com', 'axisbank.com', 'kotak.com', 'paytm.com', 'phonepe.com',
  'razorpay.com', 'npci.org.in', 'zerodha.com', 'groww.in', 'policybazaar.com', 'uidai.gov.in', 'incometax.gov.in',
  'gst.gov.in', 'digilocker.gov.in', 'passportindia.gov.in', 'epfindia.gov.in', 'irctc.co.in', 'wikipedia.org', 'github.com',
  'netflix.com', 'chatgpt.com', 'claude.ai', 'whatsapp.com', 'canva.com', 'live.com', 'microsoft.com', 'google.com', 'youtube.com',
  'amazon.in', 'flipkart.com', 'reddit.com', 'x.com', 'linkedin.com', 'instagram.com', 'facebook.com', 'apple.com', 'paypal.com'
];
const problems = [];
const check = (url, type, origin, why) => { if (hit(url, type, origin)) problems.push(why + ': ' + url + ' (' + type + ')'); };
for (const d of dnb) {
  const page = 'https://www.' + d + '/login';
  for (const [path, type] of [['/', 'main_frame'], ['/static/app.js', 'script'], ['/assets/main.css', 'stylesheet'], ['/api/v1/session', 'xmlhttprequest'],
    ['/assets/logo.png', 'image'], ['/embed', 'sub_frame'], ['/fonts/a.woff2', 'font'], ['/login', 'main_frame']]) {
    check('https://www.' + d + path, type, type === 'main_frame' ? undefined : page, 'first-party file blocked');
  }
}
for (const [url, type] of [
  ['https://www.google.com/recaptcha/api.js', 'script'], ['https://www.gstatic.com/recaptcha/releases/x/recaptcha__en.js', 'script'],
  ['https://www.google.com/recaptcha/api2/anchor?k=1', 'sub_frame'], ['https://challenges.cloudflare.com/turnstile/v0/api.js', 'script'],
  ['https://js.hcaptcha.com/1/api.js', 'script'], ['https://checkout.razorpay.com/v1/checkout.js', 'script'],
  ['https://api.razorpay.com/v1/standard_checkout/payments', 'xmlhttprequest'], ['https://accounts.google.com/gsi/client', 'script'],
  ['https://login.microsoftonline.com/common/oauth2/v2.0/authorize', 'sub_frame'],
  ['https://appleid.cdn-apple.com/appleauth/static/jsapi/appleid/1/en_US/appleid.auth.js', 'script'],
  ['https://js.stripe.com/v3/', 'script'], ['https://www.paypal.com/sdk/js?client-id=x', 'script'],
  ['https://upload.wikimedia.org/wikipedia/commons/a/a9/logo.png', 'image'], ['https://github.githubassets.com/assets/app.js', 'script'],
  ['https://fonts.gstatic.com/s/roboto/v30/x.woff2', 'font'], ['https://fonts.googleapis.com/css2?family=Roboto', 'stylesheet'],
  ['https://cdn.jsdelivr.net/npm/vue@3/dist/vue.global.js', 'script'], ['https://cdnjs.cloudflare.com/ajax/libs/jquery/3.7.1/jquery.min.js', 'script'],
  ['https://www.youtube.com/s/player/abc/player_ias.vflset/en_US/base.js', 'script'], ['https://www.youtube.com/youtubei/v1/player?key=x', 'xmlhttprequest']
]) check(url, type, 'https://www.sbi.co.in/login', 'sign-in, payment or shared infrastructure blocked');
const yt = 'https://www.youtube.com/watch?v=x';
check('https://www.youtube.com/watch?v=x', 'main_frame', undefined, 'YouTube page blocked');
check('https://i.ytimg.com/vi/abc/hqdefault.jpg', 'image', yt, 'YouTube thumbnail blocked');
check('https://rr1---sn-abc.googlevideo.com/videoplayback?id=1', 'media', yt, 'YouTube video stream blocked');
check('https://x.com/i/api/graphql/abc/HomeTimeline', 'xmlhttprequest', 'https://x.com/home', 'X timeline blocked');
const adultList = fs.readFileSync('tooling/ghostleaf-adult.txt', 'utf8').split('\n').map((l) => l.trim()).filter((l) => l && !l.startsWith('!'));
for (const d of dnb) for (const a of adultList) if (a === d || a.endsWith('.' + d) || d.endsWith('.' + a)) problems.push('adult list contains protected site ' + d);
for (const a of data.adult) for (const d of dnb) if (a === d || a.endsWith('.' + d)) problems.push('compiled adult list contains protected site ' + d);
if (problems.length) {
  console.error('Rule set REJECTED, ' + problems.length + ' problem(s):');
  for (const p of problems.slice(0, 40)) console.error('  ' + p);
  process.exit(1);
}
console.log('Rule set OK: ' + ads + ' advertising rules, ' + priv + ' analytics rules, stamp ' + data.stamp);
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/update_config.js <<'GHOSTLEAF_EOF'
var GHOSTLEAF_UPDATE = { url: '', key: '', auto: true };
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/assets/ghostleaf/manifest.json)"
cat > android/app/src/main/assets/ghostleaf/manifest.json <<'GHOSTLEAF_EOF'
{
  "manifest_version": 2,
  "name": "GhostLeaf page tools",
  "version": "2.0",
  "description": "Built-in privacy and page tools. No third-party add-ons or remote code.",
  "browser_specific_settings": { "gecko": { "id": "ghostleaf@ghostleaf.app" } },
  "permissions": ["nativeMessaging", "nativeMessagingFromContent", "geckoViewAddons", "webRequest", "webRequestBlocking", "storage", "unlimitedStorage", "<all_urls>"],
  "web_accessible_resources": ["resources/*"],
  "background": {"scripts": ["blocked_hosts.js", "filters_data.js", "update_config.js", "background.js"]},
  "content_scripts": [
    {
      "matches": ["https://*/*"],
      "js": ["behavior.js", "content.js"],
      "run_at": "document_start",
      "all_frames": false
    }
  ]
}
GHOSTLEAF_EOF
mkdir -p android/app/src/main/assets/ghostleaf/resources
cat > android/app/src/main/assets/ghostleaf/resources/blocked.html <<'GHOSTLEAF_EOF'
<!doctype html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Blocked</title>
<style>html,body{height:100%;margin:0;background:#0f1412;color:#9aa8a1;font:15px system-ui,sans-serif}
body{display:flex;align-items:center;justify-content:center;text-align:center}p{margin:6px 0}b{color:#cfe3d8}</style></head>
<body><div><p><b>Blocked by GhostLeaf</b></p><p id="w"></p><p id="h"></p></div>
<script>try{var v=decodeURIComponent(location.hash.slice(1)).split('|');document.getElementById('h').textContent=v[0]+(v[1]?' ('+v[1]+')':'');if(v[1]==='adult')document.getElementById('w').textContent='Warning: adult content is blocked on this browser.';}catch(e){}</script>
</body></html>
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/resources/googletag.js <<'GHOSTLEAF_EOF'
// GhostLeaf stand-in for Google Publisher Tag. Pages that expect googletag to exist keep working;
// no ad is ever requested or shown.
(function () {
  'use strict';
  var w = window;
  var previous = w.googletag;
  function noopObject(overrides) {
    var store = overrides || {};
    var target = function () {};
    var proxy = new Proxy(target, {
      get: function (t, key) {
        if (typeof key === 'symbol' || key === 'then') return undefined;
        if (Object.prototype.hasOwnProperty.call(store, key)) return store[key];
        return function () { return proxy; };
      },
      set: function (t, key, value) { store[key] = value; return true; },
      has: function () { return true; },
      apply: function () { return proxy; }
    });
    return proxy;
  }
  var slot = noopObject({
    getSlotElementId: function () { return ''; }, getAdUnitPath: function () { return ''; }, getTargeting: function () { return []; },
    getTargetingKeys: function () { return []; }, get: function () { return null; }, getResponseInformation: function () { return null; },
    getSizes: function () { return []; }, getServices: function () { return []; }
  });
  var pubads = noopObject({
    getSlots: function () { return []; }, getTargeting: function () { return []; }, getTargetingKeys: function () { return []; },
    get: function () { return null; }, isInitialLoadDisabled: function () { return true; }, removeEventListener: function () { return true; },
    getVersion: function () { return ''; }
  });
  var sizeBuilder = noopObject({ build: function () { return []; } });
  var queue = {
    push: function () {
      for (var i = 0; i < arguments.length; i++) {
        try { if (typeof arguments[i] === 'function') arguments[i].call(w); } catch (e) { /* a page callback failed; ignore */ }
      }
      return 0;
    }
  };
  var api = noopObject({
    apiReady: true, pubadsReady: true, cmd: queue,
    defineSlot: function () { return slot; }, defineOutOfPageSlot: function () { return slot; },
    pubads: function () { return pubads; }, sizeMapping: function () { return sizeBuilder; },
    getVersion: function () { return ''; }, enums: {}
  });
  var waiting = previous && previous.cmd && typeof previous.cmd.length === 'number' ? Array.prototype.slice.call(previous.cmd) : [];
  w.googletag = api;
  for (var k = 0; k < waiting.length; k++) queue.push(waiting[k]);
})();
GHOSTLEAF_EOF
mkdir -p android/app/src/main/assets/ghostleaf/resources
cat > android/app/src/main/assets/ghostleaf/resources/adsbygoogle.js <<'GHOSTLEAF_EOF'
// GhostLeaf stand-in for Google AdSense. Pages that push to adsbygoogle keep working; no ad is requested.
(function () {
  'use strict';
  var w = window;
  var list = Array.isArray(w.adsbygoogle) ? w.adsbygoogle : [];
  list.loaded = true;
  list.push = function () { return 0; };
  w.adsbygoogle = list;
})();
GHOSTLEAF_EOF
mkdir -p android/app/src/main/assets/ghostleaf/resources
cat > android/app/src/main/assets/ghostleaf/resources/analytics.js <<'GHOSTLEAF_EOF'
// GhostLeaf stand-in for Google Analytics (analytics.js and ga.js). Page code that calls ga() or _gaq keeps working
// and callbacks that pages wait for are still called; nothing is sent.
(function () {
  'use strict';
  var w = window;
  var queued = w.ga && w.ga.q ? Array.prototype.slice.call(w.ga.q) : [];
  var tracker = { get: function () { return undefined; }, set: function () {}, send: function () {}, name: 't0' };
  function ga() {
    var args = arguments;
    if (typeof args[0] === 'function') { try { args[0](tracker); } catch (e) { /* ignore */ } return; }
    for (var i = 0; i < args.length; i++) {
      var item = args[i];
      if (item && typeof item === 'object' && typeof item.hitCallback === 'function') {
        setTimeout(function (cb) { return function () { try { cb(); } catch (e) { /* ignore */ } }; }(item.hitCallback), 0);
      }
    }
  }
  ga.create = function () { return tracker; };
  ga.getByName = function () { return tracker; };
  ga.getAll = function () { return [tracker]; };
  ga.remove = function () {};
  ga.loaded = true;
  w.GoogleAnalyticsObject = 'ga';
  w.ga = ga;
  for (var k = 0; k < queued.length; k++) { try { ga.apply(w, queued[k]); } catch (e) { /* ignore */ } }
  var oldQueue = Array.isArray(w._gaq) ? w._gaq.slice() : [];
  w._gaq = {
    push: function () {
      for (var i = 0; i < arguments.length; i++) { try { if (typeof arguments[i] === 'function') arguments[i](); } catch (e) { /* ignore */ } }
      return 1;
    }
  };
  w._gaq.push.apply(w._gaq, oldQueue);
})();
GHOSTLEAF_EOF
mkdir -p android/app/src/main/assets/ghostleaf/resources
cat > android/app/src/main/assets/ghostleaf/resources/gtm.js <<'GHOSTLEAF_EOF'
// GhostLeaf stand-in for Google Tag Manager and gtag.js. dataLayer keeps working and the callbacks that checkout
// and form pages wait for are still called; no tag is loaded.
(function () {
  'use strict';
  var w = window;
  var layer = w.dataLayer = w.dataLayer || [];
  function run(item) {
    try {
      if (item && typeof item === 'object') {
        var cb = item.eventCallback || item.hitCallback;
        if (typeof cb === 'function') setTimeout(function () { try { cb(); } catch (e) { /* ignore */ } }, 0);
      }
    } catch (e) { /* ignore */ }
  }
  for (var i = 0; i < layer.length; i++) run(layer[i]);
  var original = layer.push;
  layer.push = function () {
    for (var j = 0; j < arguments.length; j++) run(arguments[j]);
    return original.apply(layer, arguments);
  };
  w.google_tag_manager = w.google_tag_manager || {};
  if (typeof w.gtag !== 'function') w.gtag = function () { layer.push(arguments); };
})();
GHOSTLEAF_EOF
mkdir -p android/app/src/main/assets/ghostleaf/resources
cat > android/app/src/main/assets/ghostleaf/resources/ima3.js <<'GHOSTLEAF_EOF'
// GhostLeaf stand-in for the Google IMA video-ad SDK. Players ask for an ad, get an "ad error" straight away and
// carry on with the video itself.
(function () {
  'use strict';
  var w = window;
  var g = w.google = w.google || {};
  function Emitter() { this.handlers = {}; }
  Emitter.prototype.addEventListener = function (type, fn) { (this.handlers[type] = this.handlers[type] || []).push(fn); };
  Emitter.prototype.removeEventListener = function (type, fn) {
    var list = this.handlers[type] || [];
    var at = list.indexOf(fn);
    if (at >= 0) list.splice(at, 1);
  };
  Emitter.prototype.emit = function (type, event) {
    var list = (this.handlers[type] || []).slice();
    for (var i = 0; i < list.length; i++) { try { list[i](event); } catch (e) { /* ignore */ } }
  };
  function AdError() {}
  AdError.prototype.getErrorCode = function () { return 1005; };
  AdError.prototype.getVastErrorCode = function () { return 900; };
  AdError.prototype.getMessage = function () { return 'Ads are not available.'; };
  AdError.prototype.toString = function () { return 'AdError 1005: Ads are not available.'; };
  function AdErrorEvent(error) { this.type = 'adError'; this.error = error; }
  AdErrorEvent.prototype.getError = function () { return this.error; };
  AdErrorEvent.Type = { AD_ERROR: 'adError' };
  function AdsLoader() { Emitter.call(this); }
  AdsLoader.prototype = Object.create(Emitter.prototype);
  AdsLoader.prototype.requestAds = function () {
    var self = this;
    setTimeout(function () { self.emit('adError', new AdErrorEvent(new AdError())); }, 0);
  };
  AdsLoader.prototype.contentComplete = function () {};
  AdsLoader.prototype.destroy = function () {};
  AdsLoader.prototype.getSettings = function () { return new ImaSdkSettings(); };
  AdsLoader.prototype.getVersion = function () { return '3.0.0'; };
  function AdsManagerLoadedEvent() {}
  AdsManagerLoadedEvent.Type = { ADS_MANAGER_LOADED: 'adsManagerLoaded' };
  function AdDisplayContainer() {}
  AdDisplayContainer.prototype.initialize = function () {};
  AdDisplayContainer.prototype.destroy = function () {};
  function AdsRequest() {}
  function AdsRenderingSettings() {}
  function ImaSdkSettings() {}
  ImaSdkSettings.prototype.setVpaidMode = function () {};
  ImaSdkSettings.prototype.setLocale = function () {};
  ImaSdkSettings.prototype.setPlayerType = function () {};
  ImaSdkSettings.prototype.setPlayerVersion = function () {};
  ImaSdkSettings.prototype.setAutoPlayAdBreaks = function () {};
  ImaSdkSettings.prototype.setNumRedirects = function () {};
  ImaSdkSettings.prototype.getVersion = function () { return '3.0.0'; };
  ImaSdkSettings.VpaidMode = { DISABLED: 0, ENABLED: 1, INSECURE: 2 };
  g.ima = {
    AdsLoader: AdsLoader, AdsManagerLoadedEvent: AdsManagerLoadedEvent, AdDisplayContainer: AdDisplayContainer, AdsRequest: AdsRequest,
    AdsRenderingSettings: AdsRenderingSettings, ImaSdkSettings: ImaSdkSettings, AdError: AdError, AdErrorEvent: AdErrorEvent,
    settings: new ImaSdkSettings(), VERSION: '3.0.0',
    ViewMode: { NORMAL: 'normal', FULLSCREEN: 'fullscreen' },
    AdEvent: { Type: { LOADED: 'loaded', STARTED: 'start', COMPLETE: 'complete', ALL_ADS_COMPLETED: 'allAdsCompleted', SKIPPED: 'skip' } }
  };
})();
GHOSTLEAF_EOF
mkdir -p android/app/src/main/assets/ghostleaf/resources
cat > android/app/src/main/assets/ghostleaf/resources/bait.js <<'GHOSTLEAF_EOF'
// GhostLeaf stand-in for the small "ads.js" bait files that sites use to detect ad blockers. They look for a variable
// this file sets; with it set, the site sees nothing unusual.
(function () {
  'use strict';
  var w = window;
  w.canRunAds = true;
  w.isAdBlockActive = false;
  w.adBlockDetected = false;
})();
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/behavior.js <<'GHOSTLEAF_EOF'
// GhostLeaf behaviour-based ad detection. Besides fixed rules, this looks at what an element does and how it looks:
// ad-sized frames from other sites, containers that carry ad markers around a frame, invisible full-page links that
// steal taps, and "turn off your ad blocker" walls. It never touches banking or government sites (the background
// page tells the content script when a site is protected) and never hides video players, forms or pages' own text.
var ghostleafBehavior = (function () {
  'use strict';
  var AD_SIZES = {
    '300x250': 1, '336x280': 1, '728x90': 1, '970x90': 1, '970x250': 1, '468x60': 1, '320x50': 1, '320x100': 1,
    '160x600': 1, '120x600': 1, '300x600': 1, '300x50': 1, '250x250': 1, '200x200': 1, '980x120': 1, '750x100': 1
  };
  var EMBED_OK = [
    'youtube.com', 'youtube-nocookie.com', 'vimeo.com', 'twitch.tv', 'dailymotion.com', 'facebook.com', 'instagram.com', 'x.com',
    'twitter.com', 'tiktok.com', 'spotify.com', 'soundcloud.com', 'google.com', 'gstatic.com', 'recaptcha.net', 'hcaptcha.com',
    'cloudflare.com', 'stripe.com', 'paypal.com', 'razorpay.com', 'codepen.io', 'jsfiddle.net', 'openstreetmap.org', 'mapbox.com',
    'disqus.com', 'typeform.com', 'calendly.com', 'zoom.us', 'microsoft.com', 'live.com', 'apple.com', 'wikipedia.org', 'wikimedia.org',
    'github.com', 'githubusercontent.com', 'googleusercontent.com', 'netflix.com', 'jwplayer.com', 'jwpcdn.com', 'brightcove.net',
    'vidyard.com', 'wistia.com', 'wistia.net', 'loom.com', 'cdn.embedly.com', 'embedly.com', 'flickr.com', 'imgur.com'
  ];
  var TOKEN_RE = /(?:^|[\s_-])(?:ad|ads|adv|advert|adverts|advertisement|advertisements|adslot|adunit|adbox|adwrap|adwrapper|adcontainer|banner-ad|bannerad|sponsored|dfp)(?:$|[\s_-])/;
  var WALL_RE = /(?:ad[\s-]?block(?:er|ing)?|disable (?:your )?ad(?:s|[\s-]?block)|turn off (?:your )?ad|whitelist (?:us|this site)|allow ads|ads? (?:help|support|keep|pay))/i;
  function sizeKey(w, h) { return Math.round(w) + 'x' + Math.round(h); }
  function sizeMatches(w, h) {
    if (!(w > 0 && h > 0)) return false;
    for (var dx = -3; dx <= 3; dx += 1) {
      for (var dy = -3; dy <= 3; dy += 1) {
        if (AD_SIZES[sizeKey(w + dx, h + dy)]) return true;
      }
    }
    return false;
  }
  function hostIn(host, list) {
    for (var i = 0; i < list.length; i++) {
      if (host === list[i] || host.slice(-(list[i].length + 1)) === '.' + list[i]) return true;
    }
    return false;
  }
  function registrable(host) {
    var parts = host.split('.');
    if (parts.length <= 2) return host;
    var last = parts[parts.length - 1], second = parts[parts.length - 2];
    var take = (last.length === 2 && second.length <= 3) ? 3 : 2;
    return parts.slice(-take).join('.');
  }
  function sameSite(a, b) { return !!a && !!b && registrable(a) === registrable(b); }

  // f: plain facts about one element. Returns '' when the element looks normal, otherwise why it looks like an ad.
  function judge(f) {
    if (!f || f.hasVideo || f.hasForm) return '';
    if (f.tag === 'iframe' && f.srcHost && hostIn(f.srcHost, EMBED_OK)) return '';
    if (f.markers) return 'ad markers';
    if (f.tag === 'iframe' && f.thirdParty && sizeMatches(f.width, f.height)) return 'ad-sized frame from another site';
    if ((f.hasFrame || sizeMatches(f.width, f.height)) && f.textLen < 200 && TOKEN_RE.test(f.idClass || '')) return 'ad container';
    if ((f.tag === 'a' || f.tag === 'iframe') && f.thirdParty && (f.position === 'fixed' || f.position === 'absolute') &&
        f.coverW >= 0.85 && f.coverH >= 0.85 && f.zIndex >= 100 && (f.opacity <= 0.05 || f.transparentBg) && f.textLen === 0) {
      return 'invisible full-page overlay';
    }
    return '';
  }
  function isWall(f) {
    if (!f || f.position !== 'fixed' && f.position !== 'absolute') return false;
    if (f.coverW < 0.5 || f.coverH < 0.4 || f.zIndex < 10) return false;
    return f.textLen > 0 && f.textLen < 700 && WALL_RE.test(f.text || '');
  }

  // ---- DOM side ----
  var observer = null;
  var timer = null;
  var pending = [];
  var hidden = 0;
  var pageHost = '';
  var unlockStyle = null;
  function hostOfUrl(url) {
    try { return new URL(url, location.href).hostname.toLowerCase().replace(/\.$/, ''); } catch (e) { return ''; }
  }
  function numeric(v, d) { var n = parseFloat(v); return isNaN(n) ? d : n; }
  function featuresOf(el) {
    var tag = (el.tagName || '').toLowerCase();
    var rect = el.getBoundingClientRect();
    var style = window.getComputedStyle(el);
    var vw = window.innerWidth || 1, vh = window.innerHeight || 1;
    var link = tag === 'iframe' ? (el.getAttribute('src') || '') : tag === 'a' ? (el.getAttribute('href') || '') : '';
    var srcHost = link ? hostOfUrl(link) : '';
    var text = (el.textContent || '').replace(/\s+/g, ' ').trim();
    var bg = style.backgroundColor || '';
    return {
      tag: tag, width: rect.width, height: rect.height, srcHost: srcHost,
      thirdParty: !!srcHost && !sameSite(srcHost, pageHost),
      idClass: ((el.id || '') + ' ' + (typeof el.className === 'string' ? el.className : '')).toLowerCase(),
      markers: !!(el.getAttribute('data-ad-slot') || el.getAttribute('data-ad-client') || el.getAttribute('data-google-query-id') || el.getAttribute('data-adsbygoogle-status')),
      hasFrame: !!el.querySelector('iframe, ins'),
      hasVideo: !!el.querySelector('video, audio') || tag === 'video',
      hasForm: !!el.querySelector('input, textarea, select, form, button'),
      textLen: text.length, text: text.slice(0, 700),
      position: style.position, zIndex: numeric(style.zIndex, 0), opacity: numeric(style.opacity, 1),
      transparentBg: bg === 'transparent' || /rgba\(\s*0\s*,\s*0\s*,\s*0\s*,\s*0\s*\)/.test(bg),
      coverW: rect.width / vw, coverH: rect.height / vh
    };
  }
  function hide(el) {
    try {
      el.style.setProperty('display', 'none', 'important');
      el.setAttribute('data-ghostleaf-hidden', '1');
      hidden += 1;
    } catch (e) { /* element removed meanwhile */ }
  }
  function unlockScroll() {
    try {
      if (unlockStyle || !document.documentElement) return;
      unlockStyle = document.createElement('style');
      unlockStyle.textContent = 'html,body{overflow:auto !important;position:static !important;}';
      (document.head || document.documentElement).appendChild(unlockStyle);
    } catch (e) { /* no document yet */ }
  }
  function check(el) {
    if (!el || el.nodeType !== 1 || el.getAttribute('data-ghostleaf-hidden') === '1') return;
    var tag = (el.tagName || '').toLowerCase();
    if (tag === 'html' || tag === 'body' || tag === 'head' || tag === 'script' || tag === 'style' || tag === 'video') return;
    var f = featuresOf(el);
    if (judge(f)) { hide(el); return; }
    if (el.parentNode === document.body && isWall(f)) { hide(el); unlockScroll(); }
  }
  function candidates(root) {
    var out = [];
    try {
      if (root.nodeType !== 1) return out;
      var tag = (root.tagName || '').toLowerCase();
      if (tag === 'iframe' || tag === 'ins' || tag === 'a' || (root.parentNode === document.body)) out.push(root);
      var found = root.querySelectorAll ? root.querySelectorAll('iframe, ins, a[target="_blank"], [data-ad-slot], [data-ad-client], [id], [class]') : [];
      for (var i = 0; i < found.length && out.length < 400; i++) {
        var el = found[i];
        var t = (el.tagName || '').toLowerCase();
        if (t === 'iframe' || t === 'ins' || t === 'a') { out.push(el); continue; }
        var ic = ((el.id || '') + ' ' + (typeof el.className === 'string' ? el.className : '')).toLowerCase();
        if (TOKEN_RE.test(ic) || el.getAttribute('data-ad-slot') || el.getAttribute('data-ad-client')) out.push(el);
      }
    } catch (e) { /* ignore odd nodes */ }
    return out;
  }
  function flush() {
    timer = null;
    var work = pending;
    pending = [];
    var seen = 0;
    for (var i = 0; i < work.length && seen < 500; i++) {
      var list = candidates(work[i]);
      for (var j = 0; j < list.length && seen < 500; j++) { check(list[j]); seen += 1; }
    }
  }
  function queue(node) {
    pending.push(node);
    if (pending.length > 200) pending = pending.slice(-200);
    if (!timer) timer = setTimeout(flush, 1000);
  }
  function start() {
    try {
      if (observer || !document.documentElement) return;
      pageHost = (location.hostname || '').toLowerCase();
      observer = new MutationObserver(function (records) {
        for (var i = 0; i < records.length; i++) {
          var added = records[i].addedNodes;
          for (var j = 0; j < added.length; j++) if (added[j].nodeType === 1) queue(added[j]);
        }
      });
      observer.observe(document.documentElement, { childList: true, subtree: true });
      var first = function () { queue(document.documentElement); };
      if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', first); else first();
      setTimeout(first, 2500);
      setTimeout(first, 7000);
    } catch (e) { /* page does not allow observers */ }
  }
  function stop() {
    try {
      if (observer) { observer.disconnect(); observer = null; }
      if (timer) { clearTimeout(timer); timer = null; }
      pending = [];
      if (unlockStyle) { unlockStyle.remove(); unlockStyle = null; }
    } catch (e) { /* ignore */ }
  }
  return { judge: judge, isWall: isWall, sizeMatches: sizeMatches, sameSite: sameSite, start: start, stop: stop, hiddenCount: function () { return hidden; }, check: check, setPageHost: function (h) { pageHost = h; } };
})();
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/resources/noop.js <<'GHOSTLEAF_EOF'
// intentionally empty
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/background.js <<'GHOSTLEAF_EOF'
'use strict';
const ruleCategories = GHOSTLEAF_RULES_BY_CATEGORY || {};
const categoryNames = ['advertising', 'analytics', 'social', 'attribution'];
const tabConfigs = new Map();
// The last configuration any page of this identity sent. A brand-new tab asks for its first page before any page
// script exists, so without this the first address typed in a tab would be checked with default settings.
let lastTabConfig = null;
function cfgFor(tabId, firstPage) {
  return tabConfigs.get(tabId) || (firstPage && lastTabConfig) || normalizeTabConfig(null);
}
if (typeof browser !== 'undefined' && browser.storage && browser.storage.local && typeof browser.storage.local.get === 'function') {
  try { browser.storage.local.get('tabcfg').then((r) => { if (r && r.tabcfg && !lastTabConfig) lastTabConfig = normalizeTabConfig(r.tabcfg); }, () => {}); } catch (_) { /* storage unavailable */ }
}
function normalizeHost(value) {
  const host = String(value || '').trim().toLowerCase().replace(/\.$/, '');
  if (host.length > 253 || !/^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)(?:\.(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?))+$/.test(host)) return '';
  return host;
}
function normalizeTabConfig(input) {
  const cfg = input && typeof input === 'object' ? input : {};
  const categories = cfg.categories && typeof cfg.categories === 'object' ? cfg.categories : {};
  return {
    categories: Object.assign(Object.fromEntries(categoryNames.map((key) => [key, categories[key] !== false])), { adult: categories.adult === true, learned: categories.learned !== false }),
    allow: Array.isArray(cfg.allow) ? cfg.allow.map(normalizeHost).filter(Boolean) : [],
    block: Array.isArray(cfg.block) ? cfg.block.map(normalizeHost).filter(Boolean) : []
  };
}
browser.runtime.onMessage.addListener((message, sender) => {
  if (!message || !sender || !sender.tab || !Number.isInteger(sender.tab.id)) return undefined;
  if (message.cmd === 'ghostleaf-tab-config') {
    const norm = normalizeTabConfig(message.config);
    tabConfigs.set(sender.tab.id, norm);
    lastTabConfig = norm;
    try { if (browser.storage && browser.storage.local) browser.storage.local.set({ tabcfg: norm }); } catch (_) { /* keep in memory only */ }
    return Promise.resolve({ ok: true });
  }
  if (message.cmd === 'ghostleaf-stats') return Promise.resolve(statsFor(sender.tab.id));
  if (message.cmd === 'ghostleaf-yt-formats') return ytFormats(message.videoId, sender.tab.id, message);
  if (message.cmd === 'ghostleaf-probe') return Promise.resolve(probeReport(sender.tab.id));
  if (message.cmd === 'ghostleaf-rules') return Promise.resolve(rulesReport());
  if (message.cmd === 'ghostleaf-rules-update') return checkForUpdate().then(() => rulesReport());
  if (message.cmd === 'ghostleaf-rules-remove') return Promise.resolve(forgetSite(message.site));
  if (message.cmd === 'ghostleaf-cosmetic') {
    let pageHost = '';
    try { pageHost = new URL(sender.url || (sender.tab && sender.tab.url) || '').hostname.toLowerCase().replace(/\.$/, ''); } catch (_) { pageHost = ''; }
    return Promise.resolve({ css: pageHost ? cosmeticCss(pageHost) : '', protected: !pageHost || isProtectedHost(pageHost) });
  }
  return undefined;
});
// ---- Video downloader: asks YouTube's own player service for plain stream links. Links that are scrambled
// (signatureCipher), DRM protected or not on googlevideo.com are never used.
const YT_VERSION = '1.60.19';
const YT_UA = 'com.google.android.apps.youtube.vr.oculus/' + YT_VERSION + ' (Linux; U; Android 12; en_US; Quest 3; Build/SQ3A.220605.009.A1; Cronet/132.0.6808.3)';
if (browser.webRequest && browser.webRequest.onBeforeSendHeaders) {
  browser.webRequest.onBeforeSendHeaders.addListener((d) => {
    const hs = d.requestHeaders || [];
    if (!hs.some((h) => h.name.toLowerCase() === 'x-gl-yt')) { return {}; }
    const out = hs.filter((h) => { const n = h.name.toLowerCase(); return n !== 'x-gl-yt' && n !== 'user-agent' && n !== 'origin' && n !== 'referer'; });
    out.push({ name: 'User-Agent', value: YT_UA });
    return { requestHeaders: out };
  }, { urls: ['https://www.youtube.com/youtubei/v1/player*'] }, ['blocking', 'requestHeaders']);
}
function ytPlainUrl(f) {
  if (!f || typeof f.url !== 'string' || f.signatureCipher || f.cipher) { return false; }
  if (f.drmFamilies && f.drmFamilies.length) { return false; }
  try { const u = new URL(f.url); return u.protocol === 'https:' && u.hostname.endsWith('.googlevideo.com'); } catch (e) { return false; }
}
function ytPickFormats(sd) {
  const muxed = (sd.formats || []).filter((f) => ytPlainUrl(f) && /^video\/mp4/.test(f.mimeType || '') && /mp4a/.test(f.mimeType || ''));
  const adaptive = sd.adaptiveFormats || [];
  const videos = adaptive.filter((f) => ytPlainUrl(f) && /^video\/mp4/.test(f.mimeType || '') && /avc1/.test(f.mimeType || ''));
  let audios = adaptive.filter((f) => ytPlainUrl(f) && /^audio\/mp4/.test(f.mimeType || '') && /mp4a/.test(f.mimeType || ''));
  const dflt = audios.filter((f) => !f.audioTrack || f.audioTrack.audioIsDefault);
  if (dflt.length) { audios = dflt; }
  audios.sort((a, b) => (b.bitrate || 0) - (a.bitrate || 0));
  const audio = audios[0] || null;
  const size = (f) => parseInt(f && f.contentLength, 10) || 0;
  const byHeight = {};
  videos.forEach((f) => {
    const h = f.height || 0;
    if (!h) { return; }
    const cur = byHeight[h];
    if (!cur || (f.fps || 0) > (cur.fps || 0) || ((f.fps || 0) === (cur.fps || 0) && (f.bitrate || 0) > (cur.bitrate || 0))) { byHeight[h] = f; }
  });
  const out = [];
  if (audio) {
    Object.keys(byHeight).map(Number).forEach((h) => {
      const v = byHeight[h];
      if (!size(v) || !size(audio)) { return; }
      out.push({ height: h, label: h + 'p' + ((v.fps || 0) > 30 ? ' ' + v.fps + 'fps' : ''), kind: 'mux', ext: 'mp4', vurl: v.url, aurl: audio.url, vsize: size(v), asize: size(audio), size: size(v) + size(audio) });
    });
  }
  muxed.forEach((f) => {
    const h = f.height || 0;
    if (!h || !size(f) || out.some((o) => o.height === h)) { return; }
    out.push({ height: h, label: h + 'p', kind: 'muxed', ext: 'mp4', vurl: f.url, aurl: '', vsize: size(f), asize: 0, size: size(f) });
  });
  out.sort((a, b) => b.height - a.height);
  if (audio && size(audio)) {
    out.push({ height: 0, label: 'Audio only (m4a)', kind: 'audio', ext: 'm4a', vurl: '', aurl: audio.url, vsize: 0, asize: size(audio), size: size(audio) });
  }
  return out;
}
// ---- Stream sniffing (what download managers do): remember the stream links the page's own player asks for ----
const ytSniffed = new Map();
const YT_ITAG_HEIGHT = { 160: 144, 133: 240, 134: 360, 135: 480, 136: 720, 298: 720, 137: 1080, 299: 1080, 264: 1440, 138: 2160 };
if (browser.webRequest && browser.webRequest.onBeforeRequest) {
  browser.webRequest.onBeforeRequest.addListener((d) => {
    try {
      if (!Number.isInteger(d.tabId) || d.tabId < 0) return;
      const u = new URL(d.url);
      if (u.pathname !== '/videoplayback') return;
      const itag = parseInt(u.searchParams.get('itag'), 10);
      const mime = u.searchParams.get('mime') || '';
      if (!itag || !/^(video|audio)\//.test(mime)) return;
      ['range', 'rn', 'rbuf', 'alr'].forEach((k) => u.searchParams.delete(k));
      let m = ytSniffed.get(d.tabId);
      if (!m) { m = new Map(); ytSniffed.set(d.tabId, m); }
      m.set(itag, { url: u.toString(), mime: mime, clen: parseInt(u.searchParams.get('clen'), 10) || 0, dur: parseFloat(u.searchParams.get('dur')) || 0, t: Date.now() });
      if (m.size > 40) { m.delete(m.keys().next().value); }
    } catch (e) { /* not a stream request */ }
  }, { urls: ['https://*.googlevideo.com/*'] });
  if (browser.tabs && browser.tabs.onRemoved) { browser.tabs.onRemoved.addListener((id) => { ytSniffed.delete(id); }); }
}
function ytFromSniffed(tabId, duration) {
  const m = ytSniffed.get(tabId);
  if (!m) { return []; }
  const rows = Array.from(m.entries()).map((e) => Object.assign({ itag: e[0] }, e[1])).filter((r) => r.clen > 0 && (!duration || !r.dur || Math.abs(r.dur - duration) < 3));
  rows.sort((a, b) => b.t - a.t);
  const audio = rows.find((r) => /^audio\/mp4/.test(r.mime));
  const out = [];
  const seen = {};
  rows.forEach((r) => {
    if (!/^video\/mp4/.test(r.mime)) { return; }
    const h = YT_ITAG_HEIGHT[r.itag] || (r.itag === 22 ? 720 : r.itag === 18 ? 360 : 0);
    if (!h || seen[h]) { return; }
    const muxedItag = r.itag === 18 || r.itag === 22;
    if (!muxedItag && !audio) { return; }
    seen[h] = true;
    out.push({ height: h, label: h + 'p', kind: muxedItag ? 'muxed' : 'mux', ext: 'mp4', vurl: r.url, aurl: muxedItag ? '' : audio.url, vsize: r.clen, asize: muxedItag ? 0 : audio.clen, size: r.clen + (muxedItag ? 0 : audio.clen) });
  });
  if (audio) { out.push({ height: 0, label: 'Audio only (m4a)', kind: 'audio', ext: 'm4a', vurl: '', aurl: audio.url, vsize: 0, asize: audio.clen, size: audio.clen }); }
  return out;
}
function ytMerge(lists) {
  const out = [];
  lists.forEach((list) => list.forEach((f) => { if (!out.some((o) => o.height === f.height && (o.kind === 'audio') === (f.kind === 'audio'))) { out.push(f); } }));
  const vids = out.filter((f) => f.kind !== 'audio').sort((a, b) => b.height - a.height);
  return vids.concat(out.filter((f) => f.kind === 'audio'));
}
async function ytFormats(videoId, tabId, info) {
  if (!/^[A-Za-z0-9_-]{11}$/.test(String(videoId || ''))) { return { error: 'This is not a YouTube video page' }; }
  info = info || {};
  const vd0 = info.vd || {};
  const title = String(vd0.title || String(info.title || 'video').replace(/ - YouTube$/, '') || 'video');
  const author = String(vd0.author || '');
  const seconds = parseInt(vd0.lengthSeconds, 10) || Math.round(info.duration || 0);
  if (vd0.isLive) { return { error: 'Live streams cannot be downloaded' }; }
  // 1) what the page's own player was given, 2) what the player is streaming right now
  const lists = [];
  try { if (info.sd) { lists.push(ytPickFormats(info.sd)); } } catch (e) { /* unreadable page data */ }
  lists.push(ytFromSniffed(tabId, info.duration || seconds));
  let formats = ytMerge(lists);
  if (formats.length) { return { title: title, author: author, seconds: seconds, formats: formats }; }
  // 3) last resort: ask YouTube directly
  const body = {
    context: { client: { clientName: 'ANDROID_VR', clientVersion: YT_VERSION, deviceMake: 'Oculus', deviceModel: 'Quest 3', osName: 'Android', osVersion: '12', androidSdkVersion: 32, hl: 'en', gl: 'IN' } },
    videoId: videoId, contentCheckOk: true, racyCheckOk: true,
  };
  let j;
  const HELP = 'Press play, let the video run for a few seconds, then try again. GhostLeaf saves what the player is streaming.';
  try {
    const r = await fetch('https://www.youtube.com/youtubei/v1/player?prettyPrint=false', {
      method: 'POST', credentials: 'omit',
      headers: { 'Content-Type': 'application/json', 'X-YouTube-Client-Name': '28', 'X-YouTube-Client-Version': YT_VERSION, 'X-GL-YT': '1' },
      body: JSON.stringify(body),
    });
    if (!r.ok) { return { error: 'YouTube refused the request (' + r.status + '). ' + HELP }; }
    j = await r.json();
  } catch (e) { return { error: 'YouTube could not be reached. ' + HELP }; }
  const ps = (j && j.playabilityStatus) || {};
  if (ps.status !== 'OK') { return { error: 'YouTube is refusing automated requests for this video. ' + HELP }; }
  const vd = j.videoDetails || {};
  if (vd.isLive) { return { error: 'Live streams cannot be downloaded' }; }
  if (!j.streamingData) { return { error: 'YouTube sent no stream list for this video. ' + HELP }; }
  formats = ytPickFormats(j.streamingData);
  if (!formats.length) { return { error: 'This video has no plain download links, so it cannot be saved. ' + HELP }; }
  return { title: String(vd.title || title), author: String(vd.author || author), seconds: parseInt(vd.lengthSeconds, 10) || seconds, formats: formats };
}
if (browser.tabs && browser.tabs.onRemoved) {
  browser.tabs.onRemoved.addListener((tabId) => { tabConfigs.delete(tabId); blockCounts.delete(tabId); probeSeen.delete(tabId); });
}
function hostMatches(host, domain) {
  return host === domain || host.endsWith('.' + domain);
}
// ---- GhostLeaf ad blocker engine ----
const hostIndex = new Map();
for (const category of categoryNames) {
  for (const ruleHost of (ruleCategories[category] || [])) hostIndex.set(ruleHost, category);
}
const MULTI_PART_SUFFIXES = new Set([
  'co.uk', 'org.uk', 'ac.uk', 'gov.uk', 'com.au', 'net.au', 'org.au', 'co.nz', 'co.in', 'net.in', 'org.in',
  'gov.in', 'ac.in', 'co.jp', 'co.kr', 'co.za', 'com.br', 'com.cn', 'com.mx', 'com.tr', 'com.sg', 'com.hk',
  'com.ar', 'github.io', 'blogspot.com', 'herokuapp.com', 'vercel.app', 'netlify.app', 'pages.dev',
  'workers.dev', 'web.app', 'firebaseapp.com'
]);
function siteOf(host) {
  const labels = host.split('.');
  if (labels.length <= 2) return host;
  return MULTI_PART_SUFFIXES.has(labels.slice(-2).join('.')) ? labels.slice(-3).join('.') : labels.slice(-2).join('.');
}
// Path rules only ever apply to THIRD-PARTY sub-resources (never top-level pages, never same-site requests),
// which keeps them from breaking a site's own scripts and images.
const PATH_RULE_TYPES = new Set(['script', 'image', 'imageset', 'sub_frame', 'xmlhttprequest', 'ping', 'beacon', 'object']);
const PATH_RULES = [
  { category: 'advertising', re: /\/(?:pagead|adserver|adserv|adframe|ad-server|adsbygoogle|googleads|show_ads|pubads|prebid|bidrequest|adsystem|banner_ads)(?:[\/._?-]|$)/ },
  { category: 'advertising', re: /\/(?:ads|advert|adverts)\/(?:show|serve|display|banner|js|iframe)(?:[\/._?-]|$)/ },
  { category: 'advertising', re: /\/gpt\/pubads|\/(?:ads|adx)\.js(?:\?|$)/ },
  { category: 'advertising', re: /\/(?:adview|adclick|adframe|adimg|adbanner|ad_banner|adtag|adtech|adunit|admanager|adsense|adserve|adsdelivery|adblock-?detect|adx_?[a-z]*|advertisement|advertising)(?:[\/._?-]|$)/ },
  { category: 'advertising', re: /\/delivery\/(?:ag|ck|afr|ajs|spc|fc|lg)\.php|\/openx\/|\/www\/delivery\/|\/textlink-ads|\/(?:sponsored|promoted)[-_]?(?:content|links|posts|ads)\// },
  { category: 'advertising', re: /\/(?:prebid|header-?bidding|hb)[-_.a-z0-9]*\.js(?:\?|$)|\/(?:vast|vpaid|vmap)(?:[\/._?-]|$)|[?&](?:ad_type|adunit|ad_slot|adslot|placement_id)=/ },
  { category: 'analytics', re: /\/(?:pixel|beacon|collect|track|tracking|tracker|trk)\.(?:gif|js|php)(?:\?|$)|\/(?:collect|g\/collect|j\/collect)(?:\?v=|\?tid=)/ },
  { category: 'analytics', re: /\/(?:__utm\.gif|fbevents\.js|ga\.js|analytics\.js|gtag\/js|piwik\.js|matomo\.js|hotjar-[0-9]+\.js)(?:\?|$)/ },
  { category: 'social', host: /(?:^|\.)facebook\.com$/, re: /^\/tr\/?(?:\?|$)/ }
];
function pathCategory(parsed, host, cfg, details) {
  if (!details.type || !PATH_RULE_TYPES.has(details.type)) return '';
  const origin = details.originUrl || details.documentUrl;
  if (!origin) return '';
  let originHost = '';
  try { originHost = new URL(origin).hostname.toLowerCase().replace(/\.$/, ''); } catch (_) { return ''; }
  if (!originHost || siteOf(originHost) === siteOf(host)) return '';
  const target = (parsed.pathname + parsed.search).toLowerCase();
  for (const rule of PATH_RULES) {
    if (!cfg.categories[rule.category]) continue;
    if (rule.host && !rule.host.test(host)) continue;
    if (rule.re.test(rule.host ? parsed.pathname.toLowerCase() + parsed.search.toLowerCase() : target)) return rule.category;
  }
  return '';
}
// ---- Filter-list engine (GhostLeaf rules compiled by CI into filters_data.js) ----
// Rule = [pattern, flags, typeMask, party, includeDomains|0, excludeDomains|0, important]
// flags: 1 start anchor, 2 end anchor, 4 wildcard host prefix, 8 pattern applies after the hostname.
const FILTER_SETS = { advertising: null, analytics: null };
let COSMETIC_DATA = null;
let ADULT_HOSTS = new Set();
const cosmeticCache = new Map();
const TYPE_BITS = {
  script: 1, image: 2, imageset: 2, stylesheet: 4, object: 8, object_subrequest: 8, xmlhttprequest: 16,
  sub_frame: 32, ping: 64, beacon: 64, media: 128, font: 256, websocket: 512
};
function toSide(side) {
  const out = { h: new Map(), t: new Map(), g: [] };
  if (!side || typeof side !== 'object') return out;
  for (const [key, rules] of Object.entries(side.h || {})) if (Array.isArray(rules)) out.h.set(key, rules);
  for (const [key, rules] of Object.entries(side.t || {})) if (Array.isArray(rules)) out.t.set(key, rules);
  if (Array.isArray(side.g)) out.g = side.g;
  return out;
}
let rulesStamp = '';
let rulesSource = 'bundled';
function loadFilterData(data) {
  if (!data || data.v !== 1 || !data.net) return false;
  const map = { ads: 'advertising', priv: 'analytics' };
  for (const key of Object.keys(map)) {
    const net = data.net[key];
    if (net) FILTER_SETS[map[key]] = { block: toSide(net.block), allow: toSide(net.allow) };
  }
  const cos = data.cos;
  if (cos && typeof cos === 'object') {
    COSMETIC_DATA = {
      generic: Array.isArray(cos.generic) ? cos.generic : [],
      genericEx: Array.isArray(cos.genericEx) ? cos.genericEx : [],
      hide: new Map(Object.entries(cos.hide || {})),
      unhide: new Map(Object.entries(cos.unhide || {}))
    };
  }
  if (Array.isArray(data.adult)) ADULT_HOSTS = new Set(data.adult.filter((d) => typeof d === 'string'));
  cosmeticCache.clear();
  rulesStamp = String(data.stamp || '');
  return true;
}
function ruleRegex(rule) {
  if (rule.rx !== undefined) return rule.rx;
  const flags = rule[1];
  let src = '';
  for (const ch of String(rule[0])) {
    if (ch === '*') src += '.*';
    else if (ch === '^') src += '(?:[^a-z0-9_.%-]|$)';
    else src += ch.replace(/[.+?$()|[\]\\\/]/g, '\\$&');
  }
  let prefix = '';
  if (flags & 8) prefix = '^';
  else if (flags & 4) prefix = '^[a-z0-9+.-]+:\\/\\/(?:[^\\/?#]*\\.)?';
  else if (flags & 1) prefix = '^';
  const suffix = (flags & 2) ? '$' : '';
  try { rule.rx = new RegExp(prefix + src + suffix); } catch (_) { rule.rx = null; }
  return rule.rx;
}
function domainListHit(list, originHost) {
  for (const domain of list) if (hostMatches(originHost, domain)) return true;
  return false;
}
function ruleHits(rule, target, ctx) {
  if (!(rule[2] & ctx.mask)) return false;
  const party = rule[3];
  if (party !== 0) {
    if (ctx.thirdParty === null) return false;
    if (party === 1 && !ctx.thirdParty) return false;
    if (party === 2 && ctx.thirdParty) return false;
  }
  const include = rule[4], exclude = rule[5];
  if (include !== 0) {
    if (!ctx.originHost || !domainListHit(include, ctx.originHost)) return false;
  }
  if (exclude !== 0 && ctx.originHost && domainListHit(exclude, ctx.originHost)) return false;
  const rx = ruleRegex(rule);
  return rx !== null && rx.test(target);
}
function firstMatch(side, ctx) {
  const labels = ctx.host.split('.');
  for (let k = 0; k < labels.length - 1; k++) {
    const rules = side.h.get(labels.slice(k).join('.'));
    if (!rules) continue;
    for (const rule of rules) if (ruleHits(rule, ctx.rest, ctx)) return rule;
  }
  if (side.t.size > 0) {
    const tokens = ctx.url.slice(0, 2048).match(/[a-z0-9%]+/g) || [];
    const seen = new Set();
    for (const token of tokens) {
      if (seen.has(token)) continue;
      seen.add(token);
      const rules = side.t.get(token);
      if (!rules) continue;
      for (const rule of rules) if (ruleHits(rule, ctx.url, ctx)) return rule;
    }
  }
  for (const rule of side.g) if (ruleHits(rule, ctx.url, ctx)) return rule;
  return null;
}
function listContext(parsed, host, details) {
  if (!details.type || details.type === 'main_frame') return null;
  const url = parsed.href.toLowerCase();
  const start = url.indexOf('://') + 3;
  const at = url.indexOf(host, start);
  const rest = at >= 0 ? url.slice(at + host.length) : parsed.pathname.toLowerCase() + parsed.search.toLowerCase();
  let originHost = '';
  const origin = details.originUrl || details.documentUrl;
  if (origin) { try { originHost = new URL(origin).hostname.toLowerCase().replace(/\.$/, ''); } catch (_) { originHost = ''; } }
  return {
    url: url, host: host, rest: rest, originHost: originHost,
    mask: TYPE_BITS[details.type] || 1024,
    thirdParty: originHost ? siteOf(originHost) !== siteOf(host) : null
  };
}
function listCategory(parsed, host, cfg, details) {
  let ctx = null;
  for (const category of ['advertising', 'analytics']) {
    const set = FILTER_SETS[category];
    if (!set || !cfg.categories[category]) continue;
    if (ctx === null) { ctx = listContext(parsed, host, details); if (ctx === null) return ''; }
    const hit = firstMatch(set.block, ctx);
    if (!hit) continue;
    if (hit[6] === 1) return category;
    if (firstMatch(set.allow, ctx)) continue;
    return category;
  }
  return '';
}
function cosmeticCss(host) {
  if (!COSMETIC_DATA) return '';
  if (cosmeticCache.has(host)) return cosmeticCache.get(host);
  const labels = host.split('.');
  const unhidden = new Set();
  const selectors = [];
  for (let k = 0; k < labels.length - 1; k++) {
    const key = labels.slice(k).join('.');
    for (const sel of (COSMETIC_DATA.unhide.get(key) || [])) unhidden.add(sel);
  }
  for (const sel of COSMETIC_DATA.generic) if (!unhidden.has(sel)) selectors.push(sel);
  for (const entry of COSMETIC_DATA.genericEx) {
    if (Array.isArray(entry) && !unhidden.has(entry[0]) && !(Array.isArray(entry[1]) && domainListHit(entry[1], host))) selectors.push(entry[0]);
  }
  for (let k = 0; k < labels.length - 1; k++) {
    const key = labels.slice(k).join('.');
    for (const sel of (COSMETIC_DATA.hide.get(key) || [])) if (!unhidden.has(sel)) selectors.push(sel);
  }
  const css = selectors.map((sel) => sel + '{display:none !important;}').join('\n');
  if (cosmeticCache.size >= 200) cosmeticCache.clear();
  cosmeticCache.set(host, css);
  return css;
}
if (typeof GHOSTLEAF_FILTERS !== 'undefined' && GHOSTLEAF_FILTERS) loadFilterData(GHOSTLEAF_FILTERS);
// ---- Protected hosts, live tracker learning (Probe) and learned rules (Rules) ----
// Protected hosts (banking, payments, government) are never blocked by learning.
const PROTECTED_DOMAINS = new Set([
  'onlinesbi.sbi', 'sbi.co.in', 'hdfcbank.com', 'icicibank.com', 'axisbank.com', 'kotak.com', 'paytm.com', 'phonepe.com',
  'razorpay.com', 'npci.org.in', 'zerodha.com', 'groww.in', 'policybazaar.com', 'uidai.gov.in', 'incometax.gov.in',
  'gst.gov.in', 'digilocker.gov.in', 'passportindia.gov.in', 'epfindia.gov.in', 'irctc.co.in', 'gov.in', 'nic.in'
]);
function isProtectedHost(host) {
  const labels = host.split('.');
  for (let k = 0; k < labels.length - 1; k++) {
    if (PROTECTED_DOMAINS.has(labels.slice(k).join('.'))) return true;
  }
  return false;
}
// Shared infrastructure that sets cookies on many sites but is needed for pages to work. Never learned as a tracker.
const LEARN_EXEMPT = new Set([
  'google.com', 'gstatic.com', 'googleapis.com', 'googleusercontent.com', 'googlevideo.com', 'ggpht.com', 'youtube.com',
  'youtube-nocookie.com', 'ytimg.com', 'recaptcha.net', 'hcaptcha.com', 'cloudflare.com', 'cloudflareinsights.com',
  'jsdelivr.net', 'unpkg.com', 'cdnjs.com', 'bootstrapcdn.com', 'fontawesome.com', 'typekit.net', 'cloudfront.net',
  'amazonaws.com', 'akamaihd.net', 'akamaized.net', 'fastly.net', 'fastlylb.net', 'paypal.com', 'paypalobjects.com',
  'stripe.com', 'stripe.network', 'razorpay.com', 'paytm.com', 'phonepe.com', 'microsoft.com', 'microsoftonline.com',
  'live.com', 'office.com', 'apple.com', 'icloud.com', 'github.com', 'githubusercontent.com', 'githubassets.com',
  'wikimedia.org', 'wikipedia.org', 'vimeo.com', 'vimeocdn.com', 'twimg.com', 'fbcdn.net', 'gravatar.com', 'wp.com'
]);
const LEARN_THRESHOLD = 3;
const LEARN_MAX_SITES = 6;
const LEARN_BLOCK_TYPES = new Set(['script', 'image', 'imageset', 'xmlhttprequest', 'sub_frame', 'ping', 'beacon', 'object', 'other']);
const SITE_RE = /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$/;
const learnSeen = new Map();
const probeSeen = new Map();
let learnedSites = new Set();
let forgottenSites = new Set();
let learnTimer = null;
function storageReady() {
  return typeof browser !== 'undefined' && browser.storage && browser.storage.local && typeof browser.storage.local.set === 'function';
}
function persistLearned() {
  if (!storageReady() || learnTimer !== null || typeof setTimeout !== 'function') return;
  learnTimer = setTimeout(() => {
    learnTimer = null;
    try {
      browser.storage.local.set({
        learned: Array.from(learnedSites).slice(-5000),
        forgotten: Array.from(forgottenSites).slice(-5000)
      }).catch(() => {});
    } catch (_) { /* storage unavailable */ }
  }, 3000);
}
function hostOfUrl(raw) {
  try { return new URL(raw).hostname.toLowerCase().replace(/\.$/, ''); } catch (_) { return ''; }
}
function probeEntry(tabId, site) {
  let tab = probeSeen.get(tabId);
  if (!tab) { tab = new Map(); probeSeen.set(tabId, tab); }
  let entry = tab.get(site);
  if (!entry) {
    if (tab.size >= 300) return null;
    entry = { host: '', types: new Set(), cookie: false, blocked: '' };
    tab.set(site, entry);
  }
  return entry;
}
// Probe: remembers, for the page you are on, every third party that contacted it.
function noteProbe(details, category) {
  try {
    if (!Number.isInteger(details.tabId) || details.tabId < 0 || !details.type || details.type === 'main_frame') return;
    const host = hostOfUrl(details.url);
    const originHost = hostOfUrl(details.originUrl || details.documentUrl || '');
    if (!host || !originHost) return;
    const site = siteOf(host);
    if (site === siteOf(originHost) || category === 'local') return;
    const entry = probeEntry(details.tabId, site);
    if (!entry) return;
    if (!entry.host) entry.host = host;
    if (entry.types.size < 8) entry.types.add(details.type);
    if (category) entry.blocked = category;
    else learnBySignal(details, host, site, siteOf(originHost));
  } catch (_) { /* probe is informational only */ }
}
// Behaviour signals: a third party that looks like an ad or tracking service and shows up on several sites is learned
// even when it sets no cookie. Strong signals (an ad/tracker name in the host or path) need 2 sites, weak ones 3.
const SIG_STRONG_HOST = /(?:^|[.-])(?:ads?|adserver|adsrv|adx|adtech|adnet|track(?:er|ing)?|pixel|beacon|impression|telemetry|syndication|banners?|promo|sponsor(?:ed)?|bidder|prebid|rtb|dsp|ssp)[0-9]*(?:[.-]|$)/;
const SIG_STRONG_PATH = /(?:^|\/)(?:ads?|adserver|adframe|adview|impression|usersync|cookiesync|cm\/sync|pixel|beacon|trk|track(?:ing)?|collect|bid|rtb)(?:[\/._?-]|$)/;
const SIG_WEAK_PATH = /(?:^|\/)(?:sync|match|events?|log|stats?|metrics?|telemetry|ping|hit|view|click|redirect)(?:[\/._?-]|$)/;
const signalSeen = new Map();
function learnBySignal(details, host, site, originSite) {
  try {
    const cfg = cfgFor(details.tabId);
    if (!cfg.categories.learned) return;
    if (LEARN_EXEMPT.has(site) || isProtectedHost(host) || learnedSites.has(site) || forgottenSites.has(site)) return;
    if (cfg.allow.some((domain) => hostMatches(host, domain))) return;
    if (!LEARN_BLOCK_TYPES.has(details.type)) return;
    let parsed;
    try { parsed = new URL(details.url); } catch (_) { return; }
    const path = parsed.pathname.toLowerCase();
    const strongHost = SIG_STRONG_HOST.test(host);
    const strong = strongHost || SIG_STRONG_PATH.test(path);
    let weak = details.type === 'ping' || details.type === 'beacon' || (SIG_WEAK_PATH.test(path) && parsed.search.length > 40);
    if (!weak && details.type === 'image' && /\.(?:gif|png|jpg|webp)$|^[^.]*$/.test(path) && parsed.search.length >= 80) weak = true;
    if (!strong && !weak) return;
    let seen = signalSeen.get(site);
    if (!seen) {
      if (signalSeen.size >= 5000) signalSeen.delete(signalSeen.keys().next().value);
      seen = { sites: new Set(), strong: false };
      signalSeen.set(site, seen);
    }
    if (seen.sites.size < LEARN_MAX_SITES) seen.sites.add(originSite);
    if (strongHost) seen.strong = true;
    if (seen.sites.size >= (seen.strong ? 2 : 3)) {
      learnedSites.add(site);
      signalSeen.delete(site);
      persistLearned();
    }
  } catch (_) { /* learning must never break a request */ }
}
// A tracker is learned when a third party sets cookies on LEARN_THRESHOLD different sites.
// Only the learned tracker names are stored; the sites you visited are kept in memory and dropped when the browser closes.
function onHeadersSeen(details) {
  try {
    if (!Number.isInteger(details.tabId) || details.tabId < 0) return;
    if (!details.type || details.type === 'main_frame') return;
    const headers = details.responseHeaders || [];
    if (!headers.some((h) => h && String(h.name).toLowerCase() === 'set-cookie')) return;
    const host = hostOfUrl(details.url);
    const originHost = hostOfUrl(details.originUrl || details.documentUrl || '');
    if (!host || !originHost || isLocalRequest(details.url)) return;
    const site = siteOf(host);
    const originSite = siteOf(originHost);
    if (site === originSite) return;
    const entry = probeEntry(details.tabId, site);
    if (entry) { entry.cookie = true; if (!entry.host) entry.host = host; }
    const cfg = cfgFor(details.tabId);
    if (!cfg.categories.learned) return;
    if (LEARN_EXEMPT.has(site) || isProtectedHost(host) || learnedSites.has(site) || forgottenSites.has(site)) return;
    if (cfg.allow.some((domain) => hostMatches(host, domain))) return;
    let seen = learnSeen.get(site);
    if (!seen) {
      if (learnSeen.size >= 5000) learnSeen.delete(learnSeen.keys().next().value);
      seen = new Set();
      learnSeen.set(site, seen);
    }
    if (seen.size < LEARN_MAX_SITES) seen.add(originSite);
    if (seen.size >= LEARN_THRESHOLD) {
      learnedSites.add(site);
      learnSeen.delete(site);
      persistLearned();
    }
  } catch (_) { /* learning must never break a request */ }
}
function learnedCategory(host, cfg, details) {
  if (!cfg.categories.learned || learnedSites.size === 0 || !details.type || !LEARN_BLOCK_TYPES.has(details.type)) return '';
  const site = siteOf(host);
  if (!learnedSites.has(site) || LEARN_EXEMPT.has(site) || isProtectedHost(host)) return '';
  const originHost = hostOfUrl(details.originUrl || details.documentUrl || '');
  if (!originHost || siteOf(originHost) === site) return '';
  return 'learned';
}
function probeReport(tabId) {
  const tab = probeSeen.get(tabId);
  const items = [];
  if (tab) {
    for (const [site, entry] of tab) {
      let state = 'seen';
      if (entry.blocked) state = entry.blocked;
      else if (isProtectedHost(site) || LEARN_EXEMPT.has(site)) state = 'safe';
      else if (learnedSites.has(site)) state = 'learned';
      else if (entry.cookie) state = 'watching';
      const seen = learnSeen.get(site);
      items.push({ site: site, host: entry.host, types: Array.from(entry.types), cookie: entry.cookie, state: state, seenOn: seen ? seen.size : (learnedSites.has(site) ? LEARN_THRESHOLD : 0) });
    }
  }
  const order = { watching: 1, seen: 3, safe: 4 };
  items.sort((a, b) => ((order[a.state] || 0) - (order[b.state] || 0)) || a.site.localeCompare(b.site));
  return { items: items.slice(0, 200), threshold: LEARN_THRESHOLD };
}
function rulesReport() {
  return {
    rules: Array.from(learnedSites).sort().slice(0, 2000), total: learnedSites.size,
    version: rulesStamp, source: rulesSource, update: updateStatus.state, updateMessage: updateStatus.message, updatesEnabled: !!(UPDATE_CFG.url && UPDATE_CFG.key)
  };
}
function forgetSite(site) {
  const value = String(site || '').trim().toLowerCase();
  if (!SITE_RE.test(value)) return { ok: false };
  const had = learnedSites.delete(value);
  forgottenSites.add(value);
  learnSeen.delete(value);
  persistLearned();
  return { ok: true, removed: had };
}
function applyStored(stored) {
  if (!stored || typeof stored !== 'object') return;
  if (Array.isArray(stored.learned)) for (const d of stored.learned) if (typeof d === 'string' && SITE_RE.test(d)) learnedSites.add(d);
  if (Array.isArray(stored.forgotten)) for (const d of stored.forgotten) if (typeof d === 'string' && SITE_RE.test(d)) forgottenSites.add(d);
  for (const d of forgottenSites) learnedSites.delete(d);
}
if (typeof browser !== 'undefined' && browser.storage && browser.storage.local && typeof browser.storage.local.get === 'function') {
  try { browser.storage.local.get(['learned', 'forgotten']).then(applyStored, () => {}); } catch (_) { /* storage unavailable */ }
}
// ---- Signed rule updates ----
// CI publishes rules.json plus an Ed25519 signature. The public key is built into the app; a bundle that does not
// verify, is not newer, or is malformed is ignored and the rules already in use stay.
const UPDATE_CFG = (typeof GHOSTLEAF_UPDATE !== 'undefined' && GHOSTLEAF_UPDATE) || { url: '', key: '', auto: false };
const MAX_UPDATE_BYTES = 40 * 1024 * 1024;
let updateRunning = null;
let updateStatus = { state: UPDATE_CFG.url && UPDATE_CFG.key ? 'idle' : 'disabled', checked: 0, message: '' };
function b64ToBytes(text) {
  const bin = atob(String(text).replace(/\s+/g, ''));
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}
async function fetchBytes(url, max) {
  const res = await fetch(url, { cache: 'no-store', credentials: 'omit', redirect: 'follow' });
  if (!res.ok) throw new Error('HTTP ' + res.status);
  const buf = new Uint8Array(await res.arrayBuffer());
  if (buf.length > max) throw new Error('response too large');
  return buf;
}
async function verifyBundle(bytes, sigB64) {
  const key = await crypto.subtle.importKey('raw', b64ToBytes(UPDATE_CFG.key), { name: 'Ed25519' }, false, ['verify']);
  return crypto.subtle.verify({ name: 'Ed25519' }, key, b64ToBytes(sigB64), bytes);
}
// Verifies and installs a bundle. Returns '' on success or the reason it was rejected.
async function installBundle(bytes, sigB64, mustBeNewer) {
  let ok = false;
  try { ok = await verifyBundle(bytes, sigB64); } catch (_) { ok = false; }
  if (!ok) return 'signature check failed';
  let parsed;
  try { parsed = JSON.parse(new TextDecoder().decode(bytes)); } catch (_) { return 'bundle is not valid JSON'; }
  if (!parsed || parsed.v !== 1 || !parsed.net || !parsed.net.ads || !parsed.net.priv) return 'bundle has the wrong format';
  const stamp = String(parsed.stamp || '');
  if (!/^\d{14}$/.test(stamp)) return 'bundle has no valid version';
  if (mustBeNewer && stamp <= rulesStamp) return 'bundle is not newer';
  if (!loadFilterData(parsed)) return 'bundle could not be loaded';
  rulesSource = 'updated';
  return '';
}
function checkForUpdate() {
  if (updateRunning) return updateRunning;
  if (!UPDATE_CFG.url || !UPDATE_CFG.key || typeof fetch !== 'function') return Promise.resolve(updateStatus);
  updateStatus = { state: 'checking', checked: updateStatus.checked, message: '' };
  updateRunning = (async () => {
    try {
      const base = String(UPDATE_CFG.url).replace(/\/+$/, '');
      const meta = JSON.parse(new TextDecoder().decode(await fetchBytes(base + '/rules-meta.json', 4096)));
      if (!/^\d{14}$/.test(String(meta.stamp)) || String(meta.stamp) <= rulesStamp) {
        updateStatus = { state: 'current', checked: Date.now(), message: '' };
        return updateStatus;
      }
      const bytes = await fetchBytes(base + '/rules.json', MAX_UPDATE_BYTES);
      const sig = new TextDecoder().decode(await fetchBytes(base + '/rules.json.sig', 1024));
      const why = await installBundle(bytes, sig, true);
      if (why) {
        updateStatus = { state: 'rejected', checked: Date.now(), message: why };
        return updateStatus;
      }
      updateStatus = { state: 'updated', checked: Date.now(), message: '' };
      if (storageReady()) {
        try { await browser.storage.local.set({ rules: new TextDecoder().decode(bytes), rulesSig: sig.trim() }); } catch (_) { /* keep running without saving */ }
      }
    } catch (e) {
      updateStatus = { state: 'failed', checked: Date.now(), message: String(e && e.message || e).slice(0, 120) };
    } finally {
      updateRunning = null;
    }
    return updateStatus;
  })();
  return updateRunning;
}
// Re-verifies stored rules at every start, so a modified copy in storage is never trusted.
async function applyStoredRules(stored) {
  if (!stored || typeof stored.rules !== 'string' || typeof stored.rulesSig !== 'string' || !UPDATE_CFG.key) return;
  try { await installBundle(new TextEncoder().encode(stored.rules), stored.rulesSig, true); } catch (_) { /* ignore */ }
}
if (typeof browser !== 'undefined' && browser.storage && browser.storage.local && typeof browser.storage.local.get === 'function') {
  try { browser.storage.local.get(['rules', 'rulesSig']).then(applyStoredRules, () => {}); } catch (_) { /* storage unavailable */ }
}
if (UPDATE_CFG.auto !== false && UPDATE_CFG.url && typeof setTimeout === 'function' && typeof setInterval === 'function') {
  setTimeout(() => { checkForUpdate(); }, 30000);
  setInterval(() => { checkForUpdate(); }, 12 * 60 * 60 * 1000);
}
// Adult keywords, written by hand. Whole words only in searches; for typed addresses a word inside a name also counts.
const ADULT_WORDS = new Set(['porn', 'porno', 'pornos', 'pornhub', 'xxx', 'xvideos', 'xnxx', 'xhamster', 'hentai', 'nsfw', 'milf', 'nude', 'nudes', 'naked', 'camgirl', 'camgirls', 'onlyfans', 'erotic', 'erotica', 'blowjob', 'handjob', 'creampie', 'orgy', 'bdsm', 'fetish', 'stripper', 'strippers', 'threesome', 'gangbang', 'cumshot', 'redtube', 'youporn', 'brazzers', 'spankbang', 'xxxvideo', 'xxxvideos']);
const ADULT_SEX_PAIR = new Set(['video', 'videos', 'tube', 'movie', 'movies', 'chat', 'cam', 'cams', 'story', 'stories', 'photos', 'pics', 'images', 'clip', 'clips', 'site', 'sites', 'live', 'girls', 'free', 'hd']);
const ADULT_HOST_PARTS = ['porn', 'xvideo', 'xnxx', 'xhamster', 'hentai', 'camgirl', 'sexcam', 'livesex', 'sexchat', 'nudes', 'redtube', 'youporn', 'brazzers', 'spankbang', 'onlyfans'];
const SEARCH_PARAMS = ['q', 'query', 'search_query', 'text', 'wd', 'p', 'keyword', 'keywords', 'search', 'k', 'term'];
function adultWordsHit(text) {
  const words = String(text || '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim().split(' ').filter(Boolean);
  for (let i = 0; i < words.length; i++) {
    if (ADULT_WORDS.has(words[i])) return true;
    if ((words[i] === 'sex' || words[i] === 'sexy') && ((words[i + 1] && ADULT_SEX_PAIR.has(words[i + 1])) || (words[i - 1] && ADULT_SEX_PAIR.has(words[i - 1])))) return true;
  }
  return false;
}
function adultKeywordHit(parsed, host) {
  try {
    if (!/^https?:$/.test(parsed.protocol)) return false;
    const name = host.replace(/^www\./, '');
    for (const part of ADULT_HOST_PARTS) if (name.includes(part)) return true;
    if (/(^|[.-])xxx([.-]|$)/.test(name) || /\.(xxx|porn|adult|sex)$/.test(name)) return true;
    for (const key of SEARCH_PARAMS) {
      const value = parsed.searchParams.get(key);
      if (value && value.length < 300 && adultWordsHit(value)) return true;
    }
    const segments = decodeURIComponent(parsed.pathname).split('/');
    if (/search|results|find|s$/i.test(segments[1] || '') && segments[2] && adultWordsHit(segments.slice(2).join(' '))) return true;
    return false;
  } catch (_) { return false; }
}
function blockCategoryFor(details) {
  try {
    const parsed = new URL(details.url);
    const host = parsed.hostname.toLowerCase().replace(/\.$/, '');
    const cfg = cfgFor(details.tabId, details.type === 'main_frame');
    if (cfg.block.some((domain) => hostMatches(host, domain))) return 'custom';
    if (cfg.allow.some((domain) => hostMatches(host, domain))) return '';
    const labels = host.split('.');
    if (cfg.categories.adult && details.type === 'main_frame' && adultKeywordHit(parsed, host)) return 'adult';
    if (cfg.categories.adult && ADULT_HOSTS.size > 0) {
      for (let k = 0; k < labels.length - 1; k++) if (ADULT_HOSTS.has(labels.slice(k).join('.'))) return 'adult';
    }
    for (let k = 0; k < labels.length - 1; k++) {
      const category = hostIndex.get(labels.slice(k).join('.'));
      if (category && cfg.categories[category]) return category;
    }
    const learnedHit = learnedCategory(host, cfg, details);
    if (learnedHit) return learnedHit;
    const listed = listCategory(parsed, host, cfg, details);
    if (listed) return listed;
    return pathCategory(parsed, host, cfg, details);
  } catch (_) { return ''; }
}
function isBlockedRequest(rawUrl, tabId) {
  return blockCategoryFor({ url: rawUrl, tabId: tabId }) !== '';
}
const blockCounts = new Map();
function bump(tabId, category) {
  if (!Number.isInteger(tabId) || tabId < 0) return;
  let entry = blockCounts.get(tabId);
  if (!entry) { entry = { total: 0, byCategory: {} }; blockCounts.set(tabId, entry); }
  entry.total += 1;
  entry.byCategory[category] = (entry.byCategory[category] || 0) + 1;
}
function statsFor(tabId) {
  const entry = blockCounts.get(tabId);
  return entry ? { blocked: entry.total, byCategory: entry.byCategory } : { blocked: 0, byCategory: {} };
}
function isPrivateIpv4(octets) {
  if (!octets || octets.length !== 4) return false;
  const a = octets[0], b = octets[1], c = octets[2];
  return a === 0 || a === 10 || a === 127 || a >= 224 ||
    (a === 100 && b >= 64 && b <= 127) ||
    (a === 169 && b === 254) ||
    (a === 172 && b >= 16 && b <= 31) ||
    (a === 192 && b === 168) ||
    (a === 192 && b === 0 && (c === 0 || c === 2)) ||
    (a === 198 && (b === 18 || b === 19)) ||
    (a === 198 && b === 51 && c === 100) ||
    (a === 203 && b === 0 && c === 113);
}
function parseIpv4(host) {
  const m = host.match(/^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/);
  if (!m) return null;
  const values = m.slice(1).map(Number);
  return values.every((v) => Number.isInteger(v) && v >= 0 && v <= 255) ? values : null;
}
function parseIpv6(host) {
  let value = host.toLowerCase();
  if (!value || value.indexOf('%') !== -1) return null;
  if (value.indexOf('.') !== -1) {
    const colon = value.lastIndexOf(':');
    if (colon < 0) return null;
    const v4 = parseIpv4(value.slice(colon + 1));
    if (!v4) return null;
    const high = ((v4[0] << 8) | v4[1]).toString(16);
    const low = ((v4[2] << 8) | v4[3]).toString(16);
    value = value.slice(0, colon + 1) + high + ':' + low;
  }
  if ((value.match(/::/g) || []).length > 1) return null;
  let groups;
  if (value.indexOf('::') !== -1) {
    const halves = value.split('::');
    const left = halves[0] ? halves[0].split(':') : [];
    const right = halves[1] ? halves[1].split(':') : [];
    const zeros = 8 - left.length - right.length;
    if (zeros < 1) return null;
    groups = left.concat(new Array(zeros).fill('0'), right);
  } else {
    groups = value.split(':');
    if (groups.length !== 8) return null;
  }
  if (groups.length !== 8 || groups.some((g) => !/^[0-9a-f]{1,4}$/.test(g))) return null;
  return groups.map((g) => parseInt(g, 16));
}
function ipv4FromGroups(groups) {
  return [groups[6] >>> 8, groups[6] & 255, groups[7] >>> 8, groups[7] & 255];
}
function isLocalRequest(rawUrl) {
  try {
    const h = new URL(rawUrl).hostname.toLowerCase().replace(/\.$/, '');
    if (h === 'localhost' || /\.(localhost|local|localdomain|lan|internal|intranet|home\.arpa)$/.test(h)) return true;
    const v4 = parseIpv4(h);
    if (v4) return isPrivateIpv4(v4);
    if (h.indexOf(':') === -1) return false;
    const ip = parseIpv6(h.replace(/^\[|\]$/g, ''));
    if (!ip) return true; // Fail closed for malformed IPv6 literals.
    if (ip.slice(0, 5).every((v) => v === 0) && ip[5] === 0xffff) {
      return isPrivateIpv4(ipv4FromGroups(ip));
    }
    const nat64WellKnown = ip[0] === 0x0064 && ip[1] === 0xff9b && ip.slice(2, 6).every((v) => v === 0);
    const nat64LocalUse = ip[0] === 0x0064 && ip[1] === 0xff9b && ip[2] === 0x0001;
    if (nat64LocalUse) return true;
    if (nat64WellKnown) return isPrivateIpv4(ipv4FromGroups(ip));
    if (ip.every((v) => v === 0) || (ip.slice(0, 7).every((v) => v === 0) && ip[7] === 1)) return true;
    if (ip.slice(0, 6).every((v) => v === 0)) return isPrivateIpv4(ipv4FromGroups(ip)); // deprecated ::/96 compatibility form
    if ((ip[0] & 0xfe00) === 0xfc00) return true; // fc00::/7
    if ((ip[0] & 0xffc0) === 0xfe80) return true; // fe80::/10
    if ((ip[0] & 0xffc0) === 0xfec0) return true; // deprecated site-local fec0::/10
    if ((ip[0] & 0xff00) === 0xff00) return true; // ff00::/8 multicast
    return false;
  } catch (_) { return true; }
}
// ---- YouTube: remove the ad instructions from the player data before the player reads them ----
// YouTube's player data lists ad breaks under adPlacements, playerAds and adSlots. Renaming those keys makes the
// player see no ads. Ads that YouTube stitches into the video stream itself cannot be removed this way.
const YT_AD_KEYS = /"(adPlacements|playerAds|adSlots)"(\s*:)/g;
const YT_MAX_BYTES = 6 * 1024 * 1024;
function isYoutubePlayerData(details) {
  try {
    const parsed = new URL(details.url);
    const host = parsed.hostname.toLowerCase();
    if (!hostMatches(host, 'youtube.com')) return false;
    const path = parsed.pathname;
    if (details.type === 'main_frame') return path === '/watch' || path.startsWith('/shorts/') || path.startsWith('/live/');
    if (details.type === 'xmlhttprequest') {
      return path === '/youtubei/v1/player' || path === '/youtubei/v1/next' ||
        path === '/youtubei/v1/reel/reel_item_watch' || path === '/youtubei/v1/get_watch';
    }
  } catch (_) { /* not a URL */ }
  return false;
}
function stripYoutubeAds(text) {
  return String(text).replace(YT_AD_KEYS, '"gl_$1"$2');
}
function rewriteYoutubePlayerData(details) {
  try {
    if (!details.requestId || typeof browser.webRequest.filterResponseData !== 'function' || typeof TextDecoder === 'undefined' || typeof TextEncoder === 'undefined') return;
    const filter = browser.webRequest.filterResponseData(details.requestId);
    const decoder = new TextDecoder('utf-8');
    const encoder = new TextEncoder();
    const chunks = [];
    let size = 0;
    let passthrough = false;
    filter.ondata = (event) => {
      if (passthrough) { filter.write(event.data); return; }
      size += event.data.byteLength;
      if (size > YT_MAX_BYTES) {
        passthrough = true;
        for (const chunk of chunks) filter.write(chunk);
        chunks.length = 0;
        filter.write(event.data);
        return;
      }
      chunks.push(event.data);
    };
    filter.onstop = () => {
      try {
        if (!passthrough) {
          let text = '';
          for (const chunk of chunks) text += decoder.decode(chunk, { stream: true });
          text += decoder.decode();
          filter.write(encoder.encode(stripYoutubeAds(text)));
        }
      } catch (_) {
        if (!passthrough) for (const chunk of chunks) filter.write(chunk);
      }
      filter.close();
    };
    filter.onerror = () => { try { filter.disconnect(); } catch (_) { /* already closed */ } };
  } catch (_) { /* never break the page load */ }
}
// ---- Tracking-parameter removal (the 'attribution' category) ----
// Strips link-tracking parameters such as fbclid, gclid and utm_* from page addresses before the page loads.
const TRACKING_PARAMS = new Set([
  'fbclid', 'gclid', 'gclsrc', 'dclid', 'gbraid', 'wbraid', 'msclkid', 'yclid', 'igshid', 'mc_eid', 'mc_cid', '_hsenc', '_hsmi',
  'mkt_tok', 'ttclid', 'twclid', 'li_fat_id', 'oly_enc_id', 'oly_anon_id', 'vero_id', 'ef_id', '_openstat', 'rb_clickid', 'irclickid'
]);
function isTrackingParam(name) {
  let key = name;
  try { key = decodeURIComponent(name); } catch (_) { /* keep raw */ }
  key = key.toLowerCase();
  return TRACKING_PARAMS.has(key) || key.startsWith('utm_');
}
function cleanTrackingUrl(details) {
  try {
    if ((details.type !== 'main_frame' && details.type !== 'sub_frame') || (details.method && details.method !== 'GET')) return '';
    const cfg = cfgFor(details.tabId);
    if (cfg.categories.attribution === false) return '';
    const parsed = new URL(details.url);
    if (parsed.protocol !== 'https:' && parsed.protocol !== 'http:') return '';
    if (!parsed.search || parsed.search.length < 4) return '';
    const host = parsed.hostname.toLowerCase().replace(/\.$/, '');
    if (isProtectedHost(host) || cfg.allow.some((domain) => hostMatches(host, domain))) return '';
    const kept = [];
    let removed = 0;
    for (const part of parsed.search.slice(1).split('&')) {
      if (part === '') continue;
      const eq = part.indexOf('=');
      const name = eq < 0 ? part : part.slice(0, eq);
      if (isTrackingParam(name)) removed += 1; else kept.push(part);
    }
    if (removed === 0) return '';
    parsed.search = kept.length ? '?' + kept.join('&') : '';
    return parsed.toString();
  } catch (_) { return ''; }
}
// ---- Stand-in scripts ----
// Some pages break when a blocked script is simply missing (they call googletag, ga or dataLayer without checking).
// For a few well-known scripts the blocked request is answered with a harmless GhostLeaf stand-in instead.
const STAND_INS = [
  { host: /(^|\.)(googletagservices\.com|doubleclick\.net)$/, path: /\/gpt\.js$/, file: 'googletag.js' },
  { host: /./, path: /\/adsbygoogle\.js$/, file: 'adsbygoogle.js' },
  { host: /(^|\.)google-analytics\.com$/, path: /\/(?:analytics|ga)\.js$/, file: 'analytics.js' },
  { host: /(^|\.)googletagmanager\.com$/, path: /\/(?:gtm|gtag\/js)/, file: 'gtm.js' },
  { host: /(^|\.)imasdk\.googleapis\.com$/, path: /\/ima3(?:_debug)?\.js$/, file: 'ima3.js' },
  { host: /./, path: /\/(?:ads?|adframe|adsbox|adblock|advert|advertisement|show_ads|pagead)\.js$/, file: 'bait.js' }
];
function standInFor(details, category) {
  try {
    if (details.type !== 'script' || !category || category === 'custom' || category === 'adult' || category === 'local') return '';
    if (typeof browser.runtime.getURL !== 'function') return '';
    const parsed = new URL(details.url);
    for (const entry of STAND_INS) {
      if (entry.host.test(parsed.hostname.toLowerCase()) && entry.path.test(parsed.pathname.toLowerCase())) return browser.runtime.getURL('resources/' + entry.file);
    }
  } catch (_) { /* fall back to blocking */ }
  return '';
}
browser.webRequest.onBeforeRequest.addListener(
  (details) => {
    if (details.type === 'main_frame') { blockCounts.delete(details.tabId); probeSeen.delete(details.tabId); }
    const cleaned = cleanTrackingUrl(details);
    if (cleaned) return { redirectUrl: cleaned };
    const category = isLocalRequest(details.url) ? 'local' : blockCategoryFor(details);
    noteProbe(details, category);
    if (!category) {
      if (isYoutubePlayerData(details)) {
        const cfg = cfgFor(details.tabId);
        const host = hostOfUrl(details.url);
        if (cfg.categories.advertising && !cfg.allow.some((domain) => hostMatches(host, domain))) rewriteYoutubePlayerData(details);
      }
      return {};
    }
    if (details.type !== 'main_frame') bump(details.tabId, category);
    const standIn = standInFor(details, category);
    if (standIn) return { redirectUrl: standIn };
    if (details.type === 'main_frame') {
      try {
        if (typeof browser.runtime.getURL === 'function') return { redirectUrl: browser.runtime.getURL('resources/blocked.html') + '#' + encodeURIComponent(hostOfUrl(details.url) + '|' + category) };
      } catch (_) { /* fall back to cancel */ }
    }
    return { cancel: true };
  },
  { urls: ['<all_urls>'] },
  ['blocking']
);
if (browser.webRequest.onHeadersReceived && typeof browser.webRequest.onHeadersReceived.addListener === 'function') {
  browser.webRequest.onHeadersReceived.addListener(onHeadersSeen, { urls: ['<all_urls>'] }, ['responseHeaders']);
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Browser.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Browser.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import android.view.View
import android.view.ViewGroup
import android.view.MotionEvent
import android.view.ViewConfiguration
import android.widget.FrameLayout
import android.widget.ProgressBar
import android.util.Log
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.WebResponse
import org.mozilla.geckoview.GeckoView
import java.io.File
import java.security.SecureRandom
import java.util.concurrent.ConcurrentHashMap
/**
 * Private bounded diagnostic log. Records lifecycle events and exception types only;
 * never page URLs, titles, cookies, request headers, or page content.
 */
internal object CrashDiagnostics {
    private const val FILE_NAME = "ghostleaf-diagnostics.log"
    private const val MAX_BYTES = 65536L
    @Volatile private var appContext: Context? = null
    fun init(ctx: Context) { appContext = ctx.applicationContext; record("process_start") }
    /** Where it failed: class, method and line of the top frames (no messages, so no addresses or personal data). */
    private fun frames(error: Throwable): String {
        return try {
            var root: Throwable = error
            var guard = 0
            while (root.cause != null && root.cause !== root && guard++ < 6) root = root.cause!!
            val own = root.stackTrace.filter { it.className.startsWith("com.ghostleaf") }.take(5)
            val pick = if (own.isNotEmpty()) own else root.stackTrace.take(3)
            val head = if (root !== error) " cause=" + root.javaClass.simpleName else ""
            head + " at=" + pick.joinToString("|") { it.className.substringAfterLast('.') + "." + it.methodName + ":" + it.lineNumber }
        } catch (e: Exception) { "" }
    }
    @Synchronized fun record(event: String, error: Throwable? = null) {
        val ctx = appContext ?: return
        val suffix = if (error == null) "" else " exception=" + error.javaClass.simpleName + frames(error)
        val line = System.currentTimeMillis().toString() + " " + event + suffix + "\n"
        try {
            val file = File(ctx.filesDir, FILE_NAME)
            file.appendText(line, Charsets.UTF_8)
            if (file.length() > MAX_BYTES) {
                val tail = file.readLines(Charsets.UTF_8).takeLast(500).joinToString("\n", postfix = "\n")
                file.writeText(tail, Charsets.UTF_8)
            }
        } catch (e: Exception) { Log.e("GhostLeafDiag", "Could not persist diagnostic event: " + event, e) }
    }
    fun read(ctx: Context): String {
        val file = File(ctx.applicationContext.filesDir, FILE_NAME)
        return try { if (file.exists()) file.readText(Charsets.UTF_8).takeLast(MAX_BYTES.toInt()) else "No diagnostic events have been recorded yet." }
        catch (e: Exception) { "Could not read diagnostic log: " + e.javaClass.simpleName }
    }
}
/**
 * Streams a download out of the Gecko session that started it, so the request carries that identity's own
 * cookies and nothing else ever sees them. The file lands in app cache and is then sealed into the vault by Dart.
 */
class GeckoDownloads(private val ctx: Context) {
    private class Offer(val identityId: String, val response: WebResponse, val created: Long)
    private val offers = ConcurrentHashMap<String, Offer>()
    private val cancelled = ConcurrentHashMap.newKeySet<String>()
    private val rnd = SecureRandom()
    private fun header(h: Map<String, String>?, name: String): String? =
        h?.entries?.firstOrNull { it.key.equals(name, true) }?.value
    private fun fileName(r: WebResponse): String {
        val cd = header(r.headers, "content-disposition") ?: ""
        val star = Regex("filename\\*\\s*=\\s*[^']*''([^;]+)", RegexOption.IGNORE_CASE).find(cd)?.groupValues?.get(1)
        val plain = Regex("filename\\s*=\\s*\"?([^\";]+)\"?", RegexOption.IGNORE_CASE).find(cd)?.groupValues?.get(1)
        var n = try { star?.let { java.net.URLDecoder.decode(it, "UTF-8") } } catch (e: Exception) { null } ?: plain
        if (n.isNullOrBlank()) n = r.uri.substringBefore('?').substringBefore('#').substringAfterLast('/')
        n = n.replace(Regex("[\\\\/:*?\"<>|\\p{Cntrl}]"), "_").trim().trim('.')
        return if (n.isEmpty()) "download" else n.take(120)
    }
    fun offer(identityId: String, tabId: String, r: WebResponse) {
        val b = ByteArray(12)
        rnd.nextBytes(b)
        val token = b.joinToString("") { "%02x".format(it) }
        offers[token] = Offer(identityId, r, System.currentTimeMillis())
        val len = header(r.headers, "content-length")?.toLongOrNull() ?: -1L
        EventHub.emit("download", mapOf(
            "identityId" to identityId, "tabId" to tabId, "token" to token, "url" to r.uri,
            "name" to fileName(r), "mime" to (header(r.headers, "content-type")?.substringBefore(';')?.trim() ?: ""), "length" to len,
        ))
        Io.main.postDelayed({ drop(token) }, 120_000)
    }
    private fun drop(token: String) {
        val o = offers.remove(token) ?: return
        try { o.response.body?.close() } catch (e: Exception) { }
    }
    fun start(identityId: String, token: String, maxBytes: Long) {
        val o = offers.remove(token) ?: throw NativeError("NO_DOWNLOAD", "This download offer expired")
        if (o.identityId != identityId) {
            try { o.response.body?.close() } catch (e: Exception) { }
            throw NativeError("OWNERSHIP", "This download belongs to another identity")
        }
        val name = fileName(o.response)
        val total = header(o.response.headers, "content-length")?.toLongOrNull() ?: -1L
        Io.run {
            val dir = File(ctx.cacheDir, "gl_dl").apply { mkdirs() }
            val out = File(dir, "s_$token")
            try {
                val free = dir.usableSpace
                if (free < 256L * 1024L * 1024L || (total > 0 && total > free - 256L * 1024L * 1024L)) {
                    throw java.io.IOException("Not enough free storage while preserving the 256 MB safety reserve")
                }
                val input = o.response.body ?: throw java.io.IOException("empty response")
                var done = 0L
                var last = 0L
                input.use { ins ->
                    out.outputStream().use { os ->
                        val buf = ByteArray(64 * 1024)
                        while (true) {
                            if (cancelled.remove(token)) throw java.io.IOException("canceled")
                            val n = ins.read(buf)
                            if (n < 0) break
                            os.write(buf, 0, n)
                            done += n
                            if (maxBytes > 0 && done > maxBytes) throw java.io.IOException("download exceeded the configured size limit")
                            if (done / (8L * 1024L * 1024L) != (done - n) / (8L * 1024L * 1024L) && dir.usableSpace < 256L * 1024L * 1024L) {
                                throw java.io.IOException("Stopped to preserve 256 MB of free device storage")
                            }
                            val now = System.currentTimeMillis()
                            if (now - last > 250) {
                                last = now
                                EventHub.emit("downloadProgress", mapOf("token" to token, "received" to done, "total" to total))
                            }
                        }
                    }
                }
                EventHub.emit("downloadDone", mapOf("token" to token, "path" to out.absolutePath, "name" to name, "size" to done))
            } catch (e: Exception) {
                out.delete()
                EventHub.emit("downloadFailed", mapOf("token" to token, "message" to (e.message ?: "download failed")))
            }
        }
    }
    private val ytAgent = "com.google.android.apps.youtube.vr.oculus/1.60.19 (Linux; U; Android 12; en_US; Quest 3; Build/SQ3A.220605.009.A1; Cronet/132.0.6808.3)"
    private fun ytHostOk(u: String): Boolean = try {
        u.startsWith("https://") && (java.net.URI(u).host ?: "").endsWith(".googlevideo.com")
    } catch (e: Exception) { false }
    /** Downloads one stream in 9 MB pieces (what the YouTube apps do) and reports the bytes through [onBytes]. */
    private fun ytFetch(url: String, dest: File, size: Long, token: String, onBytes: (Long) -> Unit) {
        if (size <= 0L) throw java.io.IOException("The video size is unknown")
        dest.outputStream().use { os ->
            var pos = 0L
            val chunk = 9L * 1024L * 1024L
            val buf = ByteArray(64 * 1024)
            while (pos < size) {
                if (cancelled.contains(token)) throw java.io.IOException("canceled")
                val end = minOf(pos + chunk, size) - 1
                val conn = java.net.URL(url + "&range=" + pos + "-" + end).openConnection() as java.net.HttpURLConnection
                try {
                    conn.setRequestProperty("User-Agent", ytAgent)
                    conn.connectTimeout = 15000
                    conn.readTimeout = 30000
                    val code = conn.responseCode
                    if (code !in 200..299) throw java.io.IOException("YouTube refused the download (error " + code + ")")
                    var got = 0L
                    conn.inputStream.use { ins ->
                        while (true) {
                            if (cancelled.contains(token)) throw java.io.IOException("canceled")
                            val n = ins.read(buf)
                            if (n < 0) break
                            os.write(buf, 0, n)
                            got += n
                            onBytes(n.toLong())
                        }
                    }
                    if (got <= 0L) throw java.io.IOException("The stream ended early")
                    pos += got
                } finally {
                    conn.disconnect()
                }
            }
        }
    }
    private fun ytMux(video: File, audio: File, out: File) {
        val muxer = android.media.MediaMuxer(out.absolutePath, android.media.MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        val vx = android.media.MediaExtractor()
        val ax = android.media.MediaExtractor()
        try {
            vx.setDataSource(video.absolutePath)
            ax.setDataSource(audio.absolutePath)
            fun pick(ex: android.media.MediaExtractor, prefix: String): Int {
                for (i in 0 until ex.trackCount) {
                    val mime = ex.getTrackFormat(i).getString(android.media.MediaFormat.KEY_MIME) ?: ""
                    if (mime.startsWith(prefix)) return i
                }
                throw java.io.IOException("The downloaded file has no " + prefix.trimEnd('/') + " track")
            }
            val vt = pick(vx, "video/")
            val at = pick(ax, "audio/")
            vx.selectTrack(vt)
            ax.selectTrack(at)
            val vi = muxer.addTrack(vx.getTrackFormat(vt))
            val ai = muxer.addTrack(ax.getTrackFormat(at))
            muxer.start()
            val buf = java.nio.ByteBuffer.allocate(4 * 1024 * 1024)
            val info = android.media.MediaCodec.BufferInfo()
            fun copy(ex: android.media.MediaExtractor, track: Int) {
                while (true) {
                    buf.clear()
                    val n = ex.readSampleData(buf, 0)
                    if (n < 0) break
                    val key = (ex.sampleFlags and android.media.MediaExtractor.SAMPLE_FLAG_SYNC) != 0
                    info.set(0, n, ex.sampleTime, if (key) android.media.MediaCodec.BUFFER_FLAG_KEY_FRAME else 0)
                    muxer.writeSampleData(track, buf, info)
                    ex.advance()
                }
            }
            copy(vx, vi)
            copy(ax, ai)
            muxer.stop()
        } finally {
            try { muxer.release() } catch (e: Exception) { }
            try { vx.release() } catch (e: Exception) { }
            try { ax.release() } catch (e: Exception) { }
        }
    }
    /** Video download. [videoUrl] and [audioUrl] are googlevideo.com links; one of them may be empty. */
    fun startYt(identityId: String, token: String, name: String, videoUrl: String, audioUrl: String, videoSize: Long, audioSize: Long, maxBytes: Long) {
        if (identityId.isEmpty() || (videoUrl.isEmpty() && audioUrl.isEmpty())) throw NativeError("BAD_URL", "No stream link was given")
        if ((videoUrl.isNotEmpty() && !ytHostOk(videoUrl)) || (audioUrl.isNotEmpty() && !ytHostOk(audioUrl))) {
            throw NativeError("BAD_URL", "That is not a YouTube stream link")
        }
        val total = (if (videoUrl.isNotEmpty()) videoSize else 0L) + (if (audioUrl.isNotEmpty()) audioSize else 0L)
        Io.run {
            val dir = File(ctx.cacheDir, "gl_dl").apply { mkdirs() }
            val vf = File(dir, "yv_" + token)
            val af = File(dir, "ya_" + token)
            val out = File(dir, "s_" + token)
            try {
                if (maxBytes > 0 && total > maxBytes) throw java.io.IOException("This video is larger than the download size limit in Settings")
                if (dir.usableSpace < total * 2L + 256L * 1024L * 1024L) throw java.io.IOException("Not enough free storage for this video")
                val done = java.util.concurrent.atomic.AtomicLong(0L)
                var last = 0L
                val progress = { n: Long ->
                    val d = done.addAndGet(n)
                    val now = System.currentTimeMillis()
                    if (now - last > 250) {
                        last = now
                        EventHub.emit("downloadProgress", mapOf("token" to token, "received" to d, "total" to total))
                    }
                }
                if (videoUrl.isNotEmpty()) ytFetch(videoUrl, vf, videoSize, token, progress)
                if (audioUrl.isNotEmpty()) ytFetch(audioUrl, af, audioSize, token, progress)
                if (videoUrl.isNotEmpty() && audioUrl.isNotEmpty()) {
                    ytMux(vf, af, out)
                } else {
                    val single = if (videoUrl.isNotEmpty()) vf else af
                    if (!single.renameTo(out)) { single.copyTo(out, true) }
                }
                EventHub.emit("downloadDone", mapOf("token" to token, "path" to out.absolutePath, "name" to name, "size" to out.length()))
            } catch (e: Exception) {
                out.delete()
                EventHub.emit("downloadFailed", mapOf("token" to token, "message" to (e.message ?: "download failed")))
            } finally {
                vf.delete()
                af.delete()
                cancelled.remove(token)
            }
        }
    }
    fun cancel(token: String) {
        cancelled.add(token)
        drop(token)
    }
    fun dropAll() {
        for (k in offers.keys.toList()) drop(k)
    }
}
/** Chrome/Brave-style circular pull-to-refresh indicator that follows the finger and spins while the page reloads. */
class PullRefreshIndicator(ctx: Context) : View(ctx) {
    private val density = ctx.resources.displayMetrics.density
    val sizePx = (40f * density).toInt()
    private val discPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
        color = android.graphics.Color.rgb(20, 26, 28)
    }
    private val arcPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
        color = android.graphics.Color.rgb(94, 234, 212)
        style = android.graphics.Paint.Style.STROKE
        strokeWidth = 3f * density
        strokeCap = android.graphics.Paint.Cap.ROUND
    }
    private val arcRect = android.graphics.RectF()
    private var sweep = 60f
    private var spin = 0f
    private var spinner: android.animation.ValueAnimator? = null
    init {
        visibility = View.GONE
        elevation = 6f * density
        outlineProvider = object : android.view.ViewOutlineProvider() {
            override fun getOutline(view: View, outline: android.graphics.Outline) {
                outline.setOval(0, 0, view.width, view.height)
            }
        }
    }
    override fun onDraw(canvas: android.graphics.Canvas) {
        val w = width.toFloat()
        val h = height.toFloat()
        canvas.drawCircle(w / 2f, h / 2f, w / 2f, discPaint)
        val inset = 10f * density
        arcRect.set(inset, inset, w - inset, h - inset)
        canvas.drawArc(arcRect, -90f + spin, sweep, false, arcPaint)
    }
    private fun stopSpin() {
        spinner?.cancel()
        spinner = null
    }
    /** Follow the finger: [fraction] is 0..1 progress to the trigger point, [offsetPx] how far the disc has travelled down. */
    fun pull(fraction: Float, offsetPx: Float) {
        stopSpin()
        animate().cancel()
        visibility = View.VISIBLE
        val f = fraction.coerceIn(0f, 1f)
        alpha = (f * 1.6f).coerceAtMost(1f)
        scaleX = 0.7f + 0.3f * f
        scaleY = scaleX
        translationY = offsetPx - sizePx
        sweep = 60f + 210f * f
        spin = f * 300f
        invalidate()
    }
    /** Settle at the hold position and spin until [dismiss] is called. */
    fun startRefresh(holdPx: Float) {
        stopSpin()
        animate().cancel()
        visibility = View.VISIBLE
        animate().translationY(holdPx - sizePx).alpha(1f).scaleX(1f).scaleY(1f).setDuration(150L).start()
        spinner = android.animation.ValueAnimator.ofFloat(0f, 360f).apply {
            duration = 1000L
            repeatCount = android.animation.ValueAnimator.INFINITE
            interpolator = android.view.animation.LinearInterpolator()
            addUpdateListener {
                val v = it.animatedValue as Float
                spin = v
                sweep = 100f + 140f * (0.5f + 0.5f * kotlin.math.sin(Math.toRadians(v.toDouble())).toFloat())
                invalidate()
            }
            start()
        }
    }
    /** Shrink and fade away (release without triggering, or the reload finished). */
    fun dismiss() {
        stopSpin()
        if (visibility != View.VISIBLE) return
        animate().cancel()
        animate().alpha(0f).scaleX(0.5f).scaleY(0.5f).setDuration(180L).withEndAction {
            visibility = View.GONE
        }.start()
    }
    fun resetNow() {
        stopSpin()
        animate().cancel()
        visibility = View.GONE
    }
}
/** Hosts one GeckoView. The tab it shows is chosen by the creation params, and ownership is checked natively. */
class GeckoPlatformView(
    ctx: Context, private val tabs: TabManager, private val ids: IdentityManager, args: Map<*, *>?,
) : PlatformView {
    private val root = FrameLayout(ctx)
    private val view = GeckoView(ctx)
    private val indicator = PullRefreshIndicator(ctx)
    private val identityId = (args?.get("identityId") as? String) ?: ""
    private val tabId = (args?.get("tabId") as? String) ?: ""
    private var refreshing = false
    private val density = ctx.resources.displayMetrics.density
    private val holdOffset = 56f * density
    private val finishCheck = object : Runnable {
        override fun run() {
            val elapsed = android.os.SystemClock.uptimeMillis() - refreshStartedAt
            val loading = try { tabs.isLoading(identityId, tabId) } catch (e: Exception) { false }
            if ((!loading && elapsed >= 700L) || elapsed >= 15000L) finishRefresh() else root.postDelayed(this, 120L)
        }
    }
    private var refreshStartedAt = 0L
    private fun beginRefresh() {
        refreshing = true
        refreshStartedAt = android.os.SystemClock.uptimeMillis()
        indicator.startRefresh(holdOffset)
        tabs.reload(identityId, tabId)
        root.removeCallbacks(finishCheck)
        root.postDelayed(finishCheck, 700L)
    }
    private fun finishRefresh() {
        root.removeCallbacks(finishCheck)
        refreshing = false
        indicator.dismiss()
    }
    init {
        view.isFocusable = true
        view.isFocusableInTouchMode = true
        root.isFocusable = true
        root.isFocusableInTouchMode = true
        root.addView(view, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        root.addView(indicator, FrameLayout.LayoutParams(indicator.sizePx, indicator.sizePx).apply {
            gravity = android.view.Gravity.TOP or android.view.Gravity.CENTER_HORIZONTAL
        })
        CrashDiagnostics.record("geckoview_view_attach_begin")
        try {
            val s = tabs.activate(identityId, tabId)
            view.setSession(s)
            tabs.registerView(tabId, view)
            CrashDiagnostics.record("geckoview_view_attach_success")
            var downX = 0f
            var downY = 0f
            var startY = 0f
            var pullCandidate = false
            var pulling = false
            var armed = false
            val touchSlop = ViewConfiguration.get(ctx).scaledTouchSlop
            // Finger travel needed to trigger a refresh (similar to Chrome/Brave); the disc itself moves at half speed.
            val triggerDistance = 110f * density
            val maxOffset = 80f * density
            fun cancelPull() {
                if (pulling && !refreshing) indicator.dismiss()
                pullCandidate = false
                pulling = false
                armed = false
            }
            view.setOnTouchListener { v, event ->
                when (event.actionMasked) {
                    MotionEvent.ACTION_DOWN -> {
                        v.requestFocus()
                        v.requestFocusFromTouch()
                        downX = event.x
                        downY = event.y
                        pulling = false
                        armed = false
                        tabs.clearInnerScroll(identityId, tabId)
                        pullCandidate = !refreshing && tabs.isAtTop(identityId, tabId)
                    }
                    MotionEvent.ACTION_POINTER_DOWN -> cancelPull() // pinch-zoom or multi-finger: never refresh
                    MotionEvent.ACTION_MOVE -> {
                        if (pullCandidate) {
                            val dx = event.x - downX
                            val dy = event.y - downY
                            if (!pulling) {
                                if (dy < -touchSlop || (kotlin.math.abs(dx) > touchSlop && kotlin.math.abs(dx) > dy)) {
                                    pullCandidate = false // scrolling up or sideways
                                } else if (dy > touchSlop * 2f && dy > kotlin.math.abs(dx) && event.eventTime - event.downTime >= 70L && (tabs.innerAcked(identityId, tabId) || event.eventTime - event.downTime >= 250L) && tabs.isAtTop(identityId, tabId) && !tabs.inInnerScroll(identityId, tabId)) {
                                    pulling = true
                                    startY = event.y
                                    v.parent?.requestDisallowInterceptTouchEvent(true)
                                }
                            }
                            if (pulling) {
                                if (!tabs.isAtTop(identityId, tabId) || tabs.inInnerScroll(identityId, tabId)) {
                                    cancelPull() // the page started scrolling, so this is a normal scroll
                                } else {
                                    val dist = (event.y - startY).coerceAtLeast(0f)
                                    val fraction = dist / triggerDistance
                                    indicator.pull(fraction, (dist * 0.5f).coerceAtMost(maxOffset))
                                    armed = dist >= triggerDistance
                                }
                            }
                        }
                    }
                    MotionEvent.ACTION_UP -> {
                        if (pulling && armed && tabs.isAtTop(identityId, tabId) && !tabs.inInnerScroll(identityId, tabId)) beginRefresh() else cancelPull()
                        pullCandidate = false
                        pulling = false
                        armed = false
                    }
                    MotionEvent.ACTION_CANCEL -> cancelPull()
                }
                ids.touch(identityId)
                false
            }
            view.requestFocus()
        } catch (e: Exception) {
            Log.e("GhostLeaf", "GeckoView attach failed", e)
            CrashDiagnostics.record("geckoview_view_attach_failed", e)
        }
    }
    override fun getView(): View = root
    override fun dispose() {
        tabs.unregisterView(tabId)
        root.removeCallbacks(finishCheck)
        indicator.resetNow()
        try { view.releaseSession() } catch (e: Exception) {
            Log.e("GhostLeaf", "GeckoView release failed", e)
            CrashDiagnostics.record("geckoview_view_release_failed", e)
        }
        try { tabs.keepAlive(tabId) } catch (e: Exception) { }
        root.removeAllViews()
    }
}
class GeckoViewFactory(private val tabs: TabManager, private val ids: IdentityManager) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        GeckoPlatformView(context, tabs, ids, args as? Map<*, *>)
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Core.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Core.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import androidx.fragment.app.FragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
/** Wires the identity, tab, security, privacy and browser modules to their Flutter channels. */
class Core(private val act: FragmentActivity) {
    private val app = act.applicationContext
    private val keys = KeyVault()
    private val db = IdentityDb(app, keys)
    val ids = IdentityManager(app, db, keys)
    private val downloads = GeckoDownloads(app)
    val tabs = TabManager(app, ids, downloads)
    init { tabs.activity = act }
    private var started = false
    fun attach(engine: FlutterEngine) {
        val m = engine.dartExecutor.binaryMessenger
        EventChannel(m, "ghostleaf/events").setStreamHandler(EventHub)
        engine.platformViewsController.registry.registerViewFactory("ghostleaf/gecko", GeckoViewFactory(tabs, ids))
        MethodChannel(m, "ghostleaf/identity").setMethodCallHandler { c, r -> identity(c, r) }
        MethodChannel(m, "ghostleaf/tabs").setMethodCallHandler { c, r -> tabsCall(c, r) }
        MethodChannel(m, "ghostleaf/security").setMethodCallHandler { c, r -> security(c, r) }
        MethodChannel(m, "ghostleaf/privacy").setMethodCallHandler { c, r -> privacy(c, r) }
        MethodChannel(m, "ghostleaf/browser").setMethodCallHandler { c, r -> browser(c, r) }
    }
    /** Idempotent. Loads identities, starts Gecko once and finishes wipes that an earlier crash left behind. */
    private fun boot(r: MethodChannel.Result, then: () -> Unit) {
        if (started) { then(); return }
        Io.run {
            try {
                ids.load()
                Io.ui {
                    try {
                        tabs.startRuntime()
                        ids.finishPendingWipes()
                        started = true
                        then()
                    } catch (e: Exception) {
                        Reply.fail(r, "ENGINE", e.message ?: "The browser engine could not start")
                    }
                }
            } catch (e: Exception) {
                Io.ui { Reply.fail(r, "NATIVE_ERROR", e.message ?: e.javaClass.simpleName) }
            }
        }
    }
    private fun fail(r: MethodChannel.Result, e: Exception) {
        if (e is NativeError) Reply.fail(r, e.code, e.message ?: "") else Reply.fail(r, "NATIVE_ERROR", e.message ?: e.javaClass.simpleName)
    }
    private fun MethodCall.s(k: String): String = argument<String>(k) ?: ""
    private fun MethodCall.b(k: String, d: Boolean): Boolean = argument<Boolean>(k) ?: d
    private fun MethodCall.n(k: String): Int? = argument<Number>(k)?.toInt()
    private fun identity(c: MethodCall, r: MethodChannel.Result) {
        when (c.method) {
            "list" -> boot(r) {
                Reply.ui(r) { mapOf("identities" to ids.all().map { ids.toMap(it, tabs.count(it.id)) }) }
            }
            "capabilities" -> Reply.ui(r) {
                mapOf("biometric" to BiometricLock.biometricAvailable(app), "credential" to BiometricLock.credentialAvailable(app))
            }
            "create" -> boot(r) {
                Reply.io(r) {
                    val i = ids.create(
                        c.s("name"), c.b("temporary", false), (c.n("color") ?: 0x10B981) and 0xFFFFFF, c.s("icon").ifEmpty { "person" },
                        c.s("closePolicy").ifEmpty { "manual" }, c.n("ttlMinutes") ?: 30,
                    )
                    ids.toMap(i, 0)
                }
            }
            "update" -> Reply.io(r) {
                ids.update(c.s("id"), c.argument<String>("name"), c.n("color")?.and(0xFFFFFF), c.argument<String>("icon"),
                    c.argument<Boolean>("keepHistory"), c.argument<String>("closePolicy"), c.n("ttlMinutes"))
                null
            }
            "delete" -> Reply.ui(r) {
                ids.delete(c.s("id"), c.argument<String>("confirm"))
                null
            }
            "setLock" -> Reply.io(r) {
                ids.setLock(c.s("id"), c.s("method"), c.argument<String>("pin"), c.b("autoLock", true), c.n("lockSeconds") ?: 300, c.b("reauth", false))
                null
            }
            "authenticate" -> Io.ui {
                try {
                    BiometricLock.prompt(act, c.s("title").ifEmpty { "Confirm it is you" }, true) { ok -> Reply.ok(r, ok) }
                } catch (e: Exception) {
                    Reply.ok(r, false)
                }
            }
            "unlock" -> unlock(c, r)
            "lock" -> Reply.ui(r) { ids.lock(c.s("id")); null }
            "lockAll" -> Reply.ui(r) { ids.lockAll(); null }
            "touch" -> Reply.ui(r) { ids.touch(c.s("id")); null }
            "sweep" -> Reply.ui(r) { ids.sweep(c.argument<String>("foreground")); null }
            "appState" -> Reply.ui(r) {
                if (c.b("foreground", true)) ids.sweep(null) else { ids.appBackgrounded(); tabs.persistAll() }
                null
            }
            else -> r.notImplemented()
        }
    }
    private fun unlock(c: MethodCall, r: MethodChannel.Result) {
        val id = c.s("id")
        val i = ids.find(id)
        if (i == null) { Reply.fail(r, "NO_IDENTITY", "Unknown identity"); return }
        if (!ids.isLocked(id)) { Reply.ok(r, null); return }
        when (i.lockMethod) {
            "pin" -> Reply.io(r) { ids.verifyPin(id, c.s("pin")); null }
            "biometric", "device" -> Io.ui {
                try {
                    BiometricLock.prompt(act, "Unlock ${i.name}", i.lockMethod == "device") { ok ->
                        if (ok) { ids.markUnlocked(id); Reply.ok(r, null) } else {
                            ids.db.logEvent("unlock_failed", id, i.lockMethod)
                            Reply.fail(r, "AUTH_FAILED", "Authentication was not completed")
                        }
                    }
                } catch (e: Exception) {
                    fail(r, e)
                }
            }
            else -> Reply.fail(r, "BAD_METHOD", "This identity has no lock method")
        }
    }
    private fun tabsCall(c: MethodCall, r: MethodChannel.Result) {
        val id = c.s("identityId")
        when (c.method) {
            "list" -> boot(r) {
                Io.run {
                    try {
                        val i = ids.open(id)
                        val rows = if (!i.temporary && !tabs.isLoaded(id)) ids.db.loadTabs(i) else emptyList()
                        Io.ui {
                            try {
                                if (!i.temporary) tabs.loadRows(i, rows)
                                if (tabs.count(id) == 0) tabs.open(id, null)
                                Reply.ok(r, mapOf("tabs" to tabs.list(id), "selected" to tabs.selectedId(id)))
                            } catch (e: Exception) {
                                fail(r, e)
                            }
                        }
                    } catch (e: Exception) {
                        Io.ui { fail(r, e) }
                    }
                }
            }
            "open" -> Reply.ui(r) { tabs.toMap(tabs.open(id, c.argument<String>("url"))) }
            "close" -> Reply.ui(r) { tabs.owned(id, c.s("tabId")); tabs.closeTab(id, c.s("tabId")); null }
            "select" -> Reply.ui(r) { tabs.select(id, c.s("tabId")); null }
            "navigate" -> Reply.ui(r) { tabs.navigate(id, c.s("tabId"), c.s("url")); null }
            "approveNavigationOnce" -> Reply.ui(r) { tabs.approveNavigationOnce(id, c.s("tabId"), c.s("url")); null }
            "back" -> Reply.ui(r) { tabs.back(id, c.s("tabId")); null }
            "forward" -> Reply.ui(r) { tabs.forward(id, c.s("tabId")); null }
            "reload" -> Reply.ui(r) { tabs.reload(id, c.s("tabId")); null }
            "stop" -> Reply.ui(r) { tabs.stop(id, c.s("tabId")); null }
            "pin" -> Reply.ui(r) { tabs.pin(id, c.s("tabId"), c.b("pinned", true)); null }
            "hide" -> Reply.ui(r) { tabs.deactivateIdentity(id); null }
            "exitFullscreen" -> Reply.ui(r) { tabs.exitFullscreen(id, c.s("tabId")); null }
            "sharePage" -> Reply.ui(r) { tabs.sharePage(id, c.s("tabId")); null }
            "homeShortcut" -> Reply.ui(r) { tabs.homeShortcut(id, c.s("tabId")); null }
            "savePdf" -> Reply.ui(r) { tabs.savePdf(id, c.s("tabId")); null }
            "printPage" -> Reply.ui(r) { tabs.printPage(id, c.s("tabId")); null }
            "recentlyClosed" -> Reply.ui(r) { ids.open(id); tabs.recentlyClosed(id) }
            "captureThumb" -> Io.ui {
                try {
                    tabs.captureThumb(id, c.s("tabId")) { Reply.ok(r, null) }
                } catch (e: Exception) {
                    fail(r, e)
                }
            }
            "tabThumb" -> Reply.ui(r) { tabs.thumbOf(id, c.s("tabId")) }
            "setDesktopMode" -> Reply.ui(r) { tabs.setDesktopMode(id, c.s("tabId"), c.b("enabled", true)); null }
            "reopenClosed" -> Reply.ui(r) { tabs.reopenClosed(id, c.n("index") ?: 0) }
            "pageZoom" -> Reply.ui(r) { tabs.setPageZoom(c.n("percent") ?: 100); null }
            else -> r.notImplemented()
        }
    }
    private fun browser(c: MethodCall, r: MethodChannel.Result) {
        val id = c.s("identityId")
        when (c.method) {
            "bookmarks" -> Reply.io(r) { jsonToList(db.listBookmarks(ids.open(id))) }
            "addBookmark" -> Reply.io(r) {
                val i = ids.open(id)
                if (i.temporary) throw NativeError("TEMPORARY", "Temporary identities do not keep bookmarks")
                db.addBookmark(i, c.s("url"), c.s("title"), c.argument<String>("folder") ?: ""); null
            }
            "setBookmarkFolder" -> Reply.io(r) { db.setBookmarkFolder(ids.open(id), (c.argument<Number>("rowId") ?: 0).toLong(), c.argument<String>("folder") ?: ""); null }
            "removeBookmark" -> Reply.io(r) { db.removeBookmark(ids.open(id), (c.argument<Number>("rowId") ?: 0).toLong()); null }
            "readingList" -> Reply.io(r) { jsonToList(db.listReadingItems(ids.open(id))) }
            "saveReadingItem" -> Reply.io(r) {
                val i = ids.open(id)
                if (i.temporary) throw NativeError("TEMPORARY", "Temporary identities do not keep a reading list")
                val url = c.s("url")
                if (url.isBlank() || url.length > 8192 || !(url.startsWith("https://") || url.startsWith("http://")))
                    throw NativeError("BAD_URL", "Only valid HTTP or HTTPS pages can be saved")
                db.addReadingItem(i, url, c.s("title").take(512)); null
            }
            "removeReadingItem" -> Reply.io(r) { db.removeReadingItem(ids.open(id), (c.argument<Number>("rowId") ?: 0).toLong()); null }
            "history" -> Reply.io(r) { jsonToList(db.listHistory(ids.open(id), c.n("limit") ?: 200)) }
            "clearHistory" -> Reply.io(r) {
                val i = ids.open(id)
                val since = (c.argument<Number>("since") ?: 0L).toLong()
                if (since > 0L) db.clearHistorySince(i, since) else db.clearHistory(i)
                null
            }
            "reader", "report", "probe", "rules", "rulesUpdate" -> Io.ui {
                try {
                    tabs.askPage(id, c.s("tabId"), c.method) { res ->
                        if (res == null || res.isEmpty()) Reply.fail(r, "NO_PAGE_SCRIPT", "The page could not be inspected") else Reply.ok(r, res)
                    }
                } catch (e: Exception) {
                    fail(r, e)
                }
            }
            "ytFormats" -> Io.ui {
                try {
                    tabs.askPage(id, c.s("tabId"), c.method, mapOf("videoId" to c.s("videoId")), 20000L) { res ->
                        if (res == null || res.isEmpty()) Reply.fail(r, "NO_PAGE_SCRIPT", "The page could not be reached. Reload the video and try again") else Reply.ok(r, res)
                    }
                } catch (e: Exception) {
                    fail(r, e)
                }
            }
            "ytDownload" -> Reply.ui(r) {
                ids.open(id)
                downloads.startYt(
                    id, c.s("token"), c.s("name"), c.s("videoUrl"), c.s("audioUrl"),
                    (c.argument<Number>("videoSize") ?: 0L).toLong(), (c.argument<Number>("audioSize") ?: 0L).toLong(),
                    (c.argument<Number>("maxBytes") ?: 0L).toLong()
                ); null
            }
            "rulesRemove" -> Io.ui {
                try {
                    tabs.askPage(id, c.s("tabId"), c.method, mapOf("site" to c.s("site"))) { res ->
                        if (res == null || res.isEmpty()) Reply.fail(r, "NO_PAGE_SCRIPT", "The blocker could not be reached on this page") else Reply.ok(r, res)
                    }
                } catch (e: Exception) {
                    fail(r, e)
                }
            }
            "findPage" -> Io.ui {
                try {
                    tabs.askPage(id, c.s("tabId"), c.method, mapOf(
                        "query" to c.s("query"),
                        "backward" to c.b("backward", false)
                    )) { res ->
                        if (res == null || res.isEmpty()) Reply.fail(r, "NO_PAGE_SCRIPT", "The page could not be searched") else Reply.ok(r, res)
                    }
                } catch (e: Exception) {
                    fail(r, e)
                }
            }
            "toggleDesktopMode" -> Reply.ui(r) {
                tabs.toggleDesktopMode(id, c.s("tabId"))
            }
            "setCosmetic" -> Reply.ui(r) { tabs.updateCosmetic(c.b("on", true)); null }
            "setAccessibility" -> Reply.ui(r) { tabs.updateAccessibility(id); null }
            "refreshFilterConfig" -> Reply.ui(r) { tabs.refreshFilterConfig(id); null }
            "downloadStart" -> Reply.ui(r) {
                ids.open(id)
                downloads.start(id, c.s("token"), (c.argument<Number>("maxBytes") ?: 0L).toLong()); null
            }
            "downloadCancel" -> Reply.ui(r) { downloads.cancel(c.s("token")); null }
            else -> r.notImplemented()
        }
    }
    private fun privacy(c: MethodCall, r: MethodChannel.Result) {
        val id = c.s("identityId")
        when (c.method) {
            "permissions" -> Reply.io(r) { jsonToList(db.listPermissions(ids.open(id))) }
            "setPermission" -> Reply.io(r) { db.setPermission(ids.open(id), c.s("origin"), c.s("perm"), if (c.b("allow", false)) 1 else 0); null }
            "removePermission" -> Reply.io(r) { db.removePermission(ids.open(id), c.s("key"), c.s("perm")); null }
            "clearData" -> Reply.ui(r) { clearIdentityData(id, c.argument<String>("confirm")); null }
            "clearCache" -> Reply.ui(r) {
                GeckoHost.peek()?.storageController?.clearData(org.mozilla.geckoview.StorageController.ClearFlags.ALL_CACHES)
                null
            }
            "clearTabs" -> Reply.ui(r) {
                val i = ids.open(id)
                tabs.closeAllOf(id)
                tabs.forgetClosedTabs()
                Io.run { if (!i.temporary) db.replaceTabs(i, emptyList()) }
                EventHub.emit("tabList", mapOf("identityId" to id, "tabs" to emptyList<Any>()))
                null
            }
            "clearPermissions" -> Reply.io(r) {
                val i = ids.open(id)
                db.clearPermissions(i)
                null
            }
            "clearSiteData" -> Reply.ui(r) {
                val i = ids.open(id)
                GeckoHost.peek()?.storageController?.clearDataForSessionContext(i.contextId)
                null
            }
            "panic" -> Reply.ui(r) { panic(c.s("mode"), id, c.argument<String>("confirm")) }
            else -> r.notImplemented()
        }
    }
    /** Resets one identity's browsing environment (storage, history, tabs). The identity, its lock and its bookmarks stay. */
    private fun clearIdentityData(id: String, confirm: String?) {
        val i = ids.open(id)
        if (!i.temporary && (confirm == null || confirm.trim() != i.name)) throw NativeError("CONFIRM", "Type the identity name to confirm")
        tabs.closeAllOf(id)
        GeckoHost.peek()?.storageController?.clearDataForSessionContext(i.contextId)
        Io.run { if (!i.temporary) { db.clearHistory(i); db.replaceTabs(i, emptyList()) } }
        db.logEvent("identity_data_cleared", id, "")
        EventHub.emit("tabList", mapOf("identityId" to id, "tabs" to emptyList<Any>()))
    }
    /**
     * quick: ends every temporary identity and locks every permanent one. Permanent identities survive.
     * everything: removes all identities; needs the exact phrase WIPE EVERYTHING.
     */
    private fun panic(mode: String, id: String, confirm: String?): Map<String, Any?> {
        when (mode) {
            "everything" -> {
                if (confirm != "WIPE EVERYTHING") throw NativeError("CONFIRM", "Type WIPE EVERYTHING to confirm")
                downloads.dropAll()
                for (i in ids.all()) ids.destroy(i, "panic: wipe everything")
                db.clearEvents()
                ids.load()
                return mapOf("destroyed" to "all")
            }
            else -> {
                val n = ids.all().count { it.temporary }
                downloads.dropAll()
                ids.destroyTemporary(null, "panic")
                tabs.releaseAllPermanent()
                ids.lockAll()
                db.logEvent("panic", null, "quick")
                return mapOf("temporaryDestroyed" to n)
            }
        }
    }
    private fun security(c: MethodCall, r: MethodChannel.Result) {
        when (c.method) {
            "events" -> Reply.io(r) { jsonToList(db.listEvents(c.n("limit") ?: 100)) }
            "clearEvents" -> Reply.io(r) { db.clearEvents(); null }
            "selfTest" -> boot(r) { Reply.ui(r) { SelfTest.run(ids, tabs, keys, db) } }
            "stats" -> Reply.ui(r) { mapOf("liveSessions" to tabs.liveSessionCount(), "identities" to ids.all().size) }
            else -> r.notImplemented()
        }
    }
    fun onDestroy(finishing: Boolean) {
        tabs.persistAll()
        if (finishing) {
            ids.destroyTemporary(null, "app exit")
            downloads.dropAll()
        }
    }
}
/** The isolation test suite from the spec, run on demand from the Security screen. */
object SelfTest {
    fun run(ids: IdentityManager, tabs: TabManager, keys: KeyVault, db: IdentityDb): List<Map<String, Any?>> {
        val out = ArrayList<Map<String, Any?>>()
        fun add(name: String, pass: Boolean, detail: String = "") { out.add(mapOf("name" to name, "pass" to pass, "detail" to detail)) }
        val all = ids.all()
        add("Every identity has its own storage context", all.map { it.contextId }.toSet().size == all.size)
        var a: Identity? = null
        var b: Identity? = null
        var c: Identity? = null
        try {
            a = ids.create("selftest-a", true, 0x336699, "person", "manual", 0)
            b = ids.create("selftest-b", true, 0x993366, "person", "manual", 0)
            add("Contexts never repeat", a.contextId != b.contextId && db.contextUsed(a.contextId) && db.contextUsed(b.contextId))
            val ta = tabs.open(a.id, null)
            var blocked = false
            try { tabs.owned(b.id, ta.id) } catch (e: NativeError) { blocked = e.code == "OWNERSHIP" }
            add("Identity B cannot reach a tab of identity A", blocked)
            var navBlocked = false
            try { tabs.navigate(b.id, ta.id, "https://example.com/") } catch (e: NativeError) { navBlocked = e.code == "OWNERSHIP" }
            add("Identity B cannot navigate a tab of identity A", navBlocked)
            val sealed = keys.seal(keys.key(a.id, a.wrappedKey), "${a.id}:t", "secret".toByteArray())
            var cross = false
            try { keys.open(keys.key(b.id, b.wrappedKey), "${a.id}:t", sealed) } catch (e: Exception) { cross = true }
            add("Identity B's key cannot open identity A's data", cross)
            add("Temporary identities are never written to the database", db.loadPermanent().none { it.id == a.id || it.id == b.id })
            c = ids.create("selftest-c", true, 0x669933, "person", "manual", 0)
            ids.setLock(c.id, "pin", "123456", true, 60, false)
            ids.lock(c.id)
            var lockedOut = false
            try { ids.open(c.id) } catch (e: NativeError) { lockedOut = e.code == "LOCKED" }
            var wrongPin = false
            try { ids.verifyPin(c.id, "000000") } catch (e: NativeError) { wrongPin = e.code == "WRONG_PIN" }
            add("A locked identity refuses access, and a wrong PIN is rejected", lockedOut && wrongPin)
            ids.verifyPin(c.id, "123456")
            add("The right PIN unlocks it", !ids.isLocked(c.id))
            val ctxA = a.contextId
            ids.destroy(a, "self-test")
            add("A destroyed temporary identity is gone", ids.find(a.id) == null && tabs.count(a.id) == 0 && db.contextUsed(ctxA))
            a = null
        } catch (e: Exception) {
            add("Self-test could not finish", false, e.message ?: e.javaClass.simpleName)
        } finally {
            for (x in listOf(a, b, c)) if (x != null && ids.find(x.id) != null) ids.destroy(x, "self-test")
        }
        add("Gecko runtime is running", GeckoHost.peek() != null)
        return out
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/GeckoHost.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/GeckoHost.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import org.mozilla.geckoview.ContentBlocking
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoRuntimeSettings
import java.io.File
/**
 * One GeckoRuntime per process (GeckoView supports exactly one). Its settings are read once, when the
 * first tab is created, from the preferences the Flutter settings screen stores. Changing them in the
 * app therefore takes effect after the next app start.
 */
object GeckoHost {
    private var runtime: GeckoRuntime? = null
    private val dohProviders = listOf(
        "https://mozilla.cloudflare-dns.com/dns-query",
        "https://dns.quad9.net/dns-query",
        "https://dns.mullvad.net/dns-query",
    )
    /** Reads a boolean the Flutter settings screen stored (shared_preferences keeps a "flutter." prefix). */
    fun flag(ctx: Context, key: String, default: Boolean): Boolean =
        (ctx.applicationContext.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).all["flutter.$key"] as? Boolean) ?: default
    fun peek(): GeckoRuntime? = runtime
    @Synchronized
    fun get(ctx: Context): GeckoRuntime {
        runtime?.let { return it }
        val app = ctx.applicationContext
        val all = app.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).all
        fun bool(k: String, d: Boolean): Boolean = (all["flutter.$k"] as? Boolean) ?: d
        fun int(k: String, d: Int): Int = (all["flutter.$k"] as? Number)?.toInt() ?: d
        fun str(k: String, d: String): String = (all["flutter.$k"] as? String) ?: d
        val tor = bool("useTor", false)
        val resist = tor || bool("fingerprintProtection", false)
        val blockWebRtc = tor || bool("blockWebRtc", false)
        val allowAutoplay = bool("allowAutoplay", true)
        val safeBrowsing = bool("safeBrowsing", true)
val maximum = bool("maximumSecurity", false)
        val yaml = buildString {
            append("prefs:\n")
            append("  privacy.resistFingerprinting: $resist\n")
            append("  privacy.fingerprintingProtection: true\n")
            append("  fission.autostart: true\n")
            append("  media.peerconnection.enabled: ${!blockWebRtc}\n")
            append("  media.autoplay.default: ${if (allowAutoplay) 0 else 1}\n")
            append("  media.peerconnection.ice.default_address_only: true\n")
            append("  privacy.donottrackheader.enabled: true\n")
            append("  privacy.globalprivacycontrol.enabled: true\n")
            append("  privacy.trackingprotection.fingerprinting.enabled: true\n")
            append("  privacy.trackingprotection.cryptomining.enabled: true\n")
            append("  privacy.query_stripping.enabled: true\n")
            append("  privacy.query_stripping.enabled.pbmode: true\n")
            append("  network.http.referer.XOriginTrimmingPolicy: 2\n")
            append("  network.dns.disablePrefetch: true\n")
            append("  network.prefetch-next: false\n")
            append("  network.predictor.enabled: false\n")
            append("  network.http.speculative-parallel-limit: 0\n")
            append("  network.captive-portal-service.enabled: false\n")
            append("  network.connectivity-service.enabled: false\n")
            append("  browser.send_pings: false\n")
            append("  geo.enabled: true\n")
            append("  datareporting.healthreport.uploadEnabled: false\n")
            append("  toolkit.telemetry.enabled: false\n")
            append("  app.shield.optoutstudies.enabled: false\n")
            append("  dom.security.https_only_mode: true\n")
            append("  dom.security.https_only_mode_send_http_background_request: false\n")
    append("  security.tls.version.min: 3\n")
    append("  security.tls.enable_0rtt_data: false\n")
    append("  security.ssl.require_safe_negotiation: true\n")
    append("  security.cert_pinning.enforcement_level: 2\n")
    append("  security.mixed_content.block_display_content: true\n")
    append("  network.IDN_show_punycode: true\n")
    append("  dom.battery.enabled: false\n")
    append("  beacon.enabled: false\n")
    append("  security.webauthn.webauthn_enable_android_fido2: true\n")
    append("  security.webauthn.ctap2: true\n")
    if (tor) {
        append("  network.proxy.type: 1\n")
        append("  network.proxy.socks: \"127.0.0.1\"\n")
        append("  network.proxy.socks_port: 9050\n")
        append("  network.proxy.socks_version: 5\n")
        append("  network.proxy.socks_remote_dns: true\n")
        append("  network.proxy.failover_direct: false\n")
        append("  network.proxy.no_proxies_on: \"\"\n")
        append("  network.trr.mode: 5\n")
    }
    if (maximum) {
        append("  javascript.options.ion: false\n")
        append("  javascript.options.baselinejit: false\n")
        append("  javascript.options.native_regexp: false\n")
        append("  javascript.options.asmjs: false\n")
        append("  javascript.options.wasm: false\n")
        append("  webgl.disabled: true\n")
        append("  gfx.downloadable_fonts.enabled: false\n")
        append("  media.eme.enabled: false\n")
    }
        }
        val cfg = File(app.filesDir, "gecko-config.yaml")
        cfg.writeText(yaml)
        val cb = ContentBlocking.Settings.Builder()
            .antiTracking(ContentBlocking.AntiTracking.STRICT)
            .enhancedTrackingProtectionLevel(ContentBlocking.EtpLevel.STRICT)
            .cookieBehavior(ContentBlocking.CookieBehavior.ACCEPT_FIRST_PARTY_AND_ISOLATE_OTHERS)
            .cookieBehaviorPrivateMode(ContentBlocking.CookieBehavior.ACCEPT_FIRST_PARTY_AND_ISOLATE_OTHERS)
            .strictSocialTrackingProtection(true)
            .cookiePurging(true)
            .queryParameterStrippingEnabled(true)
            .queryParameterStrippingPrivateBrowsingEnabled(true)
            .safeBrowsing(if (safeBrowsing) ContentBlocking.SafeBrowsing.DEFAULT else ContentBlocking.SafeBrowsing.NONE)
            .apply {
                // The key file is written by the build workflow from the SAFE_BROWSING_API_KEY secret.
                val key = try { app.assets.open("safebrowsing.key").bufferedReader().use { it.readText().trim() } } catch (_: Exception) { "" }
                if (key.isNotEmpty()) {
                    val v4 = "https://safebrowsing.googleapis.com/v4"
                    val v4Query = "?\$ct=application/x-protobuf&key=$key&\$httpMethod=POST"
                    val v5 = "https://safebrowsing.googleapis.com/v5"
                    safeBrowsingProviders(
                        ContentBlocking.SafeBrowsingProvider.from(ContentBlocking.GOOGLE_SAFE_BROWSING_PROVIDER)
                            .updateUrl("$v4/threatListUpdates:fetch$v4Query")
                            .getHashUrl("$v4/fullHashes:find$v4Query")
                            .build(),
                        ContentBlocking.SafeBrowsingProvider.from(ContentBlocking.GOOGLE_SAFE_BROWSING_V5_PROVIDER)
                            .updateUrl("$v5/hashLists:batchGet?key=$key")
                            .getHashUrl("$v5/hashes:search?key=$key")
                            .build(),
                    )
                }
            }
            .build()
        val b = GeckoRuntimeSettings.Builder()
            .contentBlocking(cb)
            .globalPrivacyControlEnabled(true)
            .aboutConfigEnabled(false)
            .remoteDebuggingEnabled(false)
            .consoleOutput(false)
            .loginAutofillEnabled(false)
            .allowInsecureConnections(GeckoRuntimeSettings.HTTPS_ONLY)
            .configFilePath(cfg.absolutePath)
        val mode = int("dohMode", 2)
        val idx = int("dohProvider", 0)
        var uri: String? = null
        if (idx in dohProviders.indices) {
            uri = dohProviders[idx]
        } else {
            val custom = str("dohCustom", "").trim()
            if (custom.startsWith("https://") && custom.length <= 200 && custom.none { it.isWhitespace() }) uri = custom
        }
        if (!tor && mode > 0 && uri != null) {
            b.trustedRecursiveResolverUri(uri)
            b.trustedRecursiveResolverMode(
                if (mode >= 2) GeckoRuntimeSettings.TRR_MODE_ONLY else GeckoRuntimeSettings.TRR_MODE_FIRST
            )
        }
        val rt = GeckoRuntime.create(app, b.build())
        runtime = rt
        return rt
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/IdentityDb.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/IdentityDb.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import org.json.JSONArray
import org.json.JSONObject
/** In-memory identity record. Temporary identities are never written to disk. */
class Identity(
    val id: String,
    var name: String,
    val temporary: Boolean,
    val contextId: String,
    var color: Int,
    var icon: String,
    var locked: Boolean,
    var autoLock: Boolean,
    var lockSeconds: Int,
    var keepHistory: Boolean,
    var closePolicy: String,
    var ttlMinutes: Int,
    var lastUsed: Long,
    val created: Long,
    val wrappedKey: ByteArray,
    var sortOrder: Int,
    var lockMethod: String = "none",
    var pinSalt: ByteArray? = null,
    var pinHash: ByteArray? = null,
    var pinFails: Int = 0,
    var pinNext: Long = 0L,
    var reauthOnSwitch: Boolean = false,
)
class TabRow(val id: String, val url: String, val title: String, val pinned: Boolean, val active: Boolean, val state: String = "")
/**
 * Application-managed data for permanent identities. Every table that belongs to an identity references
 * it with ON DELETE CASCADE, and everything sensitive (URLs, titles, origins) is AES-GCM encrypted with
 * that identity's own key, bound to the identity and column through the associated data.
 *
 * Room is not used on purpose: it needs an annotation-processor Gradle plugin, which cannot be
 * verified in this single-file build. The schema and constraints are the same ones Room would produce.
 */
class IdentityDb(ctx: Context, private val keys: KeyVault) :
    SQLiteOpenHelper(ctx.applicationContext, "ghostleaf_identities.db", null, 3) {
    override fun onConfigure(db: SQLiteDatabase) {
        db.setForeignKeyConstraintsEnabled(true)
    }
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """CREATE TABLE identities(
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                context_id TEXT NOT NULL UNIQUE,
                color INTEGER NOT NULL,
                icon TEXT NOT NULL,
                locked INTEGER NOT NULL DEFAULT 0,
                auto_lock INTEGER NOT NULL DEFAULT 1,
                lock_seconds INTEGER NOT NULL DEFAULT 300,
                keep_history INTEGER NOT NULL DEFAULT 1,
                last_used INTEGER NOT NULL,
                created INTEGER NOT NULL,
                wrapped_key BLOB NOT NULL,
                sort_order INTEGER NOT NULL DEFAULT 0,
                lock_method TEXT NOT NULL DEFAULT 'none',
                pin_salt BLOB, pin_hash BLOB,
                pin_fails INTEGER NOT NULL DEFAULT 0,
                pin_next INTEGER NOT NULL DEFAULT 0,
                reauth_on_switch INTEGER NOT NULL DEFAULT 0)"""
        )
        db.execSQL("CREATE TABLE used_contexts(context_id TEXT PRIMARY KEY NOT NULL)")
        db.execSQL("CREATE TABLE pending_wipe(context_id TEXT PRIMARY KEY NOT NULL)")
        db.execSQL(
            """CREATE TABLE identity_tabs(
                id TEXT PRIMARY KEY NOT NULL,
                identity_id TEXT NOT NULL REFERENCES identities(id) ON DELETE CASCADE,
                url BLOB NOT NULL, title BLOB NOT NULL, state BLOB NOT NULL,
                pinned INTEGER NOT NULL DEFAULT 0,
                position INTEGER NOT NULL,
                active INTEGER NOT NULL DEFAULT 0)"""
        )
        db.execSQL("CREATE INDEX idx_tabs_identity ON identity_tabs(identity_id, position)")
        db.execSQL(
            """CREATE TABLE identity_bookmarks(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                identity_id TEXT NOT NULL REFERENCES identities(id) ON DELETE CASCADE,
                url BLOB NOT NULL, title BLOB NOT NULL, created INTEGER NOT NULL, folder BLOB)"""
        )
        db.execSQL("CREATE INDEX idx_bookmarks_identity ON identity_bookmarks(identity_id, created)")
        db.execSQL("""CREATE TABLE identity_reading_list(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            identity_id TEXT NOT NULL REFERENCES identities(id) ON DELETE CASCADE,
            url BLOB NOT NULL, title BLOB NOT NULL, url_hash TEXT NOT NULL,
            saved INTEGER NOT NULL, UNIQUE(identity_id, url_hash))""")
        db.execSQL("CREATE INDEX idx_reading_identity ON identity_reading_list(identity_id, saved)")
        db.execSQL(
            """CREATE TABLE identity_history(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                identity_id TEXT NOT NULL REFERENCES identities(id) ON DELETE CASCADE,
                url BLOB NOT NULL, title BLOB NOT NULL, visited INTEGER NOT NULL)"""
        )
        db.execSQL("CREATE INDEX idx_history_identity ON identity_history(identity_id, visited)")
        db.execSQL(
            """CREATE TABLE identity_permissions(
                identity_id TEXT NOT NULL REFERENCES identities(id) ON DELETE CASCADE,
                origin_hash TEXT NOT NULL, origin BLOB NOT NULL, perm TEXT NOT NULL, value INTEGER NOT NULL,
                PRIMARY KEY(identity_id, origin_hash, perm))"""
        )
        db.execSQL(
            """CREATE TABLE security_events(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                ts INTEGER NOT NULL, kind TEXT NOT NULL, identity_id TEXT, detail TEXT NOT NULL)"""
        )
    }
    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 2) {
            db.execSQL("""CREATE TABLE identity_reading_list(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                identity_id TEXT NOT NULL REFERENCES identities(id) ON DELETE CASCADE,
                url BLOB NOT NULL, title BLOB NOT NULL, url_hash TEXT NOT NULL,
                saved INTEGER NOT NULL, UNIQUE(identity_id, url_hash))""")
            db.execSQL("CREATE INDEX idx_reading_identity ON identity_reading_list(identity_id, saved)")
        }
        if (oldVersion < 3) {
            db.execSQL("ALTER TABLE identity_bookmarks ADD COLUMN folder BLOB")
        }
    }
    private fun enc(i: Identity, col: String, s: String): ByteArray =
        keys.seal(keys.key(i.id, i.wrappedKey), "${i.id}:$col", s.toByteArray(Charsets.UTF_8))
    private fun dec(i: Identity, col: String, b: ByteArray): String =
        try {
            String(keys.open(keys.key(i.id, i.wrappedKey), "${i.id}:$col", b), Charsets.UTF_8)
        } catch (e: Exception) {
            ""
        }
    fun loadPermanent(): List<Identity> {
        val out = ArrayList<Identity>()
        readableDatabase.rawQuery(
            "SELECT id,name,context_id,color,icon,locked,auto_lock,lock_seconds,keep_history,last_used,created,wrapped_key,sort_order,lock_method,pin_salt,pin_hash,pin_fails,pin_next,reauth_on_switch " +
                "FROM identities ORDER BY sort_order, created",
            null
        ).use { c ->
            while (c.moveToNext()) {
                out.add(
                    Identity(
                        id = c.getString(0), name = c.getString(1), temporary = false, contextId = c.getString(2),
                        color = c.getInt(3), icon = c.getString(4), locked = c.getInt(5) == 1, autoLock = c.getInt(6) == 1,
                        lockSeconds = c.getInt(7), keepHistory = c.getInt(8) == 1, closePolicy = "manual", ttlMinutes = 0,
                        lastUsed = c.getLong(9), created = c.getLong(10), wrappedKey = c.getBlob(11), sortOrder = c.getInt(12),
                        lockMethod = c.getString(13), pinSalt = if (c.isNull(14)) null else c.getBlob(14),
                        pinHash = if (c.isNull(15)) null else c.getBlob(15), pinFails = c.getInt(16), pinNext = c.getLong(17),
                        reauthOnSwitch = c.getInt(18) == 1,
                    )
                )
            }
        }
        return out
    }
    fun contextUsed(contextId: String): Boolean =
        readableDatabase.rawQuery("SELECT 1 FROM used_contexts WHERE context_id=?", arrayOf(contextId)).use { it.moveToFirst() }
    fun insert(i: Identity) {
        val db = writableDatabase
        db.beginTransaction()
        try {
            db.insertOrThrow("used_contexts", null, ContentValues().apply { put("context_id", i.contextId) })
            db.insertOrThrow("identities", null, ContentValues().apply {
                put("id", i.id); put("name", i.name); put("context_id", i.contextId); put("color", i.color)
                put("icon", i.icon); put("locked", if (i.locked) 1 else 0); put("auto_lock", if (i.autoLock) 1 else 0)
                put("lock_seconds", i.lockSeconds); put("keep_history", if (i.keepHistory) 1 else 0)
                put("last_used", i.lastUsed); put("created", i.created); put("wrapped_key", i.wrappedKey)
                put("sort_order", i.sortOrder); put("lock_method", i.lockMethod)
                put("pin_salt", i.pinSalt); put("pin_hash", i.pinHash)
                put("pin_fails", i.pinFails); put("pin_next", i.pinNext); put("reauth_on_switch", if (i.reauthOnSwitch) 1 else 0)
            })
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }
    fun update(i: Identity) {
        writableDatabase.update("identities", ContentValues().apply {
            put("name", i.name); put("color", i.color); put("icon", i.icon)
            put("locked", if (i.locked) 1 else 0); put("auto_lock", if (i.autoLock) 1 else 0)
            put("lock_seconds", i.lockSeconds); put("keep_history", if (i.keepHistory) 1 else 0)
            put("last_used", i.lastUsed); put("sort_order", i.sortOrder); put("lock_method", i.lockMethod)
            put("reauth_on_switch", if (i.reauthOnSwitch) 1 else 0)
        }, "id=?", arrayOf(i.id))
    }
    fun updatePin(i: Identity) {
        writableDatabase.update("identities", ContentValues().apply {
            put("lock_method", i.lockMethod); put("pin_salt", i.pinSalt); put("pin_hash", i.pinHash)
            put("pin_fails", i.pinFails); put("pin_next", i.pinNext)
        }, "id=?", arrayOf(i.id))
    }
    /** Records a context id of a temporary identity so it can never be handed out again. */
    fun markContextUsed(contextId: String) {
        writableDatabase.insertWithOnConflict("used_contexts", null, ContentValues().apply { put("context_id", contextId) },
            SQLiteDatabase.CONFLICT_IGNORE)
    }
    fun addPendingWipe(contextId: String) {
        writableDatabase.insertWithOnConflict("pending_wipe", null, ContentValues().apply { put("context_id", contextId) },
            SQLiteDatabase.CONFLICT_IGNORE)
    }
    fun removePendingWipe(contextId: String) {
        writableDatabase.delete("pending_wipe", "context_id=?", arrayOf(contextId))
    }
    fun pendingWipes(): List<String> {
        val out = ArrayList<String>()
        readableDatabase.rawQuery("SELECT context_id FROM pending_wipe", null).use { c -> while (c.moveToNext()) out.add(c.getString(0)) }
        return out
    }
    /** Cascades through tabs, bookmarks, history and permissions, and drops the only copy of the data key. */
    fun delete(id: String) {
        writableDatabase.delete("identities", "id=?", arrayOf(id))
        keys.forget(id)
    }
    fun deleteAll() {
        writableDatabase.delete("identities", null, null)
        keys.forgetAll()
    }
    fun replaceTabs(i: Identity, rows: List<TabRow>) {
        val db = writableDatabase
        db.beginTransaction()
        try {
            db.delete("identity_tabs", "identity_id=?", arrayOf(i.id))
            rows.forEachIndexed { pos, r ->
                db.insertOrThrow("identity_tabs", null, ContentValues().apply {
                    put("id", r.id); put("identity_id", i.id)
                    put("url", enc(i, "tab.url", r.url)); put("title", enc(i, "tab.title", r.title))
                    put("state", enc(i, "tab.state", r.state))
                    put("pinned", if (r.pinned) 1 else 0); put("position", pos); put("active", if (r.active) 1 else 0)
                })
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }
    fun loadTabs(i: Identity): List<TabRow> {
        val out = ArrayList<TabRow>()
        readableDatabase.rawQuery(
            "SELECT id,url,title,pinned,active,state FROM identity_tabs WHERE identity_id=? ORDER BY position", arrayOf(i.id)
        ).use { c ->
            while (c.moveToNext()) {
                out.add(TabRow(c.getString(0), dec(i, "tab.url", c.getBlob(1)), dec(i, "tab.title", c.getBlob(2)), c.getInt(3) == 1, c.getInt(4) == 1,
                    dec(i, "tab.state", c.getBlob(5))))
            }
        }
        return out
    }
    fun addBookmark(i: Identity, url: String, title: String, folder: String = "") {
        writableDatabase.insertOrThrow("identity_bookmarks", null, ContentValues().apply {
            put("identity_id", i.id); put("url", enc(i, "bm.url", url)); put("title", enc(i, "bm.title", title))
            put("created", System.currentTimeMillis())
            if (folder.isNotBlank()) put("folder", enc(i, "bm.folder", folder.trim().take(60)))
        })
    }
    fun setBookmarkFolder(i: Identity, rowId: Long, folder: String) {
        val v = ContentValues()
        if (folder.isBlank()) v.putNull("folder") else v.put("folder", enc(i, "bm.folder", folder.trim().take(60)))
        writableDatabase.update("identity_bookmarks", v, "id=? AND identity_id=?", arrayOf(rowId.toString(), i.id))
    }
    fun listBookmarks(i: Identity): String {
        val arr = JSONArray()
        readableDatabase.rawQuery(
            "SELECT id,url,title,created,folder FROM identity_bookmarks WHERE identity_id=? ORDER BY created DESC", arrayOf(i.id)
        ).use { c ->
            while (c.moveToNext()) {
                val folderBlob = if (c.isNull(4)) null else c.getBlob(4)
                arr.put(JSONObject().put("id", c.getLong(0)).put("url", dec(i, "bm.url", c.getBlob(1)))
                    .put("title", dec(i, "bm.title", c.getBlob(2))).put("created", c.getLong(3))
                    .put("folder", if (folderBlob == null) "" else dec(i, "bm.folder", folderBlob)))
            }
        }
        return arr.toString()
    }
    fun removeBookmark(i: Identity, rowId: Long) {
        writableDatabase.delete("identity_bookmarks", "id=? AND identity_id=?", arrayOf(rowId.toString(), i.id))
    }
    fun addReadingItem(i: Identity, url: String, title: String) {
        val k = keys.key(i.id, i.wrappedKey)
        val hash = keys.hmacHex(k, url)
        writableDatabase.insertWithOnConflict("identity_reading_list", null, ContentValues().apply {
            put("identity_id", i.id)
            put("url", enc(i, "read.url", url))
            put("title", enc(i, "read.title", title))
            put("url_hash", hash)
            put("saved", System.currentTimeMillis())
        }, SQLiteDatabase.CONFLICT_IGNORE)
    }
    fun listReadingItems(i: Identity): String {
        val arr = JSONArray()
        readableDatabase.rawQuery(
            "SELECT id,url,title,saved FROM identity_reading_list WHERE identity_id=? ORDER BY saved DESC", arrayOf(i.id)
        ).use { c ->
            while (c.moveToNext()) {
                arr.put(JSONObject().put("id", c.getLong(0))
                    .put("url", dec(i, "read.url", c.getBlob(1)))
                    .put("title", dec(i, "read.title", c.getBlob(2)))
                    .put("saved", c.getLong(3)))
            }
        }
        return arr.toString()
    }
    fun removeReadingItem(i: Identity, rowId: Long) {
        writableDatabase.delete("identity_reading_list", "id=? AND identity_id=?", arrayOf(rowId.toString(), i.id))
    }
    fun addHistory(i: Identity, url: String): Long {
        val db = writableDatabase
        val row = db.insertOrThrow("identity_history", null, ContentValues().apply {
            put("identity_id", i.id); put("url", enc(i, "h.url", url)); put("title", enc(i, "h.title", ""))
            put("visited", System.currentTimeMillis())
        })
        db.execSQL(
            "DELETE FROM identity_history WHERE identity_id=? AND id NOT IN " +
                "(SELECT id FROM identity_history WHERE identity_id=? ORDER BY id DESC LIMIT 500)",
            arrayOf(i.id, i.id)
        )
        return row
    }
    fun setHistoryTitle(i: Identity, rowId: Long, title: String) {
        writableDatabase.update("identity_history", ContentValues().apply { put("title", enc(i, "h.title", title)) },
            "id=? AND identity_id=?", arrayOf(rowId.toString(), i.id))
    }
    fun listHistory(i: Identity, limit: Int): String {
        val arr = JSONArray()
        readableDatabase.rawQuery(
            "SELECT id,url,title,visited FROM identity_history WHERE identity_id=? ORDER BY id DESC LIMIT ?",
            arrayOf(i.id, limit.toString())
        ).use { c ->
            while (c.moveToNext()) {
                arr.put(JSONObject().put("id", c.getLong(0)).put("url", dec(i, "h.url", c.getBlob(1)))
                    .put("title", dec(i, "h.title", c.getBlob(2))).put("visited", c.getLong(3)))
            }
        }
        return arr.toString()
    }
    fun clearHistory(i: Identity) {
        writableDatabase.delete("identity_history", "identity_id=?", arrayOf(i.id))
    }
    fun clearPermissions(i: Identity) {
        writableDatabase.delete("identity_permissions", "identity_id=?", arrayOf(i.id))
    }
    fun clearHistorySince(i: Identity, sinceMillis: Long) {
        writableDatabase.delete("identity_history", "identity_id=? AND visited>=?", arrayOf(i.id, sinceMillis.toString()))
    }
    fun getPermission(i: Identity, origin: String, perm: String): Int? {
        val h = keys.hmacHex(keys.key(i.id, i.wrappedKey), origin)
        return readableDatabase.rawQuery(
            "SELECT value FROM identity_permissions WHERE identity_id=? AND origin_hash=? AND perm=?", arrayOf(i.id, h, perm)
        ).use { c -> if (c.moveToFirst()) c.getInt(0) else null }
    }
    fun setPermission(i: Identity, origin: String, perm: String, value: Int) {
        val k = keys.key(i.id, i.wrappedKey)
        writableDatabase.insertWithOnConflict("identity_permissions", null, ContentValues().apply {
            put("identity_id", i.id); put("origin_hash", keys.hmacHex(k, origin))
            put("origin", keys.seal(k, "${i.id}:perm.origin", origin.toByteArray(Charsets.UTF_8)))
            put("perm", perm); put("value", value)
        }, SQLiteDatabase.CONFLICT_REPLACE)
    }
    fun listPermissions(i: Identity): String {
        val arr = JSONArray()
        readableDatabase.rawQuery(
            "SELECT origin_hash,origin,perm,value FROM identity_permissions WHERE identity_id=?", arrayOf(i.id)
        ).use { c ->
            while (c.moveToNext()) {
                arr.put(JSONObject().put("key", c.getString(0)).put("origin", dec(i, "perm.origin", c.getBlob(1)))
                    .put("perm", c.getString(2)).put("value", c.getInt(3)))
            }
        }
        return arr.toString()
    }
    fun removePermission(i: Identity, originHash: String, perm: String) {
        writableDatabase.delete("identity_permissions", "identity_id=? AND origin_hash=? AND perm=?", arrayOf(i.id, originHash, perm))
    }
    fun logEvent(kind: String, identityId: String?, detail: String) {
        try {
            val db = writableDatabase
            db.insert("security_events", null, ContentValues().apply {
                put("ts", System.currentTimeMillis()); put("kind", kind); put("identity_id", identityId); put("detail", detail)
            })
            db.execSQL("DELETE FROM security_events WHERE id NOT IN (SELECT id FROM security_events ORDER BY id DESC LIMIT 200)")
        } catch (e: Exception) {
        }
    }
    fun listEvents(limit: Int): String {
        val arr = JSONArray()
        readableDatabase.rawQuery(
            "SELECT ts,kind,identity_id,detail FROM security_events ORDER BY id DESC LIMIT ?", arrayOf(limit.toString())
        ).use { c ->
            while (c.moveToNext()) {
                arr.put(JSONObject().put("ts", c.getLong(0)).put("kind", c.getString(1))
                    .put("identity", c.getString(2) ?: "").put("detail", c.getString(3)))
            }
        }
        return arr.toString()
    }
    fun clearEvents() {
        writableDatabase.delete("security_events", null, null)
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/IdentityManager.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/IdentityManager.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
/**
 * Owns every identity: permanent ones (persisted, encrypted) and temporary ones (memory only).
 * An identity is an independent browser environment: its own Gecko storage context, its own data key,
 * its own tabs, bookmarks, history, permissions and lock.
 */
class IdentityManager(private val ctx: Context, val db: IdentityDb, val keys: KeyVault) {
    private val map = LinkedHashMap<String, Identity>()
    private val unlocked = HashSet<String>()
    private val touched = HashMap<String, Long>()
    private val rnd = SecureRandom()
    /** Set by the tab manager: closes every live session of an identity. */
    var closeSessions: (String) -> Unit = {}
    var onLocked: (String) -> Unit = {}
    var onRemoved: (String) -> Unit = {}
    companion object {
        const val MAX_IDENTITIES = 24
        const val MAX_TEMPORARY = 8
        val POLICIES = setOf("manual", "lastTab", "appExit", "inactivity", "oneTime")
        val METHODS = setOf("none", "biometric", "device", "pin")
    }
    @Synchronized
    fun load() {
        map.clear()
        for (i in db.loadPermanent()) map[i.id] = i
        if (map.isEmpty()) {
            val d = build("Personal", false, 0x10B981, "person", "manual", 0)
            db.insert(d)
            map[d.id] = d
        }
    }
    /**
     * Re-issues storage cleanup for every context whose deletion was requested.
     * GeckoView's clearDataForSessionContext API returns Unit, not a completion
     * result. Therefore a successful call only means the request was submitted;
     * it does NOT prove that disk cleanup has completed. Keep the durable markers
     * and retry on each runtime start instead of deleting them on a timer.
     */
    fun finishPendingWipes() {
        val rt = GeckoHost.get(ctx)
        for (contextId in db.pendingWipes()) {
            try {
                rt.storageController.clearDataForSessionContext(contextId)
            } catch (e: Exception) {
            }
        }
    }
    private fun newContextId(): String {
        while (true) {
            val b = ByteArray(16)
            rnd.nextBytes(b)
            val c = "gl_" + b.joinToString("") { "%02x".format(it) }
            if (!db.contextUsed(c)) return c
        }
    }
    private fun build(name: String, temporary: Boolean, color: Int, icon: String, policy: String, ttl: Int): Identity {
        val id = java.util.UUID.randomUUID().toString()
        val now = System.currentTimeMillis()
        return Identity(
            id = id, name = name, temporary = temporary, contextId = newContextId(), color = color, icon = icon,
            locked = false, autoLock = true, lockSeconds = 300, keepHistory = !temporary, closePolicy = policy,
            ttlMinutes = ttl, lastUsed = now, created = now, wrappedKey = keys.newWrappedKey(id), sortOrder = map.size,
        )
    }
    @Synchronized
    fun all(): List<Identity> = map.values.toList()
    @Synchronized
    fun find(id: String): Identity? = map[id]
    @Synchronized
    fun get(id: String): Identity = map[id] ?: throw NativeError("NO_IDENTITY", "Unknown identity")
    /** The one gate for everything that touches an identity's data: it must exist and be unlocked. */
    @Synchronized
    fun open(id: String): Identity {
        val i = get(id)
        if (isLocked(id)) throw NativeError("LOCKED", "This identity is locked")
        return i
    }
    @Synchronized
    fun isLocked(id: String): Boolean {
        val i = map[id] ?: return false
        return i.locked && !unlocked.contains(id)
    }
    @Synchronized
    fun touch(id: String) {
        touched[id] = System.currentTimeMillis()
        map[id]?.lastUsed = System.currentTimeMillis()
    }
    @Synchronized
    fun create(name: String, temporary: Boolean, color: Int, icon: String, policy: String, ttlMinutes: Int): Identity {
        val n = name.trim().take(40)
        if (n.isEmpty()) throw NativeError("BAD_NAME", "Give the identity a name")
        if (map.size >= MAX_IDENTITIES) throw NativeError("LIMIT", "Too many identities")
        if (temporary && map.values.count { it.temporary } >= MAX_TEMPORARY) throw NativeError("LIMIT", "Too many temporary identities")
        if (map.values.any { it.name.equals(n, true) && !it.temporary && !temporary }) throw NativeError("DUPLICATE", "That name is already used")
        val p = if (policy in POLICIES) policy else "manual"
        val ttl = if (p == "inactivity") ttlMinutes.coerceIn(1, 24 * 60).let { if (ttlMinutes <= 0) 30 else it } else 0
        val i = build(n, temporary, color, icon.take(16), p, ttl)
        if (temporary) {
            db.markContextUsed(i.contextId)
            db.addPendingWipe(i.contextId)
        } else {
            db.insert(i)
        }
        map[i.id] = i
        db.logEvent("identity_created", i.id, if (temporary) "temporary" else "permanent")
        return i
    }
    @Synchronized
    fun update(id: String, name: String?, color: Int?, icon: String?, keepHistory: Boolean?, policy: String?, ttlMinutes: Int?) {
        val i = open(id)
        if (name != null) {
            val n = name.trim().take(40)
            if (n.isEmpty()) throw NativeError("BAD_NAME", "Give the identity a name")
            i.name = n
        }
        if (color != null) i.color = color
        if (icon != null) i.icon = icon.take(16)
        if (keepHistory != null && !i.temporary) i.keepHistory = keepHistory
        if (i.temporary) {
            if (policy != null && policy in POLICIES) i.closePolicy = policy
            if (ttlMinutes != null && ttlMinutes > 0) i.ttlMinutes = ttlMinutes.coerceIn(1, 24 * 60)
        }
        if (!i.temporary) db.update(i)
    }
    /**
     * Deletes an identity and every trace of it. Permanent identities need their exact name typed:
     * nothing that holds a user's accounts is ever removed by a single stray tap.
     */
    fun delete(id: String, confirm: String?) {
        val i: Identity
        synchronized(this) {
            i = get(id)
            if (!i.temporary) {
                if (confirm == null || confirm.trim() != i.name) throw NativeError("CONFIRM", "Type the identity name to confirm")
                if (map.values.count { !it.temporary } <= 1) throw NativeError("LAST", "The last permanent identity cannot be deleted")
                if (isLocked(id)) throw NativeError("LOCKED", "Unlock this identity first")
            }
        }
        destroy(i, "deleted")
    }
    /**
     * Closes sessions, queues Gecko storage cleanup, removes identity rows and
     * forgets the in-memory data key. The context marker is retained because
     * GeckoView exposes no completion callback for clearDataForSessionContext.
     */
    fun destroy(i: Identity, why: String, dbOffMain: Boolean = false) {
        closeSessions(i.id)
        db.addPendingWipe(i.contextId)
        try {
            GeckoHost.peek()?.storageController?.clearDataForSessionContext(i.contextId)
        } catch (e: Exception) {
        }
        synchronized(this) {
            map.remove(i.id)
            unlocked.remove(i.id)
            touched.remove(i.id)
        }
        val finish = {
            if (i.temporary) {
                keys.forget(i.id)
            } else {
                db.delete(i.id)
            }
            db.logEvent("identity_removed", null, why + (if (i.temporary) " (temporary)" else ""))
        }
        if (dbOffMain) Io.run(finish) else finish()
        onRemoved(i.id)
        EventHub.emit("identityRemoved", mapOf("identityId" to i.id, "reason" to why))
    }
    /** Stored form: version byte 2 followed by the Keystore HMAC of the PBKDF2 result. */
    private fun sealPin(pin: String, salt: ByteArray): ByteArray = byteArrayOf(2) + keys.pepper(hashPin(pin, salt))
    private fun hashPin(pin: String, salt: ByteArray, rounds: Int = 600_000): ByteArray {
        val spec = PBEKeySpec(pin.toCharArray(), salt, rounds, 256)
        return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).encoded
    }
    fun setLock(id: String, method: String, pin: String?, autoLock: Boolean, lockSeconds: Int, reauth: Boolean) {
        val i = open(id)
        if (method !in METHODS) throw NativeError("BAD_METHOD", "Unknown lock method")
        if (method == "biometric" && !BiometricLock.biometricAvailable(ctx)) throw NativeError("NO_BIOMETRIC", "No fingerprint or face is enrolled on this device")
        if (method == "device" && !BiometricLock.credentialAvailable(ctx)) throw NativeError("NO_CREDENTIAL", "Set a screen lock on this device first")
        if (method == "pin") {
            val p = pin ?: ""
            if (p.length < 6 || p.length > 32) throw NativeError("BAD_PIN", "Use 6 to 32 characters")
            val salt = ByteArray(16)
            rnd.nextBytes(salt)
            i.pinSalt = salt
            i.pinHash = sealPin(p, salt)
            i.pinFails = 0
            i.pinNext = 0
        } else {
            i.pinSalt = null
            i.pinHash = null
        }
        synchronized(this) {
            i.lockMethod = method
            i.locked = method != "none"
            i.autoLock = autoLock
            i.lockSeconds = lockSeconds.coerceIn(0, 24 * 3600)
            i.reauthOnSwitch = reauth
            if (i.locked) unlocked.add(id) else unlocked.remove(id)
        }
        if (!i.temporary) {
            db.update(i)
            db.updatePin(i)
        }
        db.logEvent("lock_changed", id, method)
    }
    @Synchronized
    fun lock(id: String) {
        val i = map[id] ?: return
        if (!i.locked) return
        unlocked.remove(id)
        onLocked(id)
        EventHub.emit("identityLocked", mapOf("identityId" to id))
        db.logEvent("locked", id, "")
    }
    @Synchronized
    fun lockAll() {
        for (i in map.values.toList()) {
            if (i.temporary) continue
            if (i.lockMethod == "none") {
                // Without a screen lock a "device" lock could never be opened again.
                if (!BiometricLock.credentialAvailable(ctx)) continue
                i.lockMethod = "device"
                i.autoLock = true
                i.lockSeconds = 0
            }
            i.locked = true
            db.update(i)
            db.updatePin(i)
            lock(i.id)
        }
    }
    /** Checks a PIN with exponential lockout after five wrong attempts. Returns normally only on success. */
    fun verifyPin(id: String, pin: String) {
        val i = get(id)
        if (i.lockMethod != "pin") throw NativeError("BAD_METHOD", "This identity does not use a PIN")
        val now = System.currentTimeMillis()
        if (now < i.pinNext) throw NativeError("LOCKOUT", "Too many attempts. Try again in ${(i.pinNext - now) / 1000 + 1}s")
        val salt = i.pinSalt
        val want = i.pinHash
        var ok = false
    if (salt != null && want != null) {
        if (want.size == 33) {
            ok = MessageDigest.isEqual(sealPin(pin, salt), want)
        } else if (MessageDigest.isEqual(hashPin(pin, salt), want) || MessageDigest.isEqual(hashPin(pin, salt, 150_000), want)) {
            i.pinHash = sealPin(pin, salt)
            ok = true
        }
    }
        if (ok) {
            i.pinFails = 0
            i.pinNext = 0
            if (!i.temporary) db.updatePin(i)
            markUnlocked(id)
            return
        }
        i.pinFails += 1
        if (i.pinFails >= 5) {
            val wait = (30_000L shl (i.pinFails - 5).coerceAtMost(7)).coerceAtMost(3_600_000L)
            i.pinNext = now + wait
        }
        if (!i.temporary) db.updatePin(i)
        db.logEvent("unlock_failed", id, "pin")
        throw NativeError("WRONG_PIN", "Wrong PIN")
    }
    @Synchronized
    fun markUnlocked(id: String) {
        unlocked.add(id)
        touch(id)
        EventHub.emit("identityUnlocked", mapOf("identityId" to id))
        db.logEvent("unlocked", id, "")
    }
    /** Called when the app returns to the foreground and on a timer. */
    @Synchronized
    fun sweep(foregroundId: String?) {
        val now = System.currentTimeMillis()
        for (i in map.values.toList()) {
            if (i.locked && i.autoLock && unlocked.contains(i.id)) {
                val last = touched[i.id] ?: i.lastUsed
                if (now - last >= i.lockSeconds * 1000L) lock(i.id)
            }
        }
        for (i in map.values.toList()) {
            if (i.temporary && i.closePolicy == "inactivity") {
                val last = touched[i.id] ?: i.lastUsed
                if (now - last >= i.ttlMinutes * 60_000L) Io.ui { destroy(i, "inactivity", true) }
            }
        }
    }
    @Synchronized
    fun appBackgrounded() {
        for (i in map.values.toList()) {
            if (i.locked && i.autoLock && i.lockSeconds == 0) lock(i.id)
            if (i.temporary && i.closePolicy == "oneTime") Io.ui { destroy(i, "one-time identity left in the background", true) }
        }
    }
    fun destroyTemporary(onlyPolicy: String?, why: String) {
        for (i in all()) {
            if (i.temporary && (onlyPolicy == null || i.closePolicy == onlyPolicy)) destroy(i, why)
        }
    }
    fun toMap(i: Identity, tabCount: Int): Map<String, Any?> = mapOf(
        "id" to i.id, "name" to i.name, "temporary" to i.temporary, "color" to i.color, "icon" to i.icon,
        "locked" to i.locked, "isLocked" to isLocked(i.id), "lockMethod" to i.lockMethod, "autoLock" to i.autoLock,
        "lockSeconds" to i.lockSeconds, "keepHistory" to i.keepHistory, "closePolicy" to i.closePolicy,
        "ttlMinutes" to i.ttlMinutes, "lastUsed" to i.lastUsed, "created" to i.created, "reauthOnSwitch" to i.reauthOnSwitch,
        "tabCount" to tabCount, "fingerprint" to i.contextId.takeLast(6),
        "pinWaitMs" to (i.pinNext - System.currentTimeMillis()).coerceAtLeast(0L),
    )
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/IntegrityChecker.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/IntegrityChecker.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.os.Build
import android.os.Debug
import java.io.File
import java.net.InetSocketAddress
import java.net.Socket
import java.security.MessageDigest
/**
 * Best-effort tamper signals. None of these is a guarantee (a determined attacker on a rooted device can
 * hide from all of them); they raise the bar and let the app warn or, in strict mode, refuse to run.
 * Call from a background thread: the Frida probe opens a loopback socket.
 */
object IntegrityChecker {
    private val suPaths = listOf(
        "/system/bin/su", "/system/xbin/su", "/sbin/su", "/system/su", "/su/bin/su",
        "/data/local/xbin/su", "/data/local/bin/su", "/system/sd/xbin/su",
        "/system/app/Superuser.apk", "/system/app/SuperSU.apk", "/sbin/.magisk", "/data/adb/magisk",
    )
    private val hookMarkers = listOf("frida", "gum-js-loop", "linjector", "xposed", "lsposed", "substrate", "libriru")
    fun run(ctx: Context, expectedCert: String): Map<String, Any?> {
        val findings = ArrayList<String>()
        val rooted = suPaths.any { File(it).exists() } || (Build.TAGS?.contains("test-keys") == true)
        if (rooted) findings.add("Device appears to be rooted or running a test build")
        val hooked = detectHooks()
        if (hooked) findings.add("Hooking framework detected (Frida / Xposed / Substrate)")
        val debugger = Debug.isDebuggerConnected() || Debug.waitingForDebugger()
        if (debugger) findings.add("Debugger attached")
        val debuggable = (ctx.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (debuggable) findings.add("App was built as debuggable")
        val sha = signerSha256(ctx)
        val expected = expectedCert.replace(":", "").trim()
        val certOk: Boolean? = if (expected.isEmpty()) null else sha.equals(expected, ignoreCase = true)
        if (certOk == false) findings.add("Signing certificate does not match the official release (re-signed or modified APK)")
        return mapOf(
            "root" to rooted,
            "hooks" to hooked,
            "debugger" to debugger,
            "debuggable" to debuggable,
            "cert" to sha,
            "certOk" to certOk,
            "findings" to findings,
        )
    }
    private fun detectHooks(): Boolean {
        try {
            File("/proc/self/maps").useLines { lines ->
                if (lines.any { l -> val s = l.lowercase(); hookMarkers.any { m -> s.contains(m) } }) return true
            }
        } catch (e: Exception) {
        }
        try {
            Class.forName("de.robv.android.xposed.XposedBridge")
            return true
        } catch (e: Throwable) {
        }
        try {
            Socket().use { it.connect(InetSocketAddress("127.0.0.1", 27042), 150) }
            return true // frida-server default port is open
        } catch (e: Exception) {
        }
        return false
    }
    @Suppress("DEPRECATION")
    private fun signerSha256(ctx: Context): String {
        return try {
            val pm = ctx.packageManager
            val sig: Signature? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val si = pm.getPackageInfo(ctx.packageName, PackageManager.GET_SIGNING_CERTIFICATES).signingInfo
                when {
                    si == null -> null
                    si.hasMultipleSigners() -> si.apkContentsSigners.firstOrNull()
                    else -> si.signingCertificateHistory.lastOrNull()
                }
            } else {
                pm.getPackageInfo(ctx.packageName, PackageManager.GET_SIGNATURES).signatures?.firstOrNull()
            }
            if (sig == null) "" else MessageDigest.getInstance("SHA-256").digest(sig.toByteArray()).joinToString("") { "%02x".format(it) }
        } catch (e: Exception) {
            ""
        }
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/KeyVault.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/KeyVault.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.IOException
import java.security.KeyStore
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.Mac
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec
/**
 * Keystore-backed master key. It wraps one random AES-256 data key per identity, so deleting an identity
 * row destroys the only copy of the key that protects that identity's bookmarks, history and tab list.
 */
class KeyVault {
    companion object {
        private const val ALIAS = "ghostleaf_identity_master_v1"
        private const val TAG_BITS = 128
    }
    private val rng = SecureRandom()
    private val cache = HashMap<String, SecretKeySpec>()
    private fun master(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                return generate(true)
            } catch (e: Exception) {
            }
        }
        return generate(false)
    }
    private fun generate(strongBox: Boolean): SecretKey {
        val b = KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) b.setIsStrongBoxBacked(true)
        val g = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        g.init(b.build())
        return g.generateKey()
    }
    /** Creates a fresh data key and returns it wrapped (encrypted) by the master key. */
    fun newWrappedKey(identityId: String): ByteArray {
        val raw = ByteArray(32)
        rng.nextBytes(raw)
        try {
            val c = Cipher.getInstance("AES/GCM/NoPadding")
            c.init(Cipher.ENCRYPT_MODE, master())
            c.updateAAD("idkey:$identityId".toByteArray(Charsets.UTF_8))
            val ct = c.doFinal(raw)
            return c.iv + ct
        } finally {
            raw.fill(0)
        }
    }
    @Synchronized
    fun key(identityId: String, wrapped: ByteArray): SecretKeySpec {
        cache[identityId]?.let { return it }
        if (wrapped.size < 12 + 16) throw IOException("corrupt key")
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.DECRYPT_MODE, master(), GCMParameterSpec(TAG_BITS, wrapped.copyOfRange(0, 12)))
        c.updateAAD("idkey:$identityId".toByteArray(Charsets.UTF_8))
        val raw = c.doFinal(wrapped.copyOfRange(12, wrapped.size))
        val k = SecretKeySpec(raw, "AES")
        raw.fill(0)
        cache[identityId] = k
        return k
    }
    @Synchronized
    fun forget(identityId: String) {
        cache.remove(identityId)
    }
    @Synchronized
    fun forgetAll() {
        cache.clear()
    }
    fun seal(key: SecretKeySpec, aad: String, plain: ByteArray): ByteArray {
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE, key)
        c.updateAAD(aad.toByteArray(Charsets.UTF_8))
        val ct = c.doFinal(plain)
        return c.iv + ct
    }
    fun open(key: SecretKeySpec, aad: String, blob: ByteArray): ByteArray {
        if (blob.size < 12 + 16) throw IOException("corrupt blob")
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(TAG_BITS, blob.copyOfRange(0, 12)))
        c.updateAAD(aad.toByteArray(Charsets.UTF_8))
        return c.doFinal(blob.copyOfRange(12, blob.size))
    }
    /** Deterministic keyed hash, used to look up a record without storing its plain text. */
    fun hmacHex(key: SecretKeySpec, text: String): String {
        val dk = MessageDigest.getInstance("SHA-256").digest("hmac".toByteArray(Charsets.UTF_8) + key.encoded)
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(dk, "HmacSHA256"))
        return mac.doFinal(text.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }
    }
    /** HMAC with a key that never leaves the Android Keystore, so a copied database cannot be brute-forced elsewhere. */
    @Synchronized
    fun pepper(data: ByteArray): ByteArray {
        val alias = "ghostleaf_pin_pepper_v1"
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        val k = (ks.getKey(alias, null) as? SecretKey) ?: KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_HMAC_SHA256, "AndroidKeyStore").run {
            init(KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN).build())
            generateKey()
        }
        return Mac.getInstance("HmacSHA256").run { init(k); doFinal(data) }
    }
    /** Destroys the master key: every wrapped identity key becomes permanently unreadable. */
    fun destroyMaster() {
        forgetAll()
        try {
            val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
            if (ks.containsAlias(ALIAS)) ks.deleteEntry(ALIAS)
        } catch (e: Exception) {
        }
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/MainActivity.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/MainActivity.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.util.Log
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors
/**
 * Native URL safety policy. Keep this in Kotlin so GeckoView navigation is protected
 * even if Flutter UI checks are bypassed or unavailable.
 */
internal object GhostleafNetworkPolicy {
    private val brands = setOf(
        "paypal", "google", "facebook", "instagram", "whatsapp", "amazon", "apple", "microsoft",
        "netflix", "binance", "coinbase", "metamask", "hdfcbank", "icicibank", "onlinesbi",
        "axisbank", "kotak", "paytm", "phonepe", "flipkart", "linkedin", "outlook", "telegram",
        "chase", "wellsfargo", "bankofamerica", "citibank", "github", "yahoo", "icloud", "adobe",
        "ebay", "spotify", "youtube"
    )
    private val riskyTlds = setOf(
        "zip", "mov", "xyz", "top", "tk", "ml", "ga", "cf", "gq", "click", "link", "support",
        "loan", "download", "stream", "win", "bid", "cam", "icu", "buzz", "monster"
    )
    private val lureWords = listOf(
        "login", "signin", "verify", "secure", "account", "update", "wallet", "bank", "support",
        "billing", "confirm", "recover", "unlock", "refund", "claim", "reward", "kyc"
    )
    private fun parseLegacyIpv4(host: String): Long? {
        if (!host.matches(Regex("(?i)^(?:0x[0-9a-f]+|0[0-7]*|[0-9]+)(?:\\.(?:0x[0-9a-f]+|0[0-7]*|[0-9]+)){0,3}$"))) return null
        val parts = host.split(".")
        if (parts.size !in 1..4) return null
        fun number(part: String): Long? = try {
            when {
                part.startsWith("0x", true) -> part.substring(2).toLong(16)
                part.length > 1 && part.startsWith("0") -> part.substring(1).ifEmpty { "0" }.toLong(8)
                else -> part.toLong(10)
            }
        } catch (_: Exception) { null }
        val values = parts.map { number(it) ?: return null }
        if (values.dropLast(1).any { it !in 0..255 }) return null
        val finalBits = 8 * (5 - parts.size)
        val finalMax = (1L shl finalBits) - 1L
        if (values.last() !in 0..finalMax) return null
        var out = 0L
        for (v in values.dropLast(1)) out = (out shl 8) or v
        return (out shl finalBits) or values.last()
    }
    private fun privateV4(ip: Long): Boolean {
        val a = ((ip ushr 24) and 255).toInt()
        val b = ((ip ushr 16) and 255).toInt()
        val c = ((ip ushr 8) and 255).toInt()
        return a == 0 || a == 10 || a == 127 || a >= 224 ||
            (a == 100 && b in 64..127) || (a == 169 && b == 254) ||
            (a == 172 && b in 16..31) || (a == 192 && b == 168) ||
            (a == 192 && b == 0 && c == 0) || (a == 192 && b == 0 && c == 2) ||
            (a == 198 && b in 18..19) || (a == 198 && b == 51 && c == 100) ||
            (a == 203 && b == 0 && c == 113)
    }
    fun isPrivateHost(rawHost: String): Boolean {
        val h = rawHost.lowercase().trim().trim('[', ']').trimEnd('.')
        if (h.isEmpty() || h == "localhost" || h.endsWith(".localhost") || h.endsWith(".local") ||
            h.endsWith(".internal") || h.endsWith(".lan") || h.endsWith(".home.arpa") ||
            h.endsWith(".intranet")) return true
        if (!h.contains(':')) {
            val numeric = parseLegacyIpv4(h)
            if (numeric != null) return privateV4(numeric)
            if (h.matches(Regex("^[0-9.]+$")) || h.startsWith("0x")) return true
            return false
        }
        val bytes = try { java.net.InetAddress.getByName(h).address } catch (_: Exception) { return true }
        if (bytes.size != 16) return true
        val ip = try { java.net.InetAddress.getByAddress(bytes) } catch (_: Exception) { return true }
        if (ip.isAnyLocalAddress || ip.isLoopbackAddress || ip.isLinkLocalAddress ||
            ip.isSiteLocalAddress || ip.isMulticastAddress) return true
        if (bytes.take(10).all { it == 0.toByte() } && bytes[10] == 0xff.toByte() && bytes[11] == 0xff.toByte()) {
            val v4 = bytes.takeLast(4).fold(0L) { acc, byte -> (acc shl 8) or (byte.toInt() and 255).toLong() }
            return privateV4(v4)
        }
        val nat64WellKnown = bytes[0] == 0x00.toByte() && bytes[1] == 0x64.toByte() &&
            bytes[2] == 0xff.toByte() && bytes[3] == 0x9b.toByte()
        val nat64Local = bytes[0] == 0x00.toByte() && bytes[1] == 0x64.toByte() &&
            bytes[2] == 0xff.toByte() && bytes[3] == 0x9b.toByte() && bytes[4] == 0x00.toByte() &&
            bytes[5] == 0x01.toByte()
        if (nat64WellKnown || nat64Local) {
            val v4 = bytes.takeLast(4).fold(0L) { acc, byte -> (acc shl 8) or (byte.toInt() and 255).toLong() }
            return privateV4(v4) || nat64Local
        }
        val first = bytes[0].toInt() and 255
        return (first and 0xfe) == 0xfc || first == 0xff
    }
    fun phishingReasons(rawHost: String): List<String> {
        val host = try { java.net.IDN.toASCII(rawHost.lowercase(), java.net.IDN.USE_STD3_ASCII_RULES) }
            catch (_: Exception) { rawHost.lowercase() }
        val labels = host.split('.').filter { it.isNotBlank() }
        if (labels.isEmpty()) return emptyList()
        val baseLabel = labels[(labels.size - 2).coerceAtLeast(0)]
        val tld = labels.last()
        val reasons = mutableListOf<String>()
        if (labels.any { it.startsWith("xn--") }) reasons.add("The address contains an internationalised domain label that may imitate another site.")
        fun normalizeLookalike(value: String) = value.replace("0", "o").replace("1", "l")
            .replace("3", "e").replace("5", "s").replace("rn", "m").replace("vv", "w")
        val normalized = normalizeLookalike(baseLabel.replace("-", ""))
        val exactBrand = brands.firstOrNull { it == baseLabel }
        if (exactBrand != null && tld in riskyTlds) {
            reasons.add("The domain uses a well-known brand name with an unusual top-level domain.")
        } else {
            val lookalike = brands.firstOrNull { brand ->
                (normalized == brand && baseLabel != brand && baseLabel.length >= 5) ||
                    baseLabel.split("-").any { token -> token != brand && normalizeLookalike(token) == brand }
            }
            if (lookalike != null) reasons.add("The domain spelling resembles the known brand $lookalike.")
            val likelyOfficialBrandDomain = brands.any { baseLabel == it } && tld in setOf("com", "in", "org", "net")
            if (!likelyOfficialBrandDomain && brands.any { host.contains(it) } && lureWords.any { host.contains(it) }) {
                reasons.add("The address combines a brand name with account or verification wording.")
            }
        }
        return reasons.distinct()
    }
}
class MainActivity : FlutterFragmentActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private lateinit var vault: VaultManager
    private var core: Core? = null
    private var pendingExportId: String? = null
    private fun backupKey(password: String, salt: ByteArray): javax.crypto.spec.SecretKeySpec {
        val spec = javax.crypto.spec.PBEKeySpec(password.toCharArray(), salt, 310_000, 256)
        val raw = javax.crypto.SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).encoded
        return javax.crypto.spec.SecretKeySpec(raw, "AES")
    }
    private fun backupSeal(text: String, password: String): String {
        if (password.length < 8) throw IllegalArgumentException("Use a password of at least 8 characters")
        val rnd = java.security.SecureRandom()
        val salt = ByteArray(16).also { rnd.nextBytes(it) }
        val iv = ByteArray(12).also { rnd.nextBytes(it) }
        val c = javax.crypto.Cipher.getInstance("AES/GCM/NoPadding")
        c.init(javax.crypto.Cipher.ENCRYPT_MODE, backupKey(password, salt), javax.crypto.spec.GCMParameterSpec(128, iv))
        c.updateAAD("GLBK1".toByteArray())
        val ct = c.doFinal(text.toByteArray(Charsets.UTF_8))
        return "GLBK1:" + android.util.Base64.encodeToString(salt + iv + ct, android.util.Base64.NO_WRAP)
    }
    private fun backupOpen(text: String, password: String): String {
        val body = text.trim()
        if (!body.startsWith("GLBK1:")) throw IllegalArgumentException("This is not a GhostLeaf backup file")
        val raw = try { android.util.Base64.decode(body.removePrefix("GLBK1:"), android.util.Base64.NO_WRAP) } catch (e: Exception) { throw IllegalArgumentException("The backup file is damaged") }
        if (raw.size < 16 + 12 + 16) throw IllegalArgumentException("The backup file is damaged")
        val salt = raw.copyOfRange(0, 16)
        val iv = raw.copyOfRange(16, 28)
        val c = javax.crypto.Cipher.getInstance("AES/GCM/NoPadding")
        c.init(javax.crypto.Cipher.DECRYPT_MODE, backupKey(password, salt), javax.crypto.spec.GCMParameterSpec(128, iv))
        c.updateAAD("GLBK1".toByteArray())
        return try { String(c.doFinal(raw, 28, raw.size - 28), Charsets.UTF_8) } catch (e: Exception) { throw IllegalArgumentException("Wrong password, or the backup file is damaged") }
    }
    private fun wipeClipboard() {
        try {
            val cm = getSystemService(android.content.Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
            if (android.os.Build.VERSION.SDK_INT >= 28) cm.clearPrimaryClip() else cm.setPrimaryClip(android.content.ClipData.newPlainText("", ""))
        } catch (e: Exception) { /* nothing to clear */ }
        getSharedPreferences("gl_native", MODE_PRIVATE).edit().putBoolean("clipPending", false).apply()
    }
    private var clipClear: Runnable? = null
    private var pendingExportResult: MethodChannel.Result? = null
    override fun onCreate(savedInstanceState: Bundle?) {
        CrashDiagnostics.init(this)
        // A copied password may have outlived a killed process: clear it on the next start.
        if (getSharedPreferences("gl_native", MODE_PRIVATE).getBoolean("clipPending", false)) wipeClipboard()
        val previousHandler = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            CrashDiagnostics.record("uncaught_exception_thread_" + thread.name, error)
            Log.e("GhostLeaf", "Uncaught application exception", error)
            if (previousHandler != null) previousHandler.uncaughtException(thread, error)
            else android.os.Process.killProcess(android.os.Process.myPid())
        }
        if (GeckoHost.flag(this, "screenshotProtection", true)) {
            window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        super.onCreate(savedInstanceState)
        window.decorView.filterTouchesWhenObscured = true
        // Password managers (Android Autofill) can be turned off in Settings; the app's own PIN fields never opt in.
        window.decorView.importantForAutofill =
            if (GeckoHost.flag(this, "androidAutofill", true)) android.view.View.IMPORTANT_FOR_AUTOFILL_AUTO
            else android.view.View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS
        if (android.os.Build.VERSION.SDK_INT >= 31) window.setHideOverlayWindows(true)
        pendingUrl = urlFrom(intent)
    }
    private var pendingUrl: String? = null
    private var permCallback: ((Boolean) -> Unit)? = null
    private var fileCallback: ((List<Uri>) -> Unit)? = null
    /** Set by the tab code while a page video is full screen, so leaving the app can start picture-in-picture. */
    @Volatile var videoFullscreen = false
    /** Opens Android's file chooser for a web page's file input. Calls [done] with the chosen files, or an empty list. */
    private var captureCallback: ((Uri?) -> Unit)? = null
    private var captureFile: File? = null
    private var captureUri: Uri? = null
    private var captureVideo = false
    private var camPermCallback: ((Boolean) -> Unit)? = null
    /** Photo or video straight from the camera for pages that ask for it (for example upload an ID photo). */
    fun capture(video: Boolean, done: (Uri?) -> Unit) {
        if (captureCallback != null) { done(null); return }
        captureCallback = done
        captureVideo = video
        if (checkSelfPermission(android.Manifest.permission.CAMERA) == android.content.pm.PackageManager.PERMISSION_GRANTED) {
            launchCapture()
        } else {
            camPermCallback = { granted -> if (granted) launchCapture() else finishCapture(null) }
            requestPermissions(arrayOf(android.Manifest.permission.CAMERA), REQ_CAMPERM)
        }
    }
    private fun finishCapture(uri: Uri?) {
        val cb = captureCallback
        captureCallback = null
        captureFile = null
        captureUri = null
        cb?.invoke(uri)
    }
    private fun launchCapture() {
        try {
            val dir = File(cacheDir, "captures")
            dir.mkdirs()
            dir.listFiles()?.forEach { if (System.currentTimeMillis() - it.lastModified() > 3600_000L) it.delete() }
            val f = File(dir, "cap_" + System.currentTimeMillis() + (if (captureVideo) ".mp4" else ".jpg"))
            val uri = androidx.core.content.FileProvider.getUriForFile(this, packageName + ".fileprovider", f)
            captureFile = f
            captureUri = uri
            val i = Intent(if (captureVideo) android.provider.MediaStore.ACTION_VIDEO_CAPTURE else android.provider.MediaStore.ACTION_IMAGE_CAPTURE)
                .putExtra(android.provider.MediaStore.EXTRA_OUTPUT, uri)
                .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_READ_URI_PERMISSION)
            @Suppress("DEPRECATION")
            startActivityForResult(i, REQ_CAPTURE)
        } catch (e: Exception) {
            finishCapture(null)
        }
    }
    private var qrResult: MethodChannel.Result? = null
    private fun startQr(result: MethodChannel.Result) {
        if (qrResult != null) { result.success(""); return }
        qrResult = result
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(Intent(this, QrScanActivity::class.java), REQ_QR)
        } catch (e: Exception) {
            qrResult = null
            result.success("")
        }
    }
    fun pickFiles(mimes: Array<String>, multiple: Boolean, done: (List<Uri>) -> Unit) {
        if (fileCallback != null) { done(emptyList()); return }
        fileCallback = done
        val intent = Intent(Intent.ACTION_GET_CONTENT).addCategory(Intent.CATEGORY_OPENABLE)
        intent.type = if (mimes.size == 1) mimes[0] else "*/*"
        if (mimes.size > 1) intent.putExtra(Intent.EXTRA_MIME_TYPES, mimes)
        if (multiple) intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        try {
            startActivityForResult(Intent.createChooser(intent, "Choose file"), REQ_FILE)
        } catch (e: Exception) {
            fileCallback = null
            done(emptyList())
        }
    }
    private var pdfStream: java.io.InputStream? = null
    /** Asks where to save a PDF made from the current page, then writes it there. */
    fun printPdf(stream: java.io.InputStream, name: String) {
        Thread {
            val file = File(cacheDir, "print_page.pdf")
            try {
                stream.use { ins -> file.outputStream().use { os -> ins.copyTo(os) } }
                runOnUiThread {
                    try {
                        val pm = getSystemService(android.content.Context.PRINT_SERVICE) as android.print.PrintManager
                        pm.print(name, object : android.print.PrintDocumentAdapter() {
                            override fun onLayout(
                                oldAttributes: android.print.PrintAttributes?, newAttributes: android.print.PrintAttributes?,
                                cancellationSignal: android.os.CancellationSignal?, callback: android.print.PrintDocumentAdapter.LayoutResultCallback,
                                extras: Bundle?
                            ) {
                                if (cancellationSignal?.isCanceled == true) { callback.onLayoutCancelled(); return }
                                val info = android.print.PrintDocumentInfo.Builder(name + ".pdf")
                                    .setContentType(android.print.PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
                                    .setPageCount(android.print.PrintDocumentInfo.PAGE_COUNT_UNKNOWN)
                                    .build()
                                callback.onLayoutFinished(info, true)
                            }
                            override fun onWrite(
                                pages: Array<out android.print.PageRange>?, destination: android.os.ParcelFileDescriptor,
                                cancellationSignal: android.os.CancellationSignal?, callback: android.print.PrintDocumentAdapter.WriteResultCallback
                            ) {
                                try {
                                    file.inputStream().use { i -> java.io.FileOutputStream(destination.fileDescriptor).use { o -> i.copyTo(o) } }
                                    callback.onWriteFinished(arrayOf(android.print.PageRange.ALL_PAGES))
                                } catch (e: Exception) {
                                    callback.onWriteFailed(e.message)
                                }
                            }
                        }, null)
                    } catch (e: Exception) {
                        android.widget.Toast.makeText(this, "Printing is not available on this device", android.widget.Toast.LENGTH_SHORT).show()
                    }
                }
            } catch (e: Exception) {
                try { stream.close() } catch (_: Exception) { }
            }
        }.start()
    }
    fun savePdf(stream: java.io.InputStream, name: String) {
        if (pdfStream != null) { try { stream.close() } catch (e: Exception) { }; return }
        pdfStream = stream
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
        intent.type = "application/pdf"
        intent.putExtra(Intent.EXTRA_TITLE, name)
        try {
            startActivityForResult(intent, REQ_PDF)
        } catch (e: Exception) {
            try { stream.close() } catch (_: Exception) { }
            pdfStream = null
        }
    }
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (videoFullscreen && android.os.Build.VERSION.SDK_INT >= 26) {
            try {
                enterPictureInPictureMode(android.app.PictureInPictureParams.Builder().setAspectRatio(android.util.Rational(16, 9)).build())
            } catch (e: Exception) { /* picture-in-picture not available */ }
        }
    }
    /** Extracts an http(s) link from a VIEW or SEND intent; anything else is ignored. */
    private fun urlFrom(i: Intent?): String? {
        if (i == null) return null
        val raw: String? = when (i.action) {
            Intent.ACTION_VIEW -> i.dataString
            Intent.ACTION_SEND -> i.getStringExtra(Intent.EXTRA_TEXT)?.let { Regex("https?://\\S+").find(it)?.value }
            else -> null
        }
        val u = raw?.trim() ?: return null
        if (u.length > 4096 || !(u.startsWith("https://", true) || u.startsWith("http://", true))) return null
        return u
    }
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val u = urlFrom(intent) ?: return
        EventHub.emit("incomingUrl", mapOf("url" to u))
    }
    /** Asks Android for runtime permissions on behalf of a site the user has already approved. */
    fun requestRuntimePermissions(perms: Array<String>, done: (Boolean) -> Unit) {
        if (permCallback != null) { done(false); return }
        permCallback = done
        requestPermissions(perms, REQ_PERM)
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (requestCode == REQ_CAMPERM) {
            val cb = camPermCallback
            camPermCallback = null
            cb?.invoke(grantResults.isNotEmpty() && grantResults[0] == android.content.pm.PackageManager.PERMISSION_GRANTED)
            return
        }
        if (requestCode != REQ_PERM) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
            return
        }
        val cb = permCallback
        permCallback = null
        cb?.invoke(grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED })
    }
    private var appLocked = true
    private var authRunning = false
    private fun showContent(visible: Boolean) {
        findViewById<android.view.View>(android.R.id.content)?.visibility =
            if (visible) android.view.View.VISIBLE else android.view.View.INVISIBLE
    }
    override fun onResume() {
        super.onResume()
        if (!appLocked) return
        val secure = (getSystemService(android.content.Context.KEYGUARD_SERVICE) as android.app.KeyguardManager).isDeviceSecure
        if (!secure || !GeckoHost.flag(this, "appLock", true)) { appLocked = false; showContent(true); return }
        showContent(false)
        if (authRunning) return
        authRunning = true
        try {
            BiometricLock.prompt(this, "Unlock GhostLeaf", true) { ok ->
                authRunning = false
                if (ok) { appLocked = false; showContent(true) } else moveTaskToBack(true)
            }
        } catch (e: Exception) {
            authRunning = false
            moveTaskToBack(true)
        }
    }
    override fun onStop() {
        super.onStop()
        if (!authRunning && !isChangingConfigurations) { appLocked = true; showContent(false) }
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        vault = VaultManager(applicationContext)
        core = Core(this).also { it.attach(flutterEngine) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ghostleaf/native")
            .setMethodCallHandler { call, result -> handle(call, result) }
    }
    private fun tempDir(): File = File(cacheDir, "gl_dl").apply { mkdirs() }
    /** Runs [block] off the UI thread and reports back on it. */
    private fun async(result: MethodChannel.Result, block: () -> Any?) {
        worker.execute {
            try {
                val r = block()
                runOnUiThread { result.success(r) }
            } catch (e: HashMismatchException) {
                runOnUiThread { result.error("HASH_MISMATCH", "SHA-256 does not match", null) }
            } catch (e: Exception) {
                runOnUiThread { result.error("NATIVE_ERROR", e.message ?: e.javaClass.simpleName, null) }
            }
        }
    }
    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "tempDir" -> result.success(tempDir().absolutePath)
            "takeIncomingUrl" -> {
                val u = pendingUrl
                pendingUrl = null
                result.success(u)
            }
            "readDiagnostics" -> result.success(CrashDiagnostics.read(this))
            "shareText" -> {
                val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, call.argument<String>("text") ?: "")
                startActivity(Intent.createChooser(send, "Share diagnostic log"))
                result.success(true)
            }
            "availableSpace" -> result.success(android.os.StatFs(cacheDir.absolutePath).availableBytes)
            "setScreenshotProtection" -> {
                val enabled = call.argument<Boolean>("enabled") ?: true
                if (enabled) window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
                else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                result.success(null)
            }
            "purgeTemp" -> async(result) {
                tempDir().listFiles()?.forEach { it.delete() }
                null
            }
            "vaultList" -> async(result) { vault.listJson() }
            "vaultImport" -> async(result) {
                vault.importFile(
                    call.argument<String>("path") ?: "",
                    call.argument<String>("name") ?: "file",
                    call.argument<String>("mime") ?: "application/octet-stream",
                    call.argument<String>("expected") ?: "",
                )
            }
            "vaultDelete" -> async(result) {
                vault.delete(call.argument<String>("id") ?: "")
                null
            }
            "vaultWipe" -> async(result) {
                vault.wipeAll()
                null
            }
            "blobGet" -> async(result) { vault.blobGet(call.argument<String>("name") ?: "") }
            "blobPut" -> async(result) {
                vault.blobPut(call.argument<String>("name") ?: "", call.argument<String>("json") ?: "")
                null
            }
            "vaultRead" -> async(result) {
                vault.readEntry(call.argument<String>("id") ?: "", call.argument<Int>("max") ?: 0)
            }
            "vaultExport" -> startExport(call.argument<String>("id") ?: "", result)
            "openWith" -> async(result) { openWith(call.argument<String>("uri") ?: "", call.argument<String>("mime") ?: "") }
            "vaultSaveToDevice" -> async(result) { saveToDevice(call.argument<String>("id") ?: "") }
            "defaultBrowser" -> requestDefaultBrowser(result)
            "backupSeal" -> async(result) { backupSeal(call.argument<String>("text") ?: "", call.argument<String>("password") ?: "") }
            "backupOpen" -> async(result) { backupOpen(call.argument<String>("text") ?: "", call.argument<String>("password") ?: "") }
            "copySensitive" -> {
                val text = call.argument<String>("text") ?: ""
                val secs = (call.argument<Number>("seconds") ?: 30).toLong()
                val cm = getSystemService(android.content.Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
                val clip = android.content.ClipData.newPlainText("", text)
                clip.description.extras = android.os.PersistableBundle().apply { putBoolean("android.content.extra.IS_SENSITIVE", true) }
                cm.setPrimaryClip(clip)
                getSharedPreferences("gl_native", MODE_PRIVATE).edit().putBoolean("clipPending", true).apply()
                clipClear?.let { Io.main.removeCallbacks(it) }
                val job = Runnable { wipeClipboard() }
                clipClear = job
                Io.main.postDelayed(job, secs * 1000L)
                result.success(true)
            }
            "voiceSearch" -> startVoice(result)
            "scanQr" -> startQr(result)
            "saveTextFile" -> startTextSave(call.argument<String>("name") ?: "file.txt", call.argument<String>("mime") ?: "text/plain", call.argument<String>("text") ?: "", result)
            "pickTextFile" -> startTextPick(result)
            "privateDnsMode" -> result.success(
                Settings.Global.getString(contentResolver, "private_dns_mode") ?: "unknown"
            )
            "openNetworkSettings" -> {
                startActivity(Intent(Settings.ACTION_WIRELESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                result.success(null)
            }
            "integrity" -> async(result) { IntegrityChecker.run(applicationContext, call.argument<String>("expected") ?: "") }
            else -> result.notImplemented()
        }
    }
    /** Saves a decrypted copy into the shared Movies, Music, Pictures or Download folder (Android 10 and newer). Returns the folder, or "" when the caller should use the file picker instead. */
    private fun saveToDevice(id: String): String {
        if (android.os.Build.VERSION.SDK_INT < 29) return ""
        val name = vault.entryName(id)
        val mime = vault.entryMime(id)
        val vol = android.provider.MediaStore.VOLUME_EXTERNAL_PRIMARY
        val collection: Uri
        val dir: String
        if (mime.startsWith("video/")) {
            collection = android.provider.MediaStore.Video.Media.getContentUri(vol); dir = "Movies"
        } else if (mime.startsWith("audio/")) {
            collection = android.provider.MediaStore.Audio.Media.getContentUri(vol); dir = "Music"
        } else if (mime.startsWith("image/")) {
            collection = android.provider.MediaStore.Images.Media.getContentUri(vol); dir = "Pictures"
        } else {
            collection = android.provider.MediaStore.Downloads.getContentUri(vol); dir = "Download"
        }
        val values = android.content.ContentValues()
        values.put(android.provider.MediaStore.MediaColumns.DISPLAY_NAME, name)
        values.put(android.provider.MediaStore.MediaColumns.MIME_TYPE, mime)
        values.put(android.provider.MediaStore.MediaColumns.RELATIVE_PATH, dir + "/GhostLeaf")
        values.put(android.provider.MediaStore.MediaColumns.IS_PENDING, 1)
        val uri = contentResolver.insert(collection, values) ?: throw java.io.IOException("cannot create the file")
        try {
            contentResolver.openOutputStream(uri, "w")?.use { vault.exportTo(id, it) } ?: throw java.io.IOException("cannot open the file")
            val done = android.content.ContentValues()
            done.put(android.provider.MediaStore.MediaColumns.IS_PENDING, 0)
            contentResolver.update(uri, done, null, null)
        } catch (e: Exception) {
            try { contentResolver.delete(uri, null, null) } catch (_: Exception) { }
            throw e
        }
        return dir + "/GhostLeaf\n" + uri.toString() + "\n" + mime
    }
    private fun openWith(uriText: String, mime: String): Boolean {
        val uri = Uri.parse(uriText)
        if (uri.scheme != "content" || uri.authority != "media") throw IllegalArgumentException("Only files GhostLeaf saved can be opened this way")
        val view = Intent(Intent.ACTION_VIEW).setDataAndType(uri, if (mime.isEmpty()) "*/*" else mime).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        startActivity(Intent.createChooser(view, "Open with"))
        return true
    }
    private var voiceResult: MethodChannel.Result? = null
    private fun startVoice(result: MethodChannel.Result) {
        if (voiceResult != null) { result.success(""); return }
        try {
            val i = Intent(android.speech.RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(android.speech.RecognizerIntent.EXTRA_LANGUAGE_MODEL, android.speech.RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                .putExtra(android.speech.RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            voiceResult = result
            @Suppress("DEPRECATION")
            startActivityForResult(i, REQ_VOICE)
        } catch (e: Exception) {
            voiceResult = null
            result.success("")
        }
    }
    private var textResult: MethodChannel.Result? = null
    private var pendingText: String = ""
    private fun startTextSave(name: String, mime: String, text: String, result: MethodChannel.Result) {
        if (textResult != null) { result.error("BUSY", "Another file action is open", null); return }
        textResult = result
        pendingText = text
        try {
            val i = Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType(mime).putExtra(Intent.EXTRA_TITLE, name)
            @Suppress("DEPRECATION")
            startActivityForResult(i, REQ_TEXT_SAVE)
        } catch (e: Exception) {
            textResult = null
            result.success(false)
        }
    }
    private fun startTextPick(result: MethodChannel.Result) {
        if (textResult != null) { result.error("BUSY", "Another file action is open", null); return }
        textResult = result
        try {
            val i = Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
            @Suppress("DEPRECATION")
            startActivityForResult(i, REQ_TEXT_PICK)
        } catch (e: Exception) {
            textResult = null
            result.success("")
        }
    }
    private fun requestDefaultBrowser(result: MethodChannel.Result) {
        try {
            if (android.os.Build.VERSION.SDK_INT >= 29) {
                val rm = getSystemService(android.app.role.RoleManager::class.java)
                if (rm != null && rm.isRoleAvailable(android.app.role.RoleManager.ROLE_BROWSER)) {
                    if (rm.isRoleHeld(android.app.role.RoleManager.ROLE_BROWSER)) { result.success("already"); return }
                    @Suppress("DEPRECATION")
                    startActivityForResult(rm.createRequestRoleIntent(android.app.role.RoleManager.ROLE_BROWSER), REQ_ROLE)
                    result.success("requested")
                    return
                }
            }
            startActivity(Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            result.success("settings")
        } catch (e: Exception) {
            result.success("failed")
        }
    }
    private fun startExport(id: String, result: MethodChannel.Result) {
        if (pendingExportResult != null) {
            result.error("BUSY", "Another export is in progress", null)
            return
        }
        pendingExportId = id
        pendingExportResult = result
        worker.execute {
            val name = try { vault.entryName(id) } catch (e: Exception) { "file" }
            val mime = try { vault.entryMime(id) } catch (e: Exception) { "application/octet-stream" }
            runOnUiThread {
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = mime
                    putExtra(Intent.EXTRA_TITLE, name)
                }
                @Suppress("DEPRECATION")
                startActivityForResult(intent, REQ_EXPORT)
            }
        }
    }
    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQ_PDF) {
            val stream = pdfStream
            pdfStream = null
            val uri = data?.data
            if (stream == null) return
            if (resultCode != RESULT_OK || uri == null) { try { stream.close() } catch (e: Exception) { }; return }
            worker.execute {
                val ok = try {
                    contentResolver.openOutputStream(uri, "w")?.use { out -> stream.use { it.copyTo(out) } } != null
                } catch (e: Exception) { false }
                runOnUiThread { android.widget.Toast.makeText(this, if (ok) "PDF saved" else "Could not save the PDF", android.widget.Toast.LENGTH_SHORT).show() }
            }
            return
        }
        if (requestCode == REQ_QR) {
            val res = qrResult
            qrResult = null
            res?.success(if (resultCode == RESULT_OK) (data?.getStringExtra("text") ?: "") else "")
            return
        }
        if (requestCode == REQ_CAPTURE) {
            val f = captureFile
            val u = captureUri
            finishCapture(if (resultCode == RESULT_OK && f != null && f.exists() && f.length() > 0L) u else null)
            return
        }
        if (requestCode == REQ_VOICE) {
            val res = voiceResult
            voiceResult = null
            val heard = if (resultCode == RESULT_OK) data?.getStringArrayListExtra(android.speech.RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() else null
            res?.success(heard ?: "")
            return
        }
        if (requestCode == REQ_TEXT_SAVE) {
            val res = textResult
            val text = pendingText
            textResult = null
            pendingText = ""
            val uri = data?.data
            if (res == null) return
            if (resultCode != RESULT_OK || uri == null) { res.success(false); return }
            worker.execute {
                val ok = try {
                    contentResolver.openOutputStream(uri, "w")?.use { it.write(text.toByteArray(Charsets.UTF_8)) } != null
                } catch (e: Exception) { false }
                runOnUiThread { res.success(ok) }
            }
            return
        }
        if (requestCode == REQ_TEXT_PICK) {
            val res = textResult
            textResult = null
            val uri = data?.data
            if (res == null) return
            if (resultCode != RESULT_OK || uri == null) { res.success(""); return }
            worker.execute {
                val text = try {
                    contentResolver.openInputStream(uri)?.use { ins ->
                        val out = java.io.ByteArrayOutputStream()
                        val buf = ByteArray(32 * 1024)
                        var total = 0
                        while (true) {
                            val n = ins.read(buf)
                            if (n < 0) break
                            total += n
                            if (total > 5 * 1024 * 1024) { out.reset(); break }
                            out.write(buf, 0, n)
                        }
                        String(out.toByteArray(), Charsets.UTF_8)
                    } ?: ""
                } catch (e: Exception) { "" }
                runOnUiThread { res.success(text) }
            }
            return
        }
        if (requestCode == REQ_FILE) {
            val cb = fileCallback
            fileCallback = null
            val picked = ArrayList<Uri>()
            if (resultCode == RESULT_OK && data != null) {
                val clip = data.clipData
                if (clip != null) for (i in 0 until clip.itemCount) clip.getItemAt(i).uri?.let { picked.add(it) }
                else data.data?.let { picked.add(it) }
            }
            cb?.invoke(picked)
            return
        }
        if (requestCode != REQ_EXPORT) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val res = pendingExportResult
        val id = pendingExportId
        pendingExportResult = null
        pendingExportId = null
        val uri = data?.data
        if (res == null || id == null) return
        if (resultCode != RESULT_OK || uri == null) {
            res.success(false)
            return
        }
        worker.execute {
            try {
                contentResolver.openOutputStream(uri, "w")?.use { vault.exportTo(id, it) }
                    ?: throw java.io.IOException("cannot open destination")
                runOnUiThread { res.success(true) }
            } catch (e: Exception) {
                runOnUiThread { res.error("EXPORT_FAILED", e.message ?: "export failed", null) }
            }
        }
    }
    override fun onDestroy() {
        if (isFinishing && clipClear != null) wipeClipboard()
        core?.onDestroy(isFinishing)
        worker.shutdown()
        super.onDestroy()
    }
    companion object {
        private const val REQ_EXPORT = 7101
        private const val REQ_PERM = 7102
        private const val REQ_FILE = 7103
        private const val REQ_PDF = 7104
        private const val REQ_ROLE = 7105
        private const val REQ_VOICE = 7106
        private const val REQ_CAPTURE = 7109
        private const val REQ_CAMPERM = 7111
        private const val REQ_QR = 7112
        private const val REQ_TEXT_SAVE = 7107
        private const val REQ_TEXT_PICK = 7108
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Security.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Security.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
/** Native biometric / device-credential prompt. Nothing is stored: the result only releases one identity. */
object BiometricLock {
    private const val STRONG = BiometricManager.Authenticators.BIOMETRIC_STRONG
    private const val CRED = BiometricManager.Authenticators.DEVICE_CREDENTIAL
    fun biometricAvailable(ctx: Context): Boolean =
        BiometricManager.from(ctx).canAuthenticate(STRONG) == BiometricManager.BIOMETRIC_SUCCESS
    fun credentialAvailable(ctx: Context): Boolean =
        BiometricManager.from(ctx).canAuthenticate(STRONG or CRED) == BiometricManager.BIOMETRIC_SUCCESS
    fun prompt(act: FragmentActivity, title: String, allowCredential: Boolean, done: (Boolean) -> Unit) {
        val strength = if (android.os.Build.VERSION.SDK_INT in 28..29) BiometricManager.Authenticators.BIOMETRIC_WEAK else STRONG
        val auth = if (allowCredential) (strength or CRED) else STRONG
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(title)
            .setAllowedAuthenticators(auth)
            .apply { if (!allowCredential) setNegativeButtonText("Cancel") }
            .build()
        var finished = false
        val cb = object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                if (!finished) { finished = true; done(true) }
            }
            override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                if (!finished) { finished = true; done(false) }
            }
        }
        BiometricPrompt(act, ContextCompat.getMainExecutor(act), cb).authenticate(info)
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Tabs.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Tabs.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import android.net.Uri
import org.json.JSONObject
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.ContentBlocking
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.mozilla.geckoview.MediaSession
import org.mozilla.geckoview.WebExtension
import org.mozilla.geckoview.WebResponse
import java.util.UUID
/** One browser tab. [session] is null while the tab is suspended (lazy sessions keep memory low). */
class TabRecord(val id: String, val identityId: String) {
    var session: GeckoSession? = null
    var desktopMode = false
    var url = ""
    var title = ""
    var pinned = false
    var progress = 0
    var loading = false
    var canBack = false
    var canFwd = false
    var secure = false
    var blocked = 0
    var state = ""
    @Volatile var scrollY = 0f
    @Volatile var innerScroll = false
    @Volatile var innerAck = false
    @Volatile var scrollAcc = 0f
    @Volatile var scrollDir = "up"
    @Volatile var pageMedia = false
    @Volatile var sessionMedia = false
    @Volatile var mediaCtl: MediaSession? = null
    var historyRow = -1L
    var lastUsed = System.currentTimeMillis()
    var port: WebExtension.Port? = null
    var dirty = false
    /** One exact URL approved by the user after the phishing interstitial; consumed once. */
    var approvedOnceUrl: String? = null
    var lastTapAt = 0L
    var fullscreen = false
    var lastAppPrompt = 0L
    val waiting = HashMap<String, (Map<String, Any?>) -> Unit>()
}
private val APP_LINK_SCHEMES = setOf("upi", "intent", "market", "whatsapp", "tg", "tez", "gpay", "phonepe", "paytmmp", "bhim")
/**
 * All tabs of all identities. Every public method takes the identity id and checks that the tab really
 * belongs to it and that the identity is unlocked: the Flutter side cannot reach another identity's tab by guessing an id.
 */
class TabManager(private val ctx: Context, private val ids: IdentityManager, private val downloads: GeckoDownloads) {
    /** Set by Core. Needed to draw native dialogs for HTML <select> dropdowns. */
    var activity: android.app.Activity? = null
    private val tabs = LinkedHashMap<String, TabRecord>()
    private val selected = HashMap<String, String>()
    private val loaded: MutableSet<String> = java.util.concurrent.ConcurrentHashMap.newKeySet()
    private var extension: WebExtension? = null
    private val persistPending = HashSet<String>()
    var cosmetic = true
    val maxLive = 5
    val maxTabsPerIdentity = 40
    init {
        ids.closeSessions = { id -> Io.ui { closeAllOf(id) } }
        ids.onLocked = { id -> Io.ui { onIdentityLocked(id) } }
        MediaBus.handler = { a -> mediaControl(a) }
    }
    fun startRuntime() {
        val rt = GeckoHost.get(ctx)
        val savedZoom = ctx.applicationContext.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).all["flutter.pageTextZoom"] as? Long
        if (savedZoom != null && savedZoom.toInt() != 100) setPageZoom(savedZoom.toInt())
        if (extension != null) return
        rt.webExtensionController.ensureBuiltIn("resource://android/assets/ghostleaf/", "ghostleaf@ghostleaf.app").accept(
            { e ->
                if (e != null) {
                    extension = e
                    rt.webExtensionController.setAllowedInPrivateBrowsing(e, true)
                    for (t in tabs.values) attachExtension(t)
                }
            },
            { error ->
                EventHub.emit("securityDegraded", mapOf(
                    "message" to "Built-in tracker filter failed to install. Gecko Enhanced Tracking Protection remains active. Details: ${error?.message ?: error?.javaClass?.simpleName ?: "unknown error"}"
                ))
            }
        )
    }
    private fun attachExtension(tab: TabRecord) {
        val ext = extension ?: return
        val s = tab.session ?: return
        s.webExtensionController.setMessageDelegate(ext, object : WebExtension.MessageDelegate {
            override fun onConnect(port: WebExtension.Port) {
                tab.port = port
                port.setDelegate(object : WebExtension.PortDelegate {
                    override fun onPortMessage(message: Any, port: WebExtension.Port) {
                        if (message is JSONObject) fromPage(tab, message)
                    }
                    override fun onDisconnect(port: WebExtension.Port) {
                        if (tab.port === port) tab.port = null
                    }
                })
                port.postMessage(JSONObject().put("cmd", "cfg").put("cosmetic", cosmetic).put("filter", filterConfig(tab.identityId)))
                port.postMessage(accessibilityConfig(tab.identityId))
            }
        }, "ghostleaf")
    }
    private fun fromPage(tab: TabRecord, m: JSONObject) {
        if (m.optString("cmd") == "inner") { tab.innerScroll = m.optBoolean("v", false); tab.innerAck = true; return }
        if (m.optString("cmd") == "media") { tab.pageMedia = m.optBoolean("v", false); Io.ui { syncMedia(tab) }; return }
        val rid = m.optString("rid")
        val cb = tab.waiting.remove(rid) ?: return
        cb(jsonToMap(m))
    }
    /** Asks the page script for something (reader text, site report). Times out after five seconds. */
    fun askPage(identityId: String, tabId: String, cmd: String, payload: Map<String, Any?> = emptyMap(), timeoutMs: Long = 5000L, done: (Map<String, Any?>?) -> Unit) {
        val tab = owned(identityId, tabId)
        val port = tab.port
        if (port == null) { done(null); return }
        val rid = UUID.randomUUID().toString()
        tab.waiting[rid] = { r -> done(r) }
        val message = JSONObject().put("cmd", cmd).put("rid", rid)
        payload.forEach { (key, value) -> message.put(key, value) }
        port.postMessage(message)
        Io.main.postDelayed({ tab.waiting.remove(rid)?.invoke(emptyMap()) }, timeoutMs)
    }
    private fun filterConfig(identityId: String): JSONObject {
        val prefs = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val raw = prefs.getString("flutter.filterConfig.$identityId", null)
        return try { JSONObject(raw ?: "{}") } catch (_: Exception) { JSONObject() }
    }
    fun refreshFilterConfig(identityId: String) {
        ids.open(identityId)
        val config = filterConfig(identityId)
        for (tab in tabs.values) {
            if (tab.identityId == identityId) {
                tab.port?.postMessage(JSONObject().put("cmd", "cfg").put("cosmetic", cosmetic).put("filter", config))
            }
        }
    }
    private fun accessibilityConfig(identityId: String): JSONObject {
        val prefs = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        return JSONObject()
            .put("cmd", "accessibility")
            .put("textScale", ((prefs.all["flutter.webTextScale"] as? Number)?.toInt() ?: 100))
            .put("textColor", ((prefs.all["flutter.webTextColor"] as? Number)?.toInt() ?: 0))
            .put("backgroundColor", ((prefs.all["flutter.webBackgroundColor"] as? Number)?.toInt() ?: 0))
            .put("highContrast", prefs.getBoolean("flutter.webHighContrast", false))
            .put("forceDark", prefs.getBoolean("flutter.webForceDark", false))
    }
    fun updateAccessibility(identityId: String) {
        if (identityId.isNotEmpty()) ids.open(identityId)
        val config = accessibilityConfig(identityId)
        for (tab in tabs.values) if (identityId.isEmpty() || tab.identityId == identityId) tab.port?.postMessage(config)
    }
    fun updateCosmetic(on: Boolean) {
        cosmetic = on
        for (t in tabs.values) t.port?.postMessage(
            JSONObject().put("cmd", "cfg").put("cosmetic", on).put("filter", filterConfig(t.identityId))
        )
    }
    fun owned(identityId: String, tabId: String): TabRecord {
        ids.open(identityId)
        val t = tabs[tabId] ?: throw NativeError("NO_TAB", "Unknown tab")
        if (t.identityId != identityId) throw NativeError("OWNERSHIP", "This tab belongs to another identity")
        return t
    }
    fun tabsOf(identityId: String): List<TabRecord> = tabs.values.filter { it.identityId == identityId }
    fun count(identityId: String): Int = tabs.values.count { it.identityId == identityId }
    fun toMap(t: TabRecord): Map<String, Any?> = mapOf(
        "id" to t.id, "identityId" to t.identityId, "url" to t.url, "title" to t.title, "pinned" to t.pinned,
        "loading" to t.loading, "progress" to t.progress, "canBack" to t.canBack, "canForward" to t.canFwd,
        "secure" to t.secure, "blocked" to t.blocked, "selected" to (selected[t.identityId] == t.id), "live" to (t.session != null),
    )
    fun list(identityId: String): List<Map<String, Any?>> {
        ids.open(identityId)
        return tabsOf(identityId).map { toMap(it) }
    }
    fun selectedId(identityId: String): String? = selected[identityId]
    private val multiLabelSuffixes = setOf(
        "co.uk", "org.uk", "ac.uk", "gov.uk", "com.au", "net.au", "org.au", "co.nz", "co.in", "net.in",
        "org.in", "gov.in", "ac.in", "co.jp", "co.kr", "co.za", "com.br", "com.cn", "com.mx", "com.tr",
        "com.sg", "com.hk", "com.ar", "github.io", "blogspot.com", "herokuapp.com", "vercel.app", "netlify.app",
        "pages.dev", "workers.dev", "web.app", "firebaseapp.com"
    )
    private val financialDomains = setOf(
        "hdfcbank.com", "icicibank.com", "onlinesbi.sbi", "sbi.co.in", "axisbank.com", "kotak.com",
        "paypal.com", "chase.com", "wellsfargo.com", "bankofamerica.com", "citibank.com", "citi.com",
        "paytm.com", "phonepe.com", "coinbase.com", "binance.com", "revolut.com", "wise.com", "stripe.com"
    )
    private fun registrableDomain(host: String): String {
        if (host.contains(':') || host.matches(Regex("^[0-9.]+$"))) return host
        val parts = host.split('.').filter { it.isNotEmpty() }
        if (parts.size <= 2) return host
        val suffix = parts.takeLast(2).joinToString(".")
        return if (suffix in multiLabelSuffixes) parts.takeLast(3).joinToString(".") else suffix
    }
    private fun isFinancialHost(host: String): Boolean = financialDomains.contains(registrableDomain(host))
    fun isPrivateHost(host: String): Boolean = GhostleafNetworkPolicy.isPrivateHost(host)
    private fun safeUrl(u: String): String {
        val s = u.trim()
        if (s == "about:blank") return s
        val p = try { Uri.parse(s) } catch (e: Exception) { null }
        val scheme = p?.scheme?.lowercase()
        if (p == null || (scheme != "https" && scheme != "http")) throw NativeError("BLOCKED_SCHEME", "Only web addresses can be opened")
        val host = p.host ?: throw NativeError("BAD_URL", "Invalid address")
        if (!p.userInfo.isNullOrEmpty()) throw NativeError("URL_CREDENTIALS", "Addresses containing embedded usernames or passwords are blocked")
        if (isPrivateHost(host)) throw NativeError("PRIVATE_HOST", "Local and private network addresses are blocked")
        return s
    }
    private fun newSession(i: Identity, tab: TabRecord): GeckoSession {
        val settings = GeckoSessionSettings.Builder()
            .contextId(i.contextId)
            .usePrivateMode(i.temporary)
            .userAgentMode(if (tab.desktopMode) GeckoSessionSettings.USER_AGENT_MODE_DESKTOP else GeckoSessionSettings.USER_AGENT_MODE_MOBILE)
            .viewportMode(if (tab.desktopMode) GeckoSessionSettings.VIEWPORT_MODE_DESKTOP else GeckoSessionSettings.VIEWPORT_MODE_MOBILE)
            .suspendMediaWhenInactive(false)
            .build()
        return GeckoSession(settings)
    }
    fun toggleDesktopMode(identityId: String, tabId: String): Boolean {
        val tab = owned(identityId, tabId)
        val enabled = !tab.desktopMode
        tab.desktopMode = enabled
        val session = tab.session
        if (session != null) {
            session.settings.setUserAgentMode(if (enabled) GeckoSessionSettings.USER_AGENT_MODE_DESKTOP else GeckoSessionSettings.USER_AGENT_MODE_MOBILE)
            session.settings.setViewportMode(if (enabled) GeckoSessionSettings.VIEWPORT_MODE_DESKTOP else GeckoSessionSettings.VIEWPORT_MODE_MOBILE)
            session.reload()
        }
        changed(tab)
        return enabled
    }
    fun ensureSession(tab: TabRecord): GeckoSession {
        tab.session?.let { return it }
        val i = ids.open(tab.identityId)
        val s = newSession(i, tab)
        wire(tab, s, i)
        activity?.let { a -> try { s.selectionActionDelegate = org.mozilla.geckoview.BasicSelectionActionDelegate(a) } catch (e: Exception) { CrashDiagnostics.record("selection_delegate_failed", e) } }
        tab.session = s
        CrashDiagnostics.record("gecko_session_open_begin")
        s.open(GeckoHost.get(ctx))
        CrashDiagnostics.record("gecko_session_open_returned")
        attachExtension(tab)
        if (tab.state.isNotEmpty()) {
            val st = try { GeckoSession.SessionState.fromString(tab.state) } catch (e: Exception) { null }
            if (st != null) s.restoreState(st) else if (tab.url.isNotEmpty()) s.loadUri(tab.url)
        } else if (tab.url.isNotEmpty()) {
            CrashDiagnostics.record("gecko_initial_navigation_begin")
            s.loadUri(tab.url)
            CrashDiagnostics.record("gecko_initial_navigation_returned")
        }
        enforceCap(tab)
        return s
    }
    /** Frees a permanent identity's session; the tab keeps its saved state and reopens on demand. */
    private fun suspend(t: TabRecord) {
        val s = t.session ?: return
        t.session = null
        t.port = null
        t.loading = false
        try { s.close() } catch (e: Exception) { }
        changed(t)
    }
    private fun enforceCap(keep: TabRecord) {
        val live = tabs.values.filter { it.session != null }
        if (live.size <= maxLive) return
        val victims = live.filter { it !== keep && selected[it.identityId] != it.id && ids.find(it.identityId)?.temporary == false }
            .sortedBy { it.lastUsed }
        var extra = live.size - maxLive
        for (v in victims) {
            if (extra <= 0) break
            suspend(v)
            extra--
        }
    }
    private fun wire(tab: TabRecord, s: GeckoSession, i: Identity) {
        s.navigationDelegate = object : GeckoSession.NavigationDelegate {
            override fun onLocationChange(
                session: GeckoSession, url: String?,
                perms: MutableList<GeckoSession.PermissionDelegate.ContentPermission>, hasUserGesture: Boolean,
            ) {
                tab.url = url ?: ""
                ids.touch(tab.identityId)
                changed(tab)
            }
            override fun onCanGoBack(session: GeckoSession, canGoBack: Boolean) {
                tab.canBack = canGoBack
                changed(tab)
            }
            override fun onCanGoForward(session: GeckoSession, canGoForward: Boolean) {
                tab.canFwd = canGoForward
                changed(tab)
            }
            override fun onLoadRequest(session: GeckoSession, request: GeckoSession.NavigationDelegate.LoadRequest): GeckoResult<AllowOrDeny>? {
                val p = try { Uri.parse(request.uri) } catch (e: Exception) { null }
                val scheme = p?.scheme?.lowercase() ?: ""
                val now = android.os.SystemClock.elapsedRealtime()
                if (request.hasUserGesture) tab.lastTapAt = now
                if (request.hasUserGesture && (scheme == "mailto" || scheme == "tel" || scheme == "sms")) {
                    // Hand these to the system mail, phone or messages app, like Chrome and Brave do.
                    launchExternal(request.uri)
                    return GeckoResult.fromValue(AllowOrDeny.DENY)
                }
                if (scheme in APP_LINK_SCHEMES && !GeckoHost.flag(ctx, "bankingOnlyMode", false)) {
                    // UPI, app links and intent links: ask first, then hand over to the app that handles them.
                    // Only shortly after a tap: payment pages often redirect a few seconds later.
                    if (tab.lastTapAt > 0L && now - tab.lastTapAt < 10_000L) {
                        openApp(tab, request.uri, request.triggerUri)
                    } else {
                        EventHub.emit("blockedNavigation", mapOf(
                            "identityId" to tab.identityId, "tabId" to tab.id, "scheme" to scheme,
                            "reason" to "Blocked a page from opening another app without a tap",
                            "from" to (Uri.parse(tab.url).host ?: ""), "to" to "", "url" to request.uri,
                            "redirect" to false,
                        ))
                    }
                    return GeckoResult.fromValue(AllowOrDeny.DENY)
                }
                var ok = scheme == "https" || request.uri == "about:blank" || scheme == "blob"
                var blockReason = if (scheme == "http") "HTTPS-only mode blocked an insecure HTTP navigation" else "Blocked unsupported navigation scheme"
                val targetHost = p?.host?.lowercase()?.trimEnd('.') ?: ""
                val sourceHost = try { Uri.parse(request.triggerUri ?: tab.url).host?.lowercase()?.trimEnd('.') ?: "" } catch (_: Exception) { "" }
                val approvedOnce = tab.approvedOnceUrl == request.uri
                if (approvedOnce) tab.approvedOnceUrl = null
                if (!ok && scheme == "http" && approvedOnce && !p?.host.isNullOrEmpty()) ok = true
                if (ok && !p?.userInfo.isNullOrEmpty()) {
                    ok = false
                    blockReason = "Blocked a URL containing embedded username or password credentials"
                }
                if (ok && targetHost.isNotEmpty() && isPrivateHost(targetHost) && !request.isDirectNavigation) {
                    ok = false
                    blockReason = "Blocked navigation to a local or private network address"
                }
                val bankingOnly = GeckoHost.flag(ctx, "bankingOnlyMode", false)
                if (ok && targetHost.isNotEmpty() && bankingOnly && !isFinancialHost(targetHost)) {
                    ok = false
                    blockReason = "Banking-only mode blocked a site outside the financial allowlist"
                }
                if (ok && scheme == "blob" && bankingOnly && !isFinancialHost(sourceHost)) {
                    ok = false
                    blockReason = "Banking-only mode blocked a document from a non-financial origin"
                }
                val phishingReasons = if (ok && !approvedOnce && targetHost.isNotEmpty())
                    GhostleafNetworkPolicy.phishingReasons(targetHost) else emptyList()
                if (ok && phishingReasons.isNotEmpty()) {
                    ok = false
                    blockReason = "Potential phishing site blocked: " + phishingReasons.joinToString(" ")
                }
                val domainLock = GeckoHost.flag(ctx, "domainLockEnabled", true)
                val sameSite = sourceHost.isNotEmpty() && targetHost.isNotEmpty() &&
                    registrableDomain(sourceHost) == registrableDomain(targetHost)
                val automaticCrossSite = !request.hasUserGesture && !request.isDirectNavigation && !request.isRedirect &&
                    sourceHost.isNotEmpty() && targetHost.isNotEmpty() && !sameSite
                if (ok && domainLock && automaticCrossSite) {
                    ok = false
                    blockReason = "Domain Lock stopped an automatic cross-site navigation"
                }
                if (!ok) EventHub.emit("blockedNavigation", mapOf(
                    "identityId" to tab.identityId, "tabId" to tab.id, "scheme" to scheme,
                    "reason" to blockReason, "from" to sourceHost, "to" to targetHost, "url" to request.uri,
                    "redirect" to (request.isRedirect || (domainLock && automaticCrossSite) || blockReason.startsWith("Potential phishing site") ||
                        (blockReason.startsWith("HTTPS-only") && (request.hasUserGesture || request.isDirectNavigation))),
                ))
                return GeckoResult.fromValue(if (ok) AllowOrDeny.ALLOW else AllowOrDeny.DENY)
            }
            override fun onNewSession(session: GeckoSession, uri: String): GeckoResult<GeckoSession>? {
                if (count(tab.identityId) >= maxTabsPerIdentity) return GeckoResult.fromValue<GeckoSession>(null)
                val child = TabRecord(UUID.randomUUID().toString(), tab.identityId)
                val cs = newSession(i, child)
                wire(child, cs, i)
                child.session = cs
                child.lastTapAt = tab.lastTapAt
                tabs[child.id] = child
                selected[tab.identityId] = child.id
                Io.main.post { attachExtension(child); changedList(tab.identityId) }
                return GeckoResult.fromValue(cs)
            }
        }
        s.promptDelegate = object : GeckoSession.PromptDelegate {
            override fun onChoicePrompt(
                session: GeckoSession, prompt: GeckoSession.PromptDelegate.ChoicePrompt,
            ): GeckoResult<GeckoSession.PromptDelegate.PromptResponse>? {
                val result = GeckoResult<GeckoSession.PromptDelegate.PromptResponse>()
                val act = activity
                if (act == null || act.isFinishing) {
                    result.complete(prompt.dismiss())
                    return result
                }
                val choices = prompt.choices
                val labels = choices.map { it.label ?: "" }.toTypedArray<CharSequence>()
                val builder = android.app.AlertDialog.Builder(act).setTitle(prompt.title)
                when (prompt.type) {
                    GeckoSession.PromptDelegate.ChoicePrompt.Type.MULTIPLE -> {
                        val checked = BooleanArray(choices.size) { choices[it].selected }
                        builder.setMultiChoiceItems(labels, checked) { _, which, isChecked ->
                            checked[which] = isChecked
                        }
                        builder.setPositiveButton("OK") { _, _ ->
                            val chosen = choices.filterIndexed { idx, _ -> checked[idx] }.toTypedArray()
                            result.complete(prompt.confirm(chosen))
                        }
                        builder.setNegativeButton("Cancel") { _, _ -> result.complete(prompt.dismiss()) }
                    }
                    GeckoSession.PromptDelegate.ChoicePrompt.Type.MENU -> {
                        builder.setItems(labels) { _, which -> result.complete(prompt.confirm(choices[which])) }
                    }
                    else -> {
                        val selectedIndex = choices.indexOfFirst { it.selected }.coerceAtLeast(0)
                        builder.setSingleChoiceItems(labels, selectedIndex) { dialog, which ->
                            result.complete(prompt.confirm(choices[which]))
                            dialog.dismiss()
                        }
                    }
                }
                builder.setOnCancelListener { result.complete(prompt.dismiss()) }
                builder.show()
                return result
            }
            override fun onAlertPrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.AlertPrompt) =
                WebDialogs.alert(activity, tab.url, prompt)
            override fun onButtonPrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.ButtonPrompt) =
                WebDialogs.button(activity, tab.url, prompt)
            override fun onTextPrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.TextPrompt) =
                WebDialogs.text(activity, tab.url, prompt)
            override fun onAuthPrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.AuthPrompt) =
                WebDialogs.auth(activity, tab.url, prompt)
            override fun onRepostConfirmPrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.RepostConfirmPrompt) =
                WebDialogs.repost(activity, prompt)
            override fun onDateTimePrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.DateTimePrompt) =
                WebDialogs.dateTime(activity, prompt)
            override fun onColorPrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.ColorPrompt) =
                WebDialogs.colour(activity, prompt)
            override fun onSharePrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.SharePrompt) =
                WebDialogs.share(activity, prompt)
            override fun onFilePrompt(session: GeckoSession, prompt: GeckoSession.PromptDelegate.FilePrompt) =
                WebDialogs.file(activity, prompt)
        }
        s.progressDelegate = object : GeckoSession.ProgressDelegate {
            override fun onPageStart(session: GeckoSession, url: String) {
                tab.loading = true
                tab.progress = 0
                tab.blocked = 0
                changed(tab)
            }
            override fun onPageStop(session: GeckoSession, success: Boolean) {
                tab.loading = false
                tab.progress = 100
                changed(tab)
                val id = ids.find(tab.identityId) ?: return
                if (success && id.keepHistory && !id.temporary && tab.url.startsWith("http")) {
                    val u = tab.url
                    Io.run { tab.historyRow = ids.db.addHistory(id, u) }
                }
                persistSoon(tab.identityId)
            }
            override fun onProgressChange(session: GeckoSession, progress: Int) {
                tab.progress = progress
                changed(tab)
            }
            override fun onSecurityChange(session: GeckoSession, securityInfo: GeckoSession.ProgressDelegate.SecurityInformation) {
                tab.secure = securityInfo.isSecure
                changed(tab)
            }
            override fun onSessionStateChange(session: GeckoSession, sessionState: GeckoSession.SessionState) {
                tab.state = sessionState.toString()
            }
        }
        s.compositorScrollDelegate = object : GeckoSession.CompositorScrollDelegate {
            override fun onScrollChanged(session: GeckoSession, update: GeckoSession.ScrollPositionUpdate) {
                val delta = update.scrollY - tab.scrollY
                tab.scrollY = update.scrollY
                tab.scrollAcc = if ((delta > 0f) == (tab.scrollAcc > 0f)) tab.scrollAcc + delta else delta
                val dir = if (update.scrollY <= 1f || tab.scrollAcc < -40f) "up" else if (tab.scrollAcc > 60f) "down" else null
                if (dir != null && dir != tab.scrollDir) {
                    tab.scrollDir = dir
                    EventHub.emit("scrollDir", mapOf("identityId" to tab.identityId, "tabId" to tab.id, "dir" to dir))
                }
            }
        }
        s.contentDelegate = object : GeckoSession.ContentDelegate {
            override fun onContextMenu(
                session: GeckoSession,
                screenX: Int,
                screenY: Int,
                element: GeckoSession.ContentDelegate.ContextElement,
            ) {
                showWebContextMenu(tab.identityId, tab.id, element)
            }
            override fun onTitleChange(session: GeckoSession, title: String?) {
                tab.title = title ?: ""
                changed(tab)
                val row = tab.historyRow
                val id = ids.find(tab.identityId)
                if (row > 0 && id != null && !id.temporary && id.keepHistory) {
                    val t = tab.title
                    Io.run { ids.db.setHistoryTitle(id, row, t) }
                }
            }
            override fun onExternalResponse(session: GeckoSession, response: WebResponse) {
                downloads.offer(tab.identityId, tab.id, response)
            }
            override fun onCloseRequest(session: GeckoSession) {
                closeTab(tab.identityId, tab.id)
            }
            override fun onFullScreen(session: GeckoSession, fullScreen: Boolean) {
                tab.fullscreen = fullScreen
                (activity as? MainActivity)?.videoFullscreen = fullScreen
                setVideoOrientation(fullScreen)
                EventHub.emit("fullscreen", mapOf("identityId" to tab.identityId, "tabId" to tab.id, "on" to fullScreen))
            }
            override fun onCrash(session: GeckoSession) {
                android.util.Log.e("GhostLeaf", "Gecko content process crashed")
                CrashDiagnostics.record("gecko_content_process_crash")
                suspend(tab)
                EventHub.emit("tabCrashed", mapOf("identityId" to tab.identityId, "tabId" to tab.id))
            }
            override fun onKill(session: GeckoSession) {
                android.util.Log.e("GhostLeaf", "Gecko content process was killed")
                CrashDiagnostics.record("gecko_content_process_killed")
                suspend(tab)
                EventHub.emit("tabCrashed", mapOf("identityId" to tab.identityId, "tabId" to tab.id))
            }
        }
        s.mediaSessionDelegate = object : MediaSession.Delegate {
            override fun onPlay(session: GeckoSession, mediaSession: MediaSession) { tab.mediaCtl = mediaSession; tab.sessionMedia = true; syncMedia(tab) }
            override fun onPause(session: GeckoSession, mediaSession: MediaSession) { tab.mediaCtl = mediaSession; tab.sessionMedia = false; syncMedia(tab) }
            override fun onStop(session: GeckoSession, mediaSession: MediaSession) { tab.mediaCtl = null; tab.sessionMedia = false; syncMedia(tab) }
            override fun onDeactivated(session: GeckoSession, mediaSession: MediaSession) { tab.mediaCtl = null; tab.sessionMedia = false; syncMedia(tab) }
        }
        s.contentBlockingDelegate = object : ContentBlocking.Delegate {
            override fun onContentBlocked(session: GeckoSession, event: ContentBlocking.BlockEvent) {
                tab.blocked += 1
                EventHub.emit("blocked", mapOf("identityId" to tab.identityId, "tabId" to tab.id))
                changed(tab)
            }
        }
        s.permissionDelegate = object : GeckoSession.PermissionDelegate {
            override fun onContentPermissionRequest(
                session: GeckoSession, perm: GeckoSession.PermissionDelegate.ContentPermission,
            ): GeckoResult<Int>? {
                val name = permName(perm.permission)
                val origin = originOf(perm.uri)
                fun verdict(allow: Boolean): Int =
                    if (allow) GeckoSession.PermissionDelegate.ContentPermission.VALUE_ALLOW
                    else GeckoSession.PermissionDelegate.ContentPermission.VALUE_DENY
                val stored = try { ids.db.getPermission(i, origin, name) } catch (e: Exception) { null }
                if (stored != null) return GeckoResult.fromValue(verdict(stored == 1))
                // Only location and DRM can ever be granted; everything else stays blocked without a prompt.
                if (name != "geolocation" && name != "drm") {
                    EventHub.emit("permissionDenied", mapOf("identityId" to tab.identityId, "tabId" to tab.id, "origin" to origin, "perm" to name))
                    return GeckoResult.fromValue(verdict(false))
                }
                val result = GeckoResult<Int>()
                val what = if (name == "geolocation") "use your location" else "play protected (DRM) content"
                askSitePermission(tab, origin, what, listOf(name)) { allow -> result.complete(verdict(allow)) }
                return result
            }
            override fun onMediaPermissionRequest(
                session: GeckoSession, uri: String,
                video: Array<out GeckoSession.PermissionDelegate.MediaSource>?,
                audio: Array<out GeckoSession.PermissionDelegate.MediaSource>?,
                callback: GeckoSession.PermissionDelegate.MediaCallback,
            ) {
                val origin = originOf(uri)
                val front = video?.firstOrNull {
                    it.source == GeckoSession.PermissionDelegate.MediaSource.SOURCE_CAMERA && (it.name ?: "").contains("front", true)
                }
                val cam = front ?: video?.firstOrNull { it.source == GeckoSession.PermissionDelegate.MediaSource.SOURCE_CAMERA }
                val mic = audio?.firstOrNull { it.source == GeckoSession.PermissionDelegate.MediaSource.SOURCE_MICROPHONE }
                    ?: audio?.firstOrNull()
                val needed = ArrayList<String>()
                if (cam != null) needed.add("camera")
                if (mic != null) needed.add("microphone")
                if (needed.isEmpty()) { callback.reject(); return }
                fun finish(allow: Boolean) {
                    val granted = android.content.pm.PackageManager.PERMISSION_GRANTED
                    val camOk = cam == null || ctx.checkSelfPermission(android.Manifest.permission.CAMERA) == granted
                    val micOk = mic == null || ctx.checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) == granted
                    if (allow && camOk && micOk) callback.grant(cam, mic) else callback.reject()
                }
                val stored = needed.map { n -> try { ids.db.getPermission(i, origin, n) } catch (e: Exception) { null } }
                if (stored.any { it == 0 }) {
                    EventHub.emit("permissionDenied", mapOf("identityId" to tab.identityId, "tabId" to tab.id, "origin" to origin, "perm" to needed.joinToString(" and ")))
                    callback.reject()
                    return
                }
                if (stored.all { it == 1 }) { finish(true); return }
                val what = when {
                    cam != null && mic != null -> "use your camera and microphone"
                    cam != null -> "use your camera"
                    else -> "use your microphone"
                }
                askSitePermission(tab, origin, what, needed) { allow -> finish(allow) }
            }
            override fun onAndroidPermissionsRequest(
                session: GeckoSession, permissions: Array<out String>?, callback: GeckoSession.PermissionDelegate.Callback,
            ) {
                val wanted = permissions?.toList() ?: emptyList()
                val allowed = setOf(
                    android.Manifest.permission.CAMERA, android.Manifest.permission.RECORD_AUDIO,
                    android.Manifest.permission.ACCESS_FINE_LOCATION, android.Manifest.permission.ACCESS_COARSE_LOCATION,
                    android.Manifest.permission.MODIFY_AUDIO_SETTINGS,
                )
                if (wanted.isEmpty() || !allowed.containsAll(wanted)) { callback.reject(); return }
                val missing = wanted.filter { ctx.checkSelfPermission(it) != android.content.pm.PackageManager.PERMISSION_GRANTED }
                if (missing.isEmpty()) { callback.grant(); return }
                val main = activity as? MainActivity
                if (main == null) { callback.reject(); return }
                main.requestRuntimePermissions(missing.toTypedArray()) { ok -> if (ok) callback.grant() else callback.reject() }
            }
        }
    }
    private fun originOf(u: String): String = try {
        val p = Uri.parse(u)
        if (p.scheme != null && p.authority != null) p.scheme + "://" + p.authority else u
    } catch (e: Exception) { u }
    /** Native prompt for a site permission. Choices are remembered per identity, except for temporary identities. */
    private fun askSitePermission(tab: TabRecord, origin: String, what: String, names: List<String>, done: (Boolean) -> Unit) {
        val act = activity
        val ident = ids.find(tab.identityId)
        if (act == null || ident == null) { done(false); return }
        val host = try { Uri.parse(origin).host } catch (e: Exception) { null } ?: origin
        val persist = !ident.temporary
        act.runOnUiThread {
            var answered = false
            fun answer(allow: Boolean, remember: Boolean) {
                if (answered) return
                answered = true
                if (remember && persist) {
                    Io.run {
                        try { for (n in names) ids.db.setPermission(ident, origin, n, if (allow) 1 else 0) }
                        catch (e: Exception) { android.util.Log.e("GhostLeaf", "Could not remember permission", e) }
                    }
                }
                done(allow)
            }
            val labels = if (persist) arrayOf("Allow this time", "Always allow on this site", "Block", "Always block on this site")
                else arrayOf("Allow this time", "Block")
            android.app.AlertDialog.Builder(act)
                .setTitle("$host wants to $what")
                .setItems(labels) { _, which ->
                    when (which) {
                        0 -> answer(true, false)
                        1 -> if (persist) answer(true, true) else answer(false, false)
                        2 -> answer(false, false)
                        else -> answer(false, true)
                    }
                }
                .setOnCancelListener { answer(false, false) }
                .show()
        }
    }
    private fun syncMedia(tab: TabRecord) { mediaPlaying(tab.id, tab.pageMedia || tab.sessionMedia) }
    private fun mediaPlaying(tabId: String, playing: Boolean) {
        if (playing) playingTabs.add(tabId) else playingTabs.remove(tabId)
        val act = activity ?: return
        if (playing && android.os.Build.VERSION.SDK_INT >= 33 && !askedNotifications &&
            act.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
            askedNotifications = true
            try { act.requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 7110) } catch (e: Exception) { }
        }
        try {
            val intent = android.content.Intent(act, MediaPlaybackService::class.java)
            val held = pausedFrom?.let { tabs[it]?.mediaCtl }
            if (playingTabs.isNotEmpty()) {
                pausedFrom = null
                act.startForegroundService(intent.putExtra("paused", false))
            } else if (held != null) {
                act.startForegroundService(intent.putExtra("paused", true))
            } else {
                pausedFrom = null
                act.stopService(intent)
            }
        } catch (e: Exception) {
            android.util.Log.w("GhostLeaf", "Background playback service could not change state: " + e.javaClass.simpleName)
        }
    }
    /** Pause or stop buttons of the playback notification. */
    @Volatile private var pausedFrom: String? = null
    fun mediaControl(action: String) {
        if (action == "play") {
            val id = pausedFrom ?: return
            pausedFrom = null
            try { tabs[id]?.mediaCtl?.play() } catch (e: Exception) { }
            return
        }
        val wasPaused = pausedFrom
        if (action == "stop") pausedFrom = null
        for (id in playingTabs.toList()) {
            val ctl = tabs[id]?.mediaCtl ?: continue
            if (action != "stop") pausedFrom = id
            try { if (action == "stop") ctl.stop() else ctl.pause() } catch (e: Exception) { }
        }
        if (action == "stop") {
            // Stop while already paused: nothing is playing, so the notification goes away.
            if (wasPaused != null) { try { tabs[wasPaused]?.mediaCtl?.stop() } catch (e: Exception) { } }
            mediaPlaying("", false)
        }
    }
    private var askedNotifications = false
    private val playingTabs: MutableSet<String> = java.util.concurrent.ConcurrentHashMap.newKeySet()
    fun sharePage(identityId: String, tabId: String) {
        val t = owned(identityId, tabId)
        val act = activity ?: return
        val url = safeUrl(t.url)
        val send = android.content.Intent(android.content.Intent.ACTION_SEND).setType("text/plain")
            .putExtra(android.content.Intent.EXTRA_TEXT, url)
        if (t.title.isNotBlank()) send.putExtra(android.content.Intent.EXTRA_SUBJECT, t.title)
        act.startActivity(android.content.Intent.createChooser(send, "Share page"))
    }
    fun homeShortcut(identityId: String, tabId: String) {
        val t = owned(identityId, tabId)
        val act = activity ?: return
        val url = safeUrl(t.url)
        val manager = act.getSystemService(android.content.pm.ShortcutManager::class.java)
        if (manager == null || !manager.isRequestPinShortcutSupported) {
            android.widget.Toast.makeText(act, "Your launcher cannot add shortcuts", android.widget.Toast.LENGTH_SHORT).show()
            return
        }
        val label = (if (t.title.isNotBlank()) t.title else (Uri.parse(url).host ?: "Website")).take(24)
        val open = android.content.Intent(android.content.Intent.ACTION_VIEW, Uri.parse(url)).setClass(act, MainActivity::class.java)
        val info = android.content.pm.ShortcutInfo.Builder(act, "gl-" + UUID.randomUUID())
            .setShortLabel(label)
            .setIcon(android.graphics.drawable.Icon.createWithResource(act, act.applicationInfo.icon))
            .setIntent(open)
            .build()
        manager.requestPinShortcut(info, null)
    }
    fun savePdf(identityId: String, tabId: String) {
        val t = owned(identityId, tabId)
        val main = activity as? MainActivity ?: return
        val session = t.session ?: return
        val name = (if (t.title.isNotBlank()) t.title else "page").replace(Regex("[^A-Za-z0-9 ._-]"), "").trim().take(60).ifEmpty { "page" } + ".pdf"
        session.saveAsPdf().accept(
            { stream -> if (stream != null) main.savePdf(stream, name) },
            { _ -> android.widget.Toast.makeText(main, "This page could not be saved as a PDF", android.widget.Toast.LENGTH_SHORT).show() }
        )
    }
    fun printPage(identityId: String, tabId: String) {
        val t = owned(identityId, tabId)
        val main = activity as? MainActivity ?: return
        val session = t.session ?: return
        val name = (if (t.title.isNotBlank()) t.title else "page").replace(Regex("[^A-Za-z0-9 ._-]"), "").trim().take(60).ifEmpty { "page" }
        session.saveAsPdf().accept(
            { stream -> if (stream != null) main.printPdf(stream, name) },
            { _ -> android.widget.Toast.makeText(main, "This page could not be prepared for printing", android.widget.Toast.LENGTH_SHORT).show() }
        )
    }
    /** Page text size in percent, applied to every tab. */
    fun setPageZoom(percent: Int) {
        try { GeckoHost.peek()?.settings?.fontSizeFactor = percent.coerceIn(50, 200) / 100f } catch (e: Exception) { }
    }
    /** Full-screen video turns the screen sideways (following the sensor); leaving it gives control back to the device. */
    private fun setVideoOrientation(on: Boolean) {
        try {
            activity?.requestedOrientation = if (on) android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
                else android.content.pm.ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
        } catch (_: Exception) { }
    }
    fun exitFullscreen(identityId: String, tabId: String) {
        val t = owned(identityId, tabId)
        try { t.session?.exitFullScreen() } catch (e: Exception) { }
        t.fullscreen = false
        (activity as? MainActivity)?.videoFullscreen = false
        setVideoOrientation(false)
        EventHub.emit("fullscreen", mapOf("identityId" to identityId, "tabId" to tabId, "on" to false))
    }
    /** Opens a link that belongs to another app (UPI payments, app deep links, intent links) after the user agrees. */
    private fun openApp(tab: TabRecord, uri: String, source: String?) {
        val act = activity ?: return
        val now = System.currentTimeMillis()
        if (now - tab.lastAppPrompt < 3000) return
        tab.lastAppPrompt = now
        val scheme = try { Uri.parse(uri).scheme?.lowercase() ?: "" } catch (e: Exception) { "" }
        var fallback: String? = null
        val intent: android.content.Intent? = try {
            if (scheme == "intent") {
                val parsed = android.content.Intent.parseUri(uri, android.content.Intent.URI_INTENT_SCHEME)
                fallback = parsed.getStringExtra("browser_fallback_url")
                parsed.addCategory(android.content.Intent.CATEGORY_BROWSABLE)
                parsed.component = null
                parsed.selector = null
                parsed
            } else {
                android.content.Intent(android.content.Intent.ACTION_VIEW, Uri.parse(uri)).addCategory(android.content.Intent.CATEGORY_BROWSABLE)
            }
        } catch (e: Exception) { null }
        if (intent == null) return
        val site = try { Uri.parse(source ?: tab.url).host ?: "this page" } catch (e: Exception) { "this page" }
        val what = when (scheme) {
            "upi", "tez", "gpay", "phonepe", "paytmmp", "bhim" -> "a payment app"
            "market" -> "the Play Store"
            "whatsapp" -> "WhatsApp"
            "tg" -> "Telegram"
            else -> "another app"
        }
        act.runOnUiThread {
            android.app.AlertDialog.Builder(act)
                .setTitle("Open $what?")
                .setMessage("$site wants to open $what on your phone. Only continue if you started this.")
                .setPositiveButton("Open") { _, _ ->
                    try {
                        act.startActivity(intent)
                    } catch (e: Exception) {
                        val fb = fallback
                        val opened = fb != null && fb.startsWith("https://") &&
                            runCatching { navigate(tab.identityId, tab.id, fb) }.isSuccess
                        if (!opened) android.widget.Toast.makeText(act, "No app can open this link", android.widget.Toast.LENGTH_SHORT).show()
                    }
                }
                .setNegativeButton("Cancel", null)
                .show()
        }
    }
    private fun launchExternal(uri: String) {
        val act = activity ?: return
        try {
            act.startActivity(
                android.content.Intent(android.content.Intent.ACTION_VIEW, Uri.parse(uri))
                    .addCategory(android.content.Intent.CATEGORY_BROWSABLE)
            )
        } catch (e: Exception) {
            android.widget.Toast.makeText(act, "No app can open this link", android.widget.Toast.LENGTH_SHORT).show()
        }
    }
    fun isAtTop(identityId: String, tabId: String): Boolean =
        owned(identityId, tabId).scrollY <= 0.5f
    fun inInnerScroll(identityId: String, tabId: String): Boolean = owned(identityId, tabId).innerScroll
    fun clearInnerScroll(identityId: String, tabId: String) { val t = owned(identityId, tabId); t.innerScroll = false; t.innerAck = false }
    fun innerAcked(identityId: String, tabId: String): Boolean = owned(identityId, tabId).innerAck
    fun isLoading(identityId: String, tabId: String): Boolean =
        owned(identityId, tabId).loading
    /** Native GeckoView long-press menu for links, images and media. */
    private fun showWebContextMenu(
        identityId: String,
        tabId: String,
        element: GeckoSession.ContentDelegate.ContextElement,
    ) {
        val act = activity ?: return
        val link = element.linkUri?.takeIf { it.startsWith("https://") || it.startsWith("http://") }
        val media = element.srcUri?.takeIf { it.startsWith("https://") || it.startsWith("http://") }
        val image = element.type == GeckoSession.ContentDelegate.ContextElement.TYPE_IMAGE
        val actions = ArrayList<Pair<String, () -> Unit>>()
        if (link != null) {
            actions.add("Open link in new tab" to {
                // Like Chrome: the new tab opens in the background so the video you are watching keeps playing.
                open(identityId, link, switchTo = false)
                android.widget.Toast.makeText(act, "Opened in a background tab", android.widget.Toast.LENGTH_SHORT).show()
            })
            actions.add("Open link in this tab" to { navigate(identityId, tabId, link) })
            actions.add("Copy link" to {
                val cm = ctx.getSystemService(Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
                cm.setPrimaryClip(android.content.ClipData.newPlainText("Link", link))
            })
            if (link.startsWith("https://") && !GeckoHost.flag(ctx, "useTor", false)) {
                actions.add("Download link" to {
                    val raw = link.substringBefore('?').substringBefore('#').substringAfterLast('/')
                    val fileName = raw.replace(Regex("[\\\\/:*?\"<>|\\p{Cntrl}]"), "_").trim().trim('.').take(120).ifEmpty { "download" }
                    EventHub.emit("download", mapOf(
                        "identityId" to identityId, "tabId" to tabId, "token" to "", "url" to link,
                        "name" to fileName, "mime" to "", "length" to -1L, "direct" to true,
                    ))
                })
            }
            actions.add("Share link" to {
                val send = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                    type = "text/plain"; putExtra(android.content.Intent.EXTRA_TEXT, link)
                }
                act.startActivity(android.content.Intent.createChooser(send, "Share link"))
            })
        }
        if (media != null) {
            val label = if (image) "image" else "media"
            actions.add("Open $label in new tab" to { open(identityId, media) })
            actions.add("Copy $label address" to {
                val cm = ctx.getSystemService(Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
                cm.setPrimaryClip(android.content.ClipData.newPlainText("Address", media))
            })
            if (image) {
                actions.add("Download image" to {
                    // Never use Android's system DownloadManager here: it sits outside this identity's
                    // cookie jar, DNS-over-HTTPS settings and Tor routing. Hand the URL to the in-app
                    // download flow, which asks first and enforces Tor, risk and size rules.
                    if (GeckoHost.flag(ctx, "useTor", false)) {
                        android.widget.Toast.makeText(act, "Image downloads are off in Tor mode", android.widget.Toast.LENGTH_SHORT).show()
                    } else if (!media.startsWith("https://")) {
                        android.widget.Toast.makeText(act, "Only HTTPS images can be downloaded", android.widget.Toast.LENGTH_SHORT).show()
                    } else {
                        val raw = media.substringBefore('?').substringBefore('#').substringAfterLast('/')
                        val imageName = raw.replace(Regex("[\\\\/:*?\"<>|\\p{Cntrl}]"), "_").trim().trim('.').take(120).ifEmpty { "image" }
                        EventHub.emit("download", mapOf(
                            "identityId" to identityId, "tabId" to tabId, "token" to "", "url" to media,
                            "name" to imageName, "mime" to "", "length" to -1L, "direct" to true,
                        ))
                    }
                })
            }
            actions.add("Share $label" to {
                val send = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                    type = if (image) "image/*" else "text/plain"
                    putExtra(android.content.Intent.EXTRA_TEXT, media)
                }
                act.startActivity(android.content.Intent.createChooser(send, "Share $label"))
            })
        }
        if (actions.isEmpty()) return
        val heading = element.title?.takeIf { it.isNotBlank() }
            ?: element.altText?.takeIf { it.isNotBlank() }
            ?: element.linkText?.takeIf { it.isNotBlank() }
            ?: "Webpage item"
        act.runOnUiThread {
            android.app.AlertDialog.Builder(act)
                .setTitle(heading.take(100))
                .setItems(actions.map { it.first }.toTypedArray()) { _, which ->
                    try { actions[which].second.invoke() } catch (e: Exception) {
                        android.widget.Toast.makeText(act, "Action unavailable", android.widget.Toast.LENGTH_SHORT).show()
                    }
                }
                .setOnCancelListener { }
                .show()
        }
    }
    private fun permName(t: Int): String = when (t) {
        GeckoSession.PermissionDelegate.PERMISSION_GEOLOCATION -> "geolocation"
        GeckoSession.PermissionDelegate.PERMISSION_DESKTOP_NOTIFICATION -> "notifications"
        GeckoSession.PermissionDelegate.PERMISSION_PERSISTENT_STORAGE -> "storage"
        GeckoSession.PermissionDelegate.PERMISSION_AUTOPLAY_AUDIBLE -> "autoplay"
        GeckoSession.PermissionDelegate.PERMISSION_MEDIA_KEY_SYSTEM_ACCESS -> "drm"
        else -> "other"
    }
    private fun changed(tab: TabRecord) {
        if (tab.dirty) return
        tab.dirty = true
        Io.main.postDelayed({
            tab.dirty = false
            if (tabs.containsKey(tab.id)) EventHub.emit("tab", toMap(tab))
        }, 80)
    }
    private fun changedList(identityId: String) {
        EventHub.emit("tabList", mapOf("identityId" to identityId, "tabs" to tabsOf(identityId).map { toMap(it) }))
    }
    private fun persistSoon(identityId: String) {
        val i = ids.find(identityId) ?: return
        if (i.temporary) return
        if (!persistPending.add(identityId)) return
        Io.main.postDelayed({
            persistPending.remove(identityId)
            persistNow(identityId)
        }, 2500)
    }
    fun persistNow(identityId: String) {
        val i = ids.find(identityId) ?: return
        if (i.temporary || !loaded.contains(identityId)) return
        val rows = tabsOf(identityId).map { TabRow(it.id, it.url, it.title, it.pinned, selected[identityId] == it.id, it.state) }
        Io.run { if (ids.find(identityId) != null) ids.db.replaceTabs(i, rows) }
    }
    fun persistAll() {
        for (i in ids.all()) persistNow(i.id)
    }
    /** Brings the saved tabs of a permanent identity into memory (suspended). */
    fun loadRows(i: Identity, rows: List<TabRow>) {
        if (!loaded.add(i.id)) return
        for (r in rows) {
            val t = TabRecord(r.id, i.id)
            t.url = r.url; t.title = r.title; t.pinned = r.pinned; t.state = r.state
            tabs[t.id] = t
            if (r.active) selected[i.id] = t.id
        }
        if (selected[i.id] == null) tabsOf(i.id).firstOrNull()?.let { selected[i.id] = it.id }
    }
    fun markLoaded(id: String) {
        loaded.add(id)
    }
    fun isLoaded(id: String): Boolean = loaded.contains(id)
    fun open(identityId: String, url: String?, switchTo: Boolean = true): TabRecord {
        val i = ids.open(identityId)
        if (count(identityId) >= maxTabsPerIdentity) throw NativeError("LIMIT", "Too many tabs in this identity")
        val u = if (url.isNullOrBlank()) "" else safeUrl(url)
        val t = TabRecord(UUID.randomUUID().toString(), identityId)
        t.url = u
        tabs[t.id] = t
        loaded.add(identityId)
        if (switchTo || selected[identityId] == null) select(identityId, t.id)
        ids.touch(identityId)
        persistSoon(identityId)
        changedList(identityId)
        if (i.temporary) { /* nothing is written for temporary identities */ }
        return t
    }
    fun select(identityId: String, tabId: String) {
        val t = owned(identityId, tabId)
        selected[identityId] = tabId
        t.lastUsed = System.currentTimeMillis()
        for (o in tabs.values) {
            val s = o.session ?: continue
            if (o !== t && o.id !in playingTabs) { try { s.setActive(false) } catch (e: Exception) { } }
        }
        persistSoon(identityId)
    }
    private val views = HashMap<String, java.lang.ref.WeakReference<org.mozilla.geckoview.GeckoView>>()
    private val thumbs = java.util.concurrent.ConcurrentHashMap<String, ByteArray>()
    fun registerView(tabId: String, v: org.mozilla.geckoview.GeckoView) { views[tabId] = java.lang.ref.WeakReference(v) }
    fun unregisterView(tabId: String) { views.remove(tabId) }
    fun thumbOf(identityId: String, tabId: String): ByteArray? { owned(identityId, tabId); return thumbs[tabId] }
    /** Takes a small picture of the visible tab for the tab switcher. Kept in memory only, never written to disk. */
    fun captureThumb(identityId: String, tabId: String, done: () -> Unit) {
        owned(identityId, tabId)
        val v = views[tabId]?.get()
        if (v == null) { done(); return }
        try {
            v.capturePixels().accept(
                { bmp ->
                    try {
                        if (bmp != null && bmp.width > 0 && bmp.height > 0) {
                            val w = 360
                            val h = (bmp.height * (w.toFloat() / bmp.width.toFloat())).toInt().coerceAtLeast(1)
                            val small = android.graphics.Bitmap.createScaledBitmap(bmp, w, h, true)
                            val out = java.io.ByteArrayOutputStream()
                            small.compress(android.graphics.Bitmap.CompressFormat.JPEG, 70, out)
                            thumbs[tabId] = out.toByteArray()
                        }
                    } catch (e: Exception) { }
                    done()
                },
                { _ -> done() }
            )
        } catch (e: Exception) { done() }
    }
    fun setDesktopMode(identityId: String, tabId: String, enabled: Boolean) {
        val tab = owned(identityId, tabId)
        if (tab.desktopMode != enabled) toggleDesktopMode(identityId, tabId)
    }
    /** A tab that is playing sound or video stays awake after its view is gone, so playback never pauses. */
    fun keepAlive(tabId: String) {
        val t = tabs[tabId] ?: return
        if (t.pageMedia || t.sessionMedia) { try { t.session?.setActive(true) } catch (e: Exception) { } }
    }
    /** Called by the platform view when a tab becomes visible. */
    fun activate(identityId: String, tabId: String): GeckoSession {
        val t = owned(identityId, tabId)
        val s = ensureSession(t)
        t.lastUsed = System.currentTimeMillis()
        s.setActive(true)
        return s
    }
    fun deactivateIdentity(identityId: String) {
        for (t in tabsOf(identityId)) t.session?.let { try { it.setActive(false) } catch (e: Exception) { } }
    }
    fun navigate(identityId: String, tabId: String, url: String) {
        val t = owned(identityId, tabId)
        val u = safeUrl(url)
        val s = ensureSession(t)
        t.url = u
        s.loadUri(u)
        ids.touch(identityId)
        changed(t)
    }
    fun approveNavigationOnce(identityId: String, tabId: String, url: String) {
        val t = owned(identityId, tabId)
        val u = safeUrl(url)
        t.approvedOnceUrl = u
        navigate(identityId, tabId, u)
    }
    fun back(identityId: String, tabId: String) { owned(identityId, tabId).session?.goBack() }
    fun forward(identityId: String, tabId: String) { owned(identityId, tabId).session?.goForward() }
    fun reload(identityId: String, tabId: String) { owned(identityId, tabId).session?.reload() }
    fun stop(identityId: String, tabId: String) { owned(identityId, tabId).session?.stop() }
    fun pin(identityId: String, tabId: String, pinned: Boolean) {
        owned(identityId, tabId).pinned = pinned
        persistSoon(identityId)
        changedList(identityId)
    }
    private class ClosedTab(val url: String, val title: String)
    private val closedTabs = HashMap<String, ArrayList<ClosedTab>>()
    fun recentlyClosed(identityId: String): List<Map<String, Any?>> =
        (closedTabs[identityId] ?: ArrayList<ClosedTab>()).map { mapOf("url" to it.url, "title" to it.title) }
    fun reopenClosed(identityId: String, index: Int): Map<String, Any?> {
        val list = closedTabs[identityId] ?: return emptyMap()
        if (index < 0 || index >= list.size) return emptyMap()
        val c = list.removeAt(index)
        val t = open(identityId, c.url, true)
        return mapOf("id" to t.id)
    }
    fun forgetClosedTabs() { closedTabs.clear() }
    fun closeTab(identityId: String, tabId: String) {
        val t = tabs[tabId] ?: return
        if (t.identityId != identityId) return
        if (t.url.isNotBlank() && !t.url.startsWith("about:") && ids.find(identityId)?.temporary == false) {
            val list = closedTabs.getOrPut(identityId) { ArrayList() }
            list.add(0, ClosedTab(t.url, t.title))
            while (list.size > 15) list.removeAt(list.size - 1)
        }
        tabs.remove(tabId)
        thumbs.remove(tabId)
        t.pageMedia = false
        t.sessionMedia = false
        playingTabs.remove(tabId)
        try { t.session?.close() } catch (e: Exception) { }
        t.session = null
        if (selected[identityId] == tabId) {
            val rest = tabsOf(identityId)
            if (rest.isEmpty()) selected.remove(identityId) else selected[identityId] = rest.last().id
        }
        persistSoon(identityId)
        changedList(identityId)
        val i = ids.find(identityId)
        if (i != null && i.temporary && tabsOf(identityId).isEmpty() && (i.closePolicy == "lastTab" || i.closePolicy == "oneTime")) {
            ids.destroy(i, "last tab closed")
        }
    }
    fun closeAllOf(identityId: String) {
        closedTabs.remove(identityId)
        for (t in tabsOf(identityId)) thumbs.remove(t.id)
        for (t in tabsOf(identityId)) {
            tabs.remove(t.id)
            try { t.session?.close() } catch (e: Exception) { }
            t.session = null
        }
        selected.remove(identityId)
        loaded.remove(identityId)
    }
    private fun onIdentityLocked(identityId: String) {
        persistNow(identityId)
        deactivateIdentity(identityId)
    }
    /** Panic / lock-all: persists, then frees every session of permanent identities (state stays encrypted on disk). */
    fun releaseAllPermanent() {
        forgetClosedTabs()
        thumbs.clear()
        persistAll()
        for (t in tabs.values.toList()) {
            if (ids.find(t.identityId)?.temporary == false) suspend(t)
        }
    }
    fun liveSessionCount(): Int = tabs.values.count { it.session != null }
    fun contextOf(identityId: String, tabId: String): String? = tabs[tabId]?.session?.settings?.contextId
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Util.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Prompts.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.app.Activity
import android.app.AlertDialog
import android.app.DatePickerDialog
import android.app.TimePickerDialog
import android.content.Intent
import android.net.Uri
import android.text.InputType
import android.view.ViewGroup
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession.PromptDelegate
import java.util.Calendar

/**
 * Native versions of the dialogs a web page can ask for: JavaScript alert/confirm/prompt, sign-in, date and colour
 * pickers, the share sheet and file upload. Every dialog names the site that asked, and a page that opens several in a
 * row is muted for a few seconds so it cannot trap the user in a loop.
 */
object WebDialogs {
    private val recent = HashMap<String, ArrayList<Long>>()

    private fun <T> GeckoResult<T>.finish(value: T) {
        try { complete(value) } catch (e: IllegalStateException) { /* already answered */ }
    }
    private fun hostOf(url: String): String = try { Uri.parse(url).host ?: "" } catch (e: Exception) { "" }
    private fun heading(url: String, what: String): String {
        val h = hostOf(url)
        return if (h.isEmpty()) what else "$h $what"
    }
    private fun ok(act: Activity?): Boolean = act != null && !act.isFinishing && !act.isDestroyed
    /** True when this site has already opened three dialogs in the last ten seconds. */
    private fun flooded(url: String): Boolean {
        val key = hostOf(url)
        val now = System.currentTimeMillis()
        val list = recent.getOrPut(key) { ArrayList() }
        list.removeAll { now - it > 10000 }
        if (list.size >= 3) return true
        list.add(now)
        if (recent.size > 50) recent.keys.filter { recent[it]?.isEmpty() != false }.forEach { recent.remove(it) }
        return false
    }

    fun alert(actOrNull: Activity?, url: String, prompt: PromptDelegate.AlertPrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null || flooded(url)) { result.finish(prompt.dismiss()); return result }
        AlertDialog.Builder(act).setTitle(heading(url, "says")).setMessage(prompt.message ?: "")
            .setPositiveButton("OK") { _, _ -> result.finish(prompt.dismiss()) }
            .setOnCancelListener { result.finish(prompt.dismiss()) }
            .show()
        return result
    }

    fun button(actOrNull: Activity?, url: String, prompt: PromptDelegate.ButtonPrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null || flooded(url)) { result.finish(prompt.dismiss()); return result }
        AlertDialog.Builder(act).setTitle(heading(url, "asks")).setMessage(prompt.message ?: "")
            .setPositiveButton("OK") { _, _ -> result.finish(prompt.confirm(PromptDelegate.ButtonPrompt.Type.POSITIVE)) }
            .setNegativeButton("Cancel") { _, _ -> result.finish(prompt.confirm(PromptDelegate.ButtonPrompt.Type.NEGATIVE)) }
            .setOnCancelListener { result.finish(prompt.dismiss()) }
            .show()
        return result
    }

    fun text(actOrNull: Activity?, url: String, prompt: PromptDelegate.TextPrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null || flooded(url)) { result.finish(prompt.dismiss()); return result }
        val input = EditText(act)
        input.setText(prompt.defaultValue ?: "")
        input.setSingleLine(true)
        AlertDialog.Builder(act).setTitle(heading(url, "asks")).setMessage(prompt.message ?: "").setView(input)
            .setPositiveButton("OK") { _, _ -> result.finish(prompt.confirm(input.text.toString())) }
            .setNegativeButton("Cancel") { _, _ -> result.finish(prompt.dismiss()) }
            .setOnCancelListener { result.finish(prompt.dismiss()) }
            .show()
        return result
    }

    /** HTTP sign-in box. The page cannot read what you type; it goes straight to the network layer. */
    fun auth(actOrNull: Activity?, url: String, prompt: PromptDelegate.AuthPrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null) { result.finish(prompt.dismiss()); return result }
        val options = prompt.authOptions
        val onlyPassword = (options.flags and PromptDelegate.AuthPrompt.AuthOptions.Flags.ONLY_PASSWORD) != 0
        val pad = (16 * act.resources.displayMetrics.density).toInt()
        val box = LinearLayout(act)
        box.orientation = LinearLayout.VERTICAL
        box.setPadding(pad, pad / 2, pad, 0)
        val user = EditText(act)
        user.hint = "Username"
        user.setSingleLine(true)
        user.inputType = InputType.TYPE_CLASS_TEXT
        user.setText(options.username ?: "")
        val pass = EditText(act)
        pass.hint = "Password"
        pass.setSingleLine(true)
        pass.inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
        pass.setText(options.password ?: "")
        if (!onlyPassword) box.addView(user, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT))
        box.addView(pass, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT))
        val where = hostOf(options.uri ?: url)
        val insecure = (options.uri ?: url).startsWith("http://", true)
        val message = (prompt.message ?: "") + (if (insecure) "\n\nThis connection is not encrypted. The password could be seen by others on the network." else "")
        AlertDialog.Builder(act).setTitle(if (where.isEmpty()) "Sign in" else "Sign in to $where").setMessage(message).setView(box)
            .setPositiveButton("Sign in") { _, _ ->
                if (onlyPassword) result.finish(prompt.confirm(pass.text.toString()))
                else result.finish(prompt.confirm(user.text.toString(), pass.text.toString()))
            }
            .setNegativeButton("Cancel") { _, _ -> result.finish(prompt.dismiss()) }
            .setOnCancelListener { result.finish(prompt.dismiss()) }
            .show()
        return result
    }

    fun repost(actOrNull: Activity?, prompt: PromptDelegate.RepostConfirmPrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null) { result.finish(prompt.dismiss()); return result }
        AlertDialog.Builder(act).setTitle("Resend form data?")
            .setMessage("To show this page again, the form you sent has to be sent again. This may repeat an action such as a payment or a post.")
            .setPositiveButton("Resend") { _, _ -> result.finish(prompt.confirm(AllowOrDeny.ALLOW)) }
            .setNegativeButton("Cancel") { _, _ -> result.finish(prompt.confirm(AllowOrDeny.DENY)) }
            .setOnCancelListener { result.finish(prompt.dismiss()) }
            .show()
        return result
    }

    private fun parts(value: String?, regex: String): List<Int>? {
        if (value.isNullOrEmpty()) return null
        val m = Regex(regex).find(value) ?: return null
        return m.groupValues.drop(1).mapNotNull { it.toIntOrNull() }
    }

    fun dateTime(actOrNull: Activity?, prompt: PromptDelegate.DateTimePrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null) { result.finish(prompt.dismiss()); return result }
        val now = Calendar.getInstance()
        val d = parts(prompt.defaultValue, "(\\d{4})-(\\d{2})(?:-(\\d{2}))?")
        val t = parts(prompt.defaultValue, "(?:T|^)(\\d{2}):(\\d{2})")
        var year = d?.getOrNull(0) ?: now.get(Calendar.YEAR)
        var month = (d?.getOrNull(1) ?: (now.get(Calendar.MONTH) + 1)) - 1
        var day = d?.getOrNull(2) ?: now.get(Calendar.DAY_OF_MONTH)
        val hour = t?.getOrNull(0) ?: now.get(Calendar.HOUR_OF_DAY)
        val minute = t?.getOrNull(1) ?: now.get(Calendar.MINUTE)
        fun two(n: Int) = String.format("%02d", n)
        fun pickTime(prefix: String) {
            val dialog = TimePickerDialog(act, { _, h, m -> result.finish(prompt.confirm(prefix + two(h) + ":" + two(m))) }, hour, minute, true)
            dialog.setOnCancelListener { result.finish(prompt.dismiss()) }
            dialog.show()
        }
        fun pickDate(then: (String) -> Unit) {
            val dialog = DatePickerDialog(act, { _, y, m, dd -> then(String.format("%04d-%02d-%02d", y, m + 1, dd)) }, year, month, day)
            val min = parts(prompt.minValue, "(\\d{4})-(\\d{2})-(\\d{2})")
            val max = parts(prompt.maxValue, "(\\d{4})-(\\d{2})-(\\d{2})")
            try {
                if (min != null && min.size == 3) dialog.datePicker.minDate = Calendar.getInstance().apply { clear(); set(min[0], min[1] - 1, min[2]) }.timeInMillis
                if (max != null && max.size == 3) dialog.datePicker.maxDate = Calendar.getInstance().apply { clear(); set(max[0], max[1] - 1, max[2]) }.timeInMillis
            } catch (e: Exception) { /* ignore bad limits */ }
            dialog.setOnCancelListener { result.finish(prompt.dismiss()) }
            dialog.show()
        }
        when (prompt.type) {
            PromptDelegate.DateTimePrompt.Type.DATE -> pickDate { result.finish(prompt.confirm(it)) }
            PromptDelegate.DateTimePrompt.Type.MONTH -> pickDate { result.finish(prompt.confirm(it.substring(0, 7))) }
            PromptDelegate.DateTimePrompt.Type.TIME -> pickTime("")
            PromptDelegate.DateTimePrompt.Type.DATETIME_LOCAL -> pickDate { date -> pickTime(date + "T") }
            else -> result.finish(prompt.dismiss())
        }
        return result
    }

    private val colours = listOf(
        "Black" to "#000000", "White" to "#ffffff", "Red" to "#e53935", "Orange" to "#fb8c00", "Yellow" to "#fdd835",
        "Green" to "#43a047", "Teal" to "#00897b", "Blue" to "#1e88e5", "Purple" to "#8e24aa", "Pink" to "#d81b60", "Grey" to "#757575"
    )
    fun colour(actOrNull: Activity?, prompt: PromptDelegate.ColorPrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null) { result.finish(prompt.dismiss()); return result }
        AlertDialog.Builder(act).setTitle("Choose a colour")
            .setItems(colours.map { it.first as CharSequence }.toTypedArray()) { _, which -> result.finish(prompt.confirm(colours[which].second)) }
            .setOnCancelListener { result.finish(prompt.dismiss()) }
            .show()
        return result
    }

    /** The web Share API: hands the text or link to Android's own share sheet. */
    fun share(actOrNull: Activity?, prompt: PromptDelegate.SharePrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val act = actOrNull?.takeIf { ok(it) }
        if (act == null) { result.finish(prompt.dismiss()); return result }
        try {
            val body = listOfNotNull(prompt.text, prompt.uri).filter { it.isNotBlank() }.joinToString("\n")
            val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, body)
            if (!prompt.title.isNullOrBlank()) send.putExtra(Intent.EXTRA_SUBJECT, prompt.title)
            act.startActivity(Intent.createChooser(send, null))
            result.finish(prompt.confirm(PromptDelegate.SharePrompt.Result.SUCCESS))
        } catch (e: Exception) {
            result.finish(prompt.confirm(PromptDelegate.SharePrompt.Result.FAILURE))
        }
        return result
    }

    /** File upload: opens Android's file chooser and hands the chosen files to the page. */
    fun file(actOrNull: Activity?, prompt: PromptDelegate.FilePrompt): GeckoResult<PromptDelegate.PromptResponse> {
        val result = GeckoResult<PromptDelegate.PromptResponse>()
        val main = actOrNull as? MainActivity
        if (main == null || !ok(main)) { result.finish(prompt.dismiss()); return result }
        val multiple = prompt.type == PromptDelegate.FilePrompt.Type.MULTIPLE
        val mimes = (prompt.mimeTypes ?: emptyArray<String>()).filter { it.contains("/") }.toTypedArray()
        val wantsCapture = try { prompt.capture != PromptDelegate.FilePrompt.Capture.NONE } catch (e: Exception) { false }
        val mediaOnly = mimes.isNotEmpty() && mimes.all { it.startsWith("image/") || it.startsWith("video/") }
        if (wantsCapture && mediaOnly) {
            val video = mimes.none { it.startsWith("image/") }
            main.capture(video) { uri ->
                if (uri == null) result.finish(prompt.dismiss()) else result.finish(prompt.confirm(main, uri))
            }
            return result
        }
        main.pickFiles(mimes, multiple) { uris ->
            if (uris.isEmpty()) result.finish(prompt.dismiss())
            else if (multiple) result.finish(prompt.confirm(main, uris.toTypedArray()))
            else result.finish(prompt.confirm(main, uris[0]))
        }
        return result
    }
}
GHOSTLEAF_EOF
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/QrScanActivity.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.FrameLayout
import android.widget.Toast
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.MultiFormatReader
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.common.HybridBinarizer
import java.util.concurrent.Executors
/** Full-screen QR scanner. Decodes on the phone only; nothing is stored or sent anywhere. */
class QrScanActivity : FragmentActivity() {
    private lateinit var preview: PreviewView
    private val worker = Executors.newSingleThreadExecutor()
    @Volatile private var finished = false
    private val reader = MultiFormatReader().apply {
        setHints(mapOf(
            DecodeHintType.POSSIBLE_FORMATS to listOf(BarcodeFormat.QR_CODE),
            DecodeHintType.TRY_HARDER to true,
        ))
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        preview = PreviewView(this)
        val root = FrameLayout(this)
        root.addView(preview, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        val cancel = Button(this)
        cancel.text = "Cancel"
        cancel.setOnClickListener { finish() }
        val lp = FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL)
        lp.bottomMargin = 120
        root.addView(cancel, lp)
        setContentView(root)
        if (checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) startCamera()
        else requestPermissions(arrayOf(Manifest.permission.CAMERA), 1)
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            startCamera()
        } else {
            Toast.makeText(this, "Camera permission is needed to scan", Toast.LENGTH_SHORT).show()
            finish()
        }
    }
    private fun startCamera() {
        val future = ProcessCameraProvider.getInstance(this)
        future.addListener({
            try {
                val provider = future.get()
                val view = Preview.Builder().build()
                view.setSurfaceProvider(preview.surfaceProvider)
                val analysis = ImageAnalysis.Builder().setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST).build()
                analysis.setAnalyzer(worker) { image -> scan(image) }
                provider.unbindAll()
                provider.bindToLifecycle(this, CameraSelector.DEFAULT_BACK_CAMERA, view, analysis)
            } catch (e: Exception) {
                Toast.makeText(this, "The camera could not be started", Toast.LENGTH_SHORT).show()
                finish()
            }
        }, ContextCompat.getMainExecutor(this))
    }
    private fun scan(image: ImageProxy) {
        try {
            if (finished) return
            val plane = image.planes[0]
            val buf = plane.buffer
            val data = ByteArray(buf.remaining())
            buf.get(data)
            val rowStride = plane.rowStride
            val source = PlanarYUVLuminanceSource(data, rowStride, image.height, 0, 0, image.width, image.height, false)
            val result = reader.decodeWithState(BinaryBitmap(HybridBinarizer(source)))
            val text = result.text
            if (!text.isNullOrEmpty() && !finished) {
                finished = true
                runOnUiThread {
                    setResult(RESULT_OK, Intent().putExtra("text", text))
                    finish()
                }
            }
        } catch (e: Exception) {
            // no code in this frame
        } finally {
            try { reader.reset() } catch (e: Exception) { }
            image.close()
        }
    }
    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/MediaPlaybackService.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/MediaPlaybackService.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/**
 * Keeps GhostLeaf alive while a page is playing audio or video and the app is in the background.
 * The notification never shows the page title or address.
 */
object MediaBus {
    @Volatile var handler: ((String) -> Unit)? = null
}
class MediaPlaybackService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null
    private var paused = false
    private fun action(name: String, label: String): Notification.Action {
        val pi = PendingIntent.getService(
            this, name.hashCode(), Intent(this, MediaPlaybackService::class.java).setAction(name),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        return Notification.Action.Builder(android.graphics.drawable.Icon.createWithResource(this, applicationInfo.icon), label, pi).build()
    }
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val act = intent?.action
        if (intent != null && intent.hasExtra("paused")) paused = intent.getBooleanExtra("paused", false)
        if (act == "gl.pause" || act == "gl.stop" || act == "gl.play") {
            val h = MediaBus.handler
            if (h == null) {
                // The app was restarted and nothing is playing any more: drop the stale notification.
                stopForeground(true)
                stopSelf()
                return START_NOT_STICKY
            }
            Io.ui { h(if (act == "gl.stop") "stop" else if (act == "gl.play") "play" else "pause") }
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel("media", "Media playback", NotificationManager.IMPORTANCE_LOW))
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val note = Notification.Builder(this, "media")
            .setContentTitle("GhostLeaf")
            .setContentText(if (paused) "Paused" else "Playing media")
            .addAction(if (paused) action("gl.play", "Play") else action("gl.pause", "Pause"))
            .addAction(action("gl.stop", "Stop"))
            .setSmallIcon(applicationInfo.icon)
            .setContentIntent(open)
            .setOngoing(true)
            .build()
        try {
            if (Build.VERSION.SDK_INT >= 29) startForeground(4711, note, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
            else startForeground(4711, note)
        } catch (e: Exception) {
            stopSelf()
        }
        return START_NOT_STICKY
    }
}
GHOSTLEAF_EOF
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/Util.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.Executors
/** Background executor for database, crypto and file work. Gecko and view calls stay on the main thread. */
object Io {
    private val pool = Executors.newFixedThreadPool(3)
    val main = Handler(Looper.getMainLooper())
    fun run(block: () -> Unit) {
        pool.execute {
            try {
                block()
            } catch (e: Exception) {
                CrashDiagnostics.record("background_task_failed", e)
            }
        }
    }
    fun ui(block: () -> Unit) {
        if (Looper.myLooper() == Looper.getMainLooper()) block() else main.post(block)
    }
}
/** Raised by native code for an expected failure. [code] is shown to Dart as a stable machine-readable string. */
class NativeError(val code: String, message: String) : Exception(message)
/** Every method of the identity, tabs, security, privacy and browser channels answers with {ok, data} or {ok:false, code, message}. */
object Reply {
    fun ok(r: MethodChannel.Result, data: Any? = null) {
        r.success(hashMapOf("ok" to true, "data" to data))
    }
    fun fail(r: MethodChannel.Result, code: String, message: String) {
        r.success(hashMapOf("ok" to false, "code" to code, "message" to message))
    }
    /** Runs [block] on the background executor and answers on the main thread. */
    fun io(r: MethodChannel.Result, block: () -> Any?) {
        Io.run {
            val out: Any? = try {
                hashMapOf("ok" to true, "data" to block())
            } catch (e: NativeError) {
                hashMapOf("ok" to false, "code" to e.code, "message" to (e.message ?: ""))
            } catch (e: Exception) {
                hashMapOf("ok" to false, "code" to "NATIVE_ERROR", "message" to (e.message ?: e.javaClass.simpleName))
            }
            Io.ui { r.success(out) }
        }
    }
    /** Runs [block] on the main thread (Gecko calls) and answers with its value. */
    fun ui(r: MethodChannel.Result, block: () -> Any?) {
        Io.ui {
            try {
                ok(r, block())
            } catch (e: NativeError) {
                fail(r, e.code, e.message ?: "")
            } catch (e: Exception) {
                fail(r, "NATIVE_ERROR", e.message ?: e.javaClass.simpleName)
            }
        }
    }
}
/** One stream to Dart for everything that happens without being asked (page state, locks, downloads). */
object EventHub : EventChannel.StreamHandler {
    @Volatile
    private var sink: EventChannel.EventSink? = null
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }
    override fun onCancel(arguments: Any?) {
        sink = null
    }
    fun emit(type: String, data: Map<String, Any?> = emptyMap()) {
        val m = HashMap<String, Any?>(data)
        m["type"] = type
        Io.ui { sink?.success(m) }
    }
}
fun jsonToList(json: String): List<Map<String, Any?>> {
    val arr = JSONArray(json)
    val out = ArrayList<Map<String, Any?>>(arr.length())
    for (i in 0 until arr.length()) {
        val o = arr.getJSONObject(i)
        val m = HashMap<String, Any?>()
        val it = o.keys()
        while (it.hasNext()) {
            val k = it.next()
            m[k] = o.get(k)
        }
        out.add(m)
    }
    return out
}
fun jsonToMap(o: JSONObject): Map<String, Any?> {
    val m = HashMap<String, Any?>()
    val it = o.keys()
    while (it.hasNext()) {
        val k = it.next()
        val v = o.get(k)
        m[k] = when (v) {
            is JSONObject -> jsonToMap(v)
            is JSONArray -> (0 until v.length()).map { i ->
                val e = v.get(i)
                if (e is JSONObject) jsonToMap(e) else if (e == JSONObject.NULL) null else e
            }
            JSONObject.NULL -> null
            else -> v
        }
    }
    return m
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/kotlin/com/ghostleaf/ghostleaf/VaultManager.kt)"
cat > android/app/src/main/kotlin/com/ghostleaf/ghostleaf/VaultManager.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import android.content.Context
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedOutputStream
import java.io.ByteArrayOutputStream
import java.io.DataInputStream
import java.io.DataOutputStream
import java.io.EOFException
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.nio.ByteBuffer
import java.security.KeyStore
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec
class HashMismatchException : IOException("SHA-256 mismatch")
/**
 * Encrypted download vault.
 *
 * Envelope encryption: every file gets a random 256-bit data key. The data key is wrapped by a master key
 * that lives in the Android Keystore (StrongBox when available) and never leaves it. File contents are
 * sealed in 1 MiB AES-256-GCM chunks whose additional data binds file id, chunk index and "last chunk"
 * flag, so chunks cannot be reordered, dropped or truncated undetected. The index (names, sizes, hashes)
 * is encrypted with the master key as well, so file names are not readable from disk.
 */
class VaultManager(private val ctx: Context) {
    companion object {
        private const val ALIAS = "ghostleaf_vault_master_v1"
        private const val CHUNK = 1 shl 20
        private const val TAG_BITS = 128
        private val MAGIC = byteArrayOf(0x47, 0x4C, 0x56, 0x32) // "GLV2"
    }
    private val dir = File(ctx.filesDir, "vault").apply { mkdirs() }
    private val indexFile = File(dir, "index.bin")
    private val lock = Any()
    private val rng = SecureRandom()
    private fun masterKey(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                return generate(true)
            } catch (e: Exception) {
            }
        }
        return generate(false)
    }
    private fun generate(strongBox: Boolean): SecretKey {
        val b = KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) b.setIsStrongBoxBacked(true)
        val g = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        g.init(b.build())
        return g.generateKey()
    }
    private fun seal(plain: ByteArray, aad: ByteArray): ByteArray {
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE, masterKey())
        c.updateAAD(aad)
        val ct = c.doFinal(plain)
        return c.iv + ct
    }
    private fun unseal(blob: ByteArray, aad: ByteArray): ByteArray {
        if (blob.size < 12 + 16) throw IOException("corrupt blob")
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.DECRYPT_MODE, masterKey(), GCMParameterSpec(TAG_BITS, blob.copyOfRange(0, 12)))
        c.updateAAD(aad)
        return c.doFinal(blob.copyOfRange(12, blob.size))
    }
    @Volatile private var indexUnreadable = false
    private fun readIndex(): JSONArray {
        if (!indexFile.exists()) { indexUnreadable = false; return JSONArray() }
        return try {
            val a = JSONArray(String(unseal(indexFile.readBytes(), "index".toByteArray()), Charsets.UTF_8))
            indexUnreadable = false
            a
        } catch (e: Exception) {
            // Never treat an unreadable index as an empty one: writing over it would orphan every vault file.
            indexUnreadable = true
            CrashDiagnostics.record("vault_index_unreadable", e)
            JSONArray()
        }
    }
    private fun writeIndex(arr: JSONArray) {
        if (indexUnreadable) throw IOException("The vault index could not be read just now. Nothing was changed. Try again.")
        val tmp = File(dir, "index.tmp")
        tmp.writeBytes(seal(arr.toString().toByteArray(Charsets.UTF_8), "index".toByteArray()))
        if (!tmp.renameTo(indexFile)) {
            indexFile.delete()
            tmp.renameTo(indexFile)
        }
    }
    fun listJson(): String = synchronized(lock) { readIndex().toString() }
    private fun find(id: String): JSONObject? {
        val a = readIndex()
        for (i in 0 until a.length()) {
            val o = a.getJSONObject(i)
            if (o.getString("id") == id) return o
        }
        return null
    }
    private fun aad(id: String, index: Long, last: Boolean): ByteArray {
        val idb = id.toByteArray(Charsets.UTF_8)
        val bb = ByteBuffer.allocate(idb.size + 9)
        bb.put(idb)
        bb.putLong(index)
        bb.put((if (last) 1 else 0).toByte())
        return bb.array()
    }
    private fun readFully(ins: InputStream, buf: ByteArray): Int {
        var n = 0
        while (n < buf.size) {
            val r = ins.read(buf, n, buf.size - n)
            if (r < 0) break
            n += r
        }
        return n
    }
    private fun writeChunk(o: DataOutputStream, key: SecretKeySpec, id: String, idx: Long, last: Boolean, plain: ByteArray, n: Int) {
        val nonce = ByteArray(12)
        ByteBuffer.wrap(nonce).putLong(4, idx)
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE, key, GCMParameterSpec(TAG_BITS, nonce))
        c.updateAAD(aad(id, idx, last))
        val ct = c.doFinal(plain, 0, n)
        o.writeByte(if (last) 1 else 0)
        o.writeInt(ct.size)
        o.write(nonce)
        o.write(ct)
    }
    /** Encrypts [src] into the vault, deletes it, returns the index entry as JSON. */
    fun importFile(srcPath: String, name: String, mime: String, expectedSha256: String): String {
        val src = File(srcPath)
        if (!src.isFile) throw IOException("source missing")
        val id = UUID.randomUUID().toString()
        val out = File(dir, "$id.glv")
        val tmp = File(dir, "$id.part")
        val md = MessageDigest.getInstance("SHA-256")
        val dataKey = ByteArray(32).also { rng.nextBytes(it) }
        var total = 0L
        try {
            DataOutputStream(BufferedOutputStream(FileOutputStream(tmp), 1 shl 16)).use { o ->
                o.write(MAGIC)
                val wrapped = seal(dataKey, id.toByteArray(Charsets.UTF_8))
                o.writeShort(wrapped.size)
                o.write(wrapped)
                val key = SecretKeySpec(dataKey, "AES")
                FileInputStream(src).use { ins ->
                    var cur = ByteArray(CHUNK)
                    var nxt = ByteArray(CHUNK)
                    var curN = readFully(ins, cur)
                    var idx = 0L
                    while (true) {
                        val nxtN = if (curN == CHUNK) readFully(ins, nxt) else 0
                        val last = nxtN <= 0
                        md.update(cur, 0, curN)
                        total += curN
                        writeChunk(o, key, id, idx, last, cur, curN)
                        if (last) break
                        val t = cur; cur = nxt; nxt = t
                        curN = nxtN
                        idx++
                    }
                }
            }
            val hash = md.digest().joinToString("") { "%02x".format(it) }
            if (expectedSha256.isNotEmpty() && !expectedSha256.equals(hash, ignoreCase = true)) {
                throw HashMismatchException()
            }
            if (!tmp.renameTo(out)) throw IOException("rename failed")
            val entry = JSONObject()
                .put("id", id)
                .put("name", name)
                .put("mime", mime)
                .put("size", total)
                .put("sha256", hash)
                .put("added", System.currentTimeMillis())
            synchronized(lock) {
                val arr = readIndex()
                arr.put(entry)
                writeIndex(arr)
            }
            src.delete()
            return entry.toString()
        } catch (e: Exception) {
            tmp.delete()
            out.delete()
            if (e is HashMismatchException) src.delete()
            throw e
        } finally {
            dataKey.fill(0)
        }
    }
    private fun decryptTo(id: String, sink: OutputStream) {
        val file = File(dir, "$id.glv")
        DataInputStream(file.inputStream().buffered()).use { ins ->
            val magic = ByteArray(4)
            ins.readFully(magic)
            if (!magic.contentEquals(MAGIC)) throw IOException("not a vault file")
            val wrapped = ByteArray(ins.readUnsignedShort())
            ins.readFully(wrapped)
            val dataKey = unseal(wrapped, id.toByteArray(Charsets.UTF_8))
            try {
                val key = SecretKeySpec(dataKey, "AES")
                var idx = 0L
                while (true) {
                    val last = try {
                        ins.readUnsignedByte() == 1
                    } catch (e: EOFException) {
                        throw IOException("vault file truncated")
                    }
                    val len = ins.readInt()
                    if (len < 16 || len > CHUNK + 16) throw IOException("corrupt chunk")
                    val nonce = ByteArray(12)
                    ins.readFully(nonce)
                    val ct = ByteArray(len)
                    ins.readFully(ct)
                    val c = Cipher.getInstance("AES/GCM/NoPadding")
                    c.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(TAG_BITS, nonce))
                    c.updateAAD(aad(id, idx, last))
                    sink.write(c.doFinal(ct))
                    if (last) break
                    idx++
                }
            } finally {
                dataKey.fill(0)
            }
        }
        sink.flush()
    }
    fun exportTo(id: String, sink: OutputStream) {
        synchronized(lock) { if (find(id) == null) throw IOException("unknown entry") }
        decryptTo(id, sink)
    }
    private fun blobName(name: String): String {
        if (!Regex("^[a-z]{1,16}$").matches(name)) throw IOException("bad blob name")
        return name
    }
    fun blobGet(name: String): String = synchronized(lock) {
        val f = File(dir, blobName(name) + ".blob")
        // A file that exists but cannot be read is an error, never "empty": empty would get saved over it.
        if (!f.exists()) "" else String(unseal(f.readBytes(), ("blob:" + name).toByteArray()), Charsets.UTF_8)
    }
    fun blobPut(name: String, json: String) {
        synchronized(lock) {
            val f = File(dir, blobName(name) + ".blob")
            val tmp = File(dir, name + ".btmp")
            tmp.writeBytes(seal(json.toByteArray(Charsets.UTF_8), ("blob:" + name).toByteArray()))
            if (!tmp.renameTo(f)) {
                f.delete()
                tmp.renameTo(f)
            }
        }
    }
    private class LimitedSink(private val max: Int) : ByteArrayOutputStream() {
        override fun write(b: ByteArray, off: Int, len: Int) {
            if (size() + len > max) throw IOException("too large")
            super.write(b, off, len)
        }
    }
    /** Decrypts a vault file into memory for in-app preview. Refuses anything above [maxBytes]. */
    fun readEntry(id: String, maxBytes: Int): ByteArray {
        synchronized(lock) { if (find(id) == null) throw IOException("unknown entry") }
        val sink = LimitedSink(maxBytes)
        decryptTo(id, sink)
        return sink.toByteArray()
    }
    fun entryName(id: String): String = synchronized(lock) { find(id)?.optString("name") ?: "file" }
    fun entryMime(id: String): String = synchronized(lock) { find(id)?.optString("mime") ?: "application/octet-stream" }
    fun delete(id: String) {
        synchronized(lock) {
            val arr = readIndex()
            val keep = JSONArray()
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                if (o.getString("id") != id) keep.put(o)
            }
            writeIndex(keep)
        }
        File(dir, "$id.glv").delete()
    }
    /**
     * Destroys the vault key and all vault files. Never report success if either
     * key invalidation or file removal fails. Key deletion is attempted first so
     * that successfully deleting the Keystore alias cryptographically invalidates
     * any ciphertext copies that could not be physically removed.
     */
    fun wipeAll() {
        synchronized(lock) {
            var keyFailure: Exception? = null
            var fileFailure: Exception? = null
            try {
                val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
                if (ks.containsAlias(ALIAS)) ks.deleteEntry(ALIAS)
                if (ks.containsAlias(ALIAS)) throw IOException("Vault master key still exists after deletion")
            } catch (e: Exception) {
                keyFailure = e
            }
            try {
                val children = dir.listFiles()
                if (children == null && dir.exists()) throw IOException("Cannot enumerate vault directory")
                children?.forEach { file ->
                    if (!file.deleteRecursively() || file.exists()) {
                        throw IOException("Could not remove vault item: ${file.name}")
                    }
                }
                if (dir.listFiles()?.isNotEmpty() == true) throw IOException("Vault directory is not empty")
            } catch (e: Exception) {
                fileFailure = e
            }
            if (keyFailure != null || fileFailure != null) {
                val cause = keyFailure ?: fileFailure
                throw IOException(
                    "Vault wipe incomplete (key=${keyFailure == null}, files=${fileFailure == null})",
                    cause,
                )
            }
        }
    }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/res/values-night/styles.xml)"
cat > android/app/src/main/res/values-night/styles.xml <<'GHOSTLEAF_EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- AppCompat parents are required by the native biometric prompt (crashes on Android 8 and below otherwise). -->
    <style name="LaunchTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <style name="NormalTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/res/values/styles.xml)"
cat > android/app/src/main/res/values/styles.xml <<'GHOSTLEAF_EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- AppCompat parents are required by the native biometric prompt (crashes on Android 8 and below otherwise). -->
    <style name="LaunchTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <style name="NormalTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/res/xml/file_paths.xml)"
cat > android/app/src/main/res/xml/file_paths.xml <<'GHOSTLEAF_EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths>
    <cache-path name="captures" path="captures/" />
</paths>
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/res/xml/data_extraction_rules.xml)"
cat > android/app/src/main/res/xml/data_extraction_rules.xml <<'GHOSTLEAF_EOF'
<?xml version="1.0" encoding="utf-8"?>
<data-extraction-rules>
    <cloud-backup>
        <exclude domain="root" /><exclude domain="file" /><exclude domain="database" />
        <exclude domain="sharedpref" /><exclude domain="external" />
    </cloud-backup>
    <device-transfer>
        <exclude domain="root" /><exclude domain="file" /><exclude domain="database" />
        <exclude domain="sharedpref" /><exclude domain="external" />
    </device-transfer>
</data-extraction-rules>
GHOSTLEAF_EOF
mkdir -p "$(dirname android/app/src/main/res/xml/network_security_config.xml)"
cat > android/app/src/main/res/xml/network_security_config.xml <<'GHOSTLEAF_EOF'
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="false">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>
</network-security-config>
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/main.dart)"
cat > lib/main.dart <<'GHOSTLEAF_EOF'
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/settings_store.dart';
import 'ui/browser_screen.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF111827),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF111827),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  final settings = await AppSettings.load();
  runApp(GhostLeafApp(settings: settings));
}
class GhostLeafApp extends StatelessWidget {
  const GhostLeafApp({super.key, required this.settings});
  final AppSettings settings;
  Color _accent() => const [
    Color(0xFF10B981), Color(0xFF3B82F6), Color(0xFF8B5CF6),
    Color(0xFFEC4899), Color(0xFFF59E0B), Color(0xFF34D399),
    Color(0xFFFB7185), Color(0xFF6366F1), Color(0xFF14B8A6),
  ][settings.accentColor.clamp(0, 8).toInt()];
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final mode = switch (settings.themeMode) { 'light' => ThemeMode.light, 'system' => ThemeMode.system, _ => ThemeMode.dark };
        final accent = _accent();
        return MaterialApp(
          title: 'GhostLeaf', debugShowCheckedModeBanner: false, themeMode: mode,
          theme: ThemeData(brightness: Brightness.light, scaffoldBackgroundColor: const Color(0xFFF5F7FA), colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light), useMaterial3: true),
          darkTheme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF0B0F17), colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark).copyWith(surface: const Color(0xFF111827)), useMaterial3: true),
          builder: (context, child) {
            final textColor = switch (settings.appTextColor) {
              1 => Colors.white, 2 => Colors.black, 3 => Colors.yellow, _ => null,
            };
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(settings.appFontScale / 100)),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: textColor),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: BrowserScreen(settings: settings),
        );
      },
    );
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/security/security_shield.dart)"
cat > lib/security/security_shield.dart <<'GHOSTLEAF_EOF'
import 'dart:io';
class NavigationDecision {
  final bool allow;
  final String reason;
  const NavigationDecision(this.allow, [this.reason = '']);
}
const Map<String, List<String>> kTrackerRuleCategories = {
  'advertising': [
    'doubleclick.net', 'googlesyndication.com', 'googleadservices.com', 'adservice.google.com',
    'adnxs.com', 'adsrvr.org', 'rubiconproject.com', 'pubmatic.com', 'openx.net', 'casalemedia.com',
    'indexww.com', 'smartadserver.com', 'criteo.com', 'criteo.net', 'taboola.com', 'outbrain.com',
    'amazon-adsystem.com', 'adform.net', 'bidswitch.net', 'contextweb.com', 'lijit.com',
    'sharethrough.com', 'teads.tv', '3lift.com', 'triplelift.com', 'yieldmo.com', 'moatads.com',
    'adsafeprotected.com', 'doubleverify.com', 'serving-sys.com', 'mathtag.com', 'bluekai.com',
    'krxd.net', 'exelator.com', 'rlcdn.com', 'agkn.com', 'tapad.com', 'liadm.com', 'id5-sync.com',
    'demdex.net', 'omtrdc.net', '2o7.net', 'everesttech.net', 'adroll.com', 'rtbhouse.com',
    'sitescout.com', 'ads.yahoo.com', 'advertising.com',
    'adcolony.com', 'adition.com', 'admixer.net', 'adscale.de',
    'adtelligent.com', 'adtng.com', 'advertserve.com', 'adzerk.net',
    'ayads.co', 'bidr.io', 'bidtheatre.com', 'bttrack.com',
    'buysellads.com', 'carbonads.net', 'carbonads.com', 'connatix.com',
    'conversantmedia.com', 'cpmstar.com', 'crwdcntrl.net', 'dotomi.com',
    'emxdgt.com', 'eyeota.net', 'flashtalking.com', 'gumgum.com',
    'innovid.com', 'insightexpressai.com', 'jivox.com', 'justpremium.com',
    'kargo.com', 'lkqd.net', 'loopme.me', 'media.net',
    'mediamath.com', 'mgid.com', 'mookie1.com', 'nativo.com',
    'onetag-sys.com', 'pubmine.com', 'revcontent.com', 'sascdn.com',
    'simpli.fi', 'smaato.net', 'spotxchange.com', 'spotx.tv',
    'stackadapt.com', 'tribalfusion.com', 'undertone.com', 'unrulymedia.com',
    'vidazoo.com', 'yieldlab.net', 'zedo.com', 'zemanta.com',
    'revjet.com', 'richaudience.com', 'rfihub.com', 'sovrn.com',
    'sonobi.com', 'springserve.com', 'tidaltv.com', '33across.com',
    'adhigh.net', 'mopub.com', 'ads.youtube.com', 'adtech.de',
    'adtechus.com', '247realmedia.com', 'yieldmanager.com', 'turn.com',
    'w55c.net', 'adgrx.com', 'adkernel.com', 'adform.com',
    'ad-delivery.net', 'adsco.re', 'ad.gt', 'amazon-adsystem.com.cn',
    'adservice.google.co.in', 'adservice.google.co.uk', 'adservice.google.de', 'adservice.google.fr',
    'adservice.google.ca', 'adservice.google.com.au', 'adservice.google.com.br', 'adservice.google.es',
    'adservice.google.it', 'adservice.google.nl', 'adservice.google.co.jp', 'pagead2.googleadservices.com',
    'unityads.unity3d.com', 'vungle.com', 'tapjoy.com', 'chartboost.com',
    'supersonicads.com', 'ironbeast.io', 'popads.net', 'propellerads.com',
    'exoclick.com', 'juicyads.com', 'trafficjunky.net', 'trafficfactory.biz',
    'clickadu.com', 'hilltopads.net', 'adsterra.com', 'a-ads.com',
    'coinzilla.com', 'monetag.com', 'onclickads.net', 'popcash.net',
    'bidvertiser.com', 'infolinks.com', 'intellitxt.com', 'kontera.com',
    'vibrantmedia.com',
  ],
  'analytics': [
    'google-analytics.com', 'googletagmanager.com', 'googletagservices.com', 'analytics.google.com',
    'scorecardresearch.com', 'quantserve.com', 'quantcount.com', 'imrworldwide.com', 'chartbeat.net',
    'chartbeat.com', 'hotjar.com', 'hotjar.io', 'mixpanel.com', 'segment.io', 'segment.com',
    'amplitude.com', 'heapanalytics.com', 'fullstory.com', 'mouseflow.com', 'crazyegg.com',
    'clarity.ms', 'luckyorange.com', 'inspectlet.com', 'smartlook.com', 'nr-data.net',
    'optimizely.com', 'kissmetrics.com', 'woopra.com', 'statcounter.com', 'parsely.com',
    'analytics.yahoo.com', 'app-measurement.com', 'tiqcdn.com', 'ensighten.com', 'bizible.com',
    'hs-analytics.net', 'hsadspixel.net', 'mktoresp.com', 'pardot.com',
    'logrocket.com', 'logrocket.io', 'lr-ingest.io', 'sessioncam.com',
    'decibelinsight.net', 'contentsquare.net', 'tealiumiq.com', 'browser-intake-datadoghq.com',
    'cloudflareinsights.com', 'adobedtm.com', 'omniture.com', 'comscore.com',
    'sitestat.com', 'webtrekk.net', 'etracker.com', 'ioam.de',
    'xiti.com', 'at-o.net', 'atinternet-solutions.com', 'tns-counter.ru',
    'mc.yandex.ru', 'mc.yandex.com', 'top-fwz1.mail.ru', 'counter.yadro.ru',
    'liveinternet.ru', 'marketo.net', 'hs-banner.com', 'gemius.pl',
    'gemius.com', 'adocean.pl', 'mparticle.com', 'rudderstack.com',
    'rudderlabs.com', 'snowplowanalytics.com', 'visualwebsiteoptimizer.com', 'abtasty.com',
    'kameleoon.eu', 'tvsquared.com', 'pendo.io', 'newrelic-browser.com',
    'stats.wp.com', 'pixel.wp.com', 'pixel.quantserve.com', 'sb.scorecardresearch.com',
    'ping.chartbeat.net', 'static.chartbeat.com', 'piwik.pro', 'matomo.cloud',
    'cdn.mxpnl.com', 'api-js.mixpanel.com',
  ],
  'social': [
    'facebook.net', 'analytics.twitter.com', 'ads-twitter.com', 'ads.linkedin.com',
    'px.ads.linkedin.com', 'snap.licdn.com', 'analytics.tiktok.com', 'ads.tiktok.com',
    'business-api.tiktok.com', 'tr.snapchat.com', 'sc-static.net', 'ads.pinterest.com',
    'ct.pinterest.com', 'log.pinterest.com', 'events.reddit.com', 'alb.reddit.com', 'bat.bing.com',
    'addthis.com', 'addthisedge.com', 'sharethis.com', 'disqusads.com',
    'ads.reddit.com', 'pixel-config.reddit.com', 'pixel.facebook.com', 'an.facebook.com',
    'analytics.pinterest.com', 'ads-api.twitter.com', 'static.ads-twitter.com',
  ],
  'attribution': [
    'appsflyer.com', 'app.adjust.com', 'api.branch.io', 'kochava.com', 'singular.net', 'flurry.com',
    'adjust.world', 'adjust.net.in', 'adjust.io', 'airbridge.io',
    'tenjin.io', 'tenjin.com', 'adtrace.io', 'appmetrica.yandex.com',
  ],
};
final List<String> kTrackerDomains = List.unmodifiable(
    kTrackerRuleCategories.values.expand((domains) => domains));
const Set<String> kTrackingParamNames = {
  'gclid', 'gclsrc', 'dclid', 'gbraid', 'wbraid', 'gad_source', 'gad_campaignid', 'fbclid',
  'igshid', 'igsh', 'msclkid', 'yclid', 'twclid', 'ttclid', 'li_fat_id', 'mc_eid', 'mc_cid',
  '_hsenc', '_hsmi', 'hsctatracking', 'vero_id', 'mkt_tok', 'ef_id', 's_kwcid', 'oly_enc_id',
  'oly_anon_id', '_openstat', 'ref_src', 'rb_clickid', 'irclickid', 'cjevent', '__s', '_ga',
  '_gl', 'trk', 'trkcampaign', 'sc_cid', 'fbadid',
};
const List<String> kTrackingParamPrefixes = ['utm_', 'mtm_', 'pk_', 'hsa_', 'pf_rd_', 'pd_rd_'];
enum SearchEngine { duckDuckGo, brave, startpage, searxng, google, bing, ecosia }
extension SearchEngineInfo on SearchEngine {
  String get label {
    switch (this) {
      case SearchEngine.duckDuckGo:
        return 'DuckDuckGo';
      case SearchEngine.brave:
        return 'Brave Search';
      case SearchEngine.startpage:
        return 'Startpage';
      case SearchEngine.searxng:
        return 'SearXNG (your instance)';
      case SearchEngine.google:
        return 'Google';
      case SearchEngine.bing:
        return 'Bing';
      case SearchEngine.ecosia:
        return 'Ecosia';
    }
  }
}
class SecurityShield {
  static const String homeUrl = 'https://duckduckgo.com';
  static const String _searchHost = 'duckduckgo.com';
  static const Set<String> _multiLabelSuffixes = {
    'co.uk', 'org.uk', 'ac.uk', 'gov.uk', 'com.au', 'net.au', 'org.au', 'co.nz', 'co.in', 'net.in',
    'org.in', 'gov.in', 'ac.in', 'co.jp', 'co.kr', 'co.za', 'com.br', 'com.cn', 'com.mx', 'com.tr',
    'com.sg', 'com.hk', 'com.ar', 'github.io', 'blogspot.com', 'herokuapp.com', 'vercel.app',
    'netlify.app', 'pages.dev', 'workers.dev', 'web.app', 'firebaseapp.com',
  };
  static String _clean(String host) {
    var s = host.trim().toLowerCase();
    if (s.startsWith('[') && s.endsWith(']')) s = s.substring(1, s.length - 1);
    final zone = s.indexOf('%');
    if (zone >= 0) s = s.substring(0, zone);
    while (s.endsWith('.')) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }
  static List<int>? _parseLegacyIPv4(String s) {
    final parts = s.split('.');
    if (parts.isEmpty || parts.length > 4) return null;
    final nums = <int>[];
    for (final p in parts) {
      if (p.isEmpty) return null;
      int? v;
      if (p.startsWith('0x')) {
        v = int.tryParse(p.substring(2), radix: 16);
      } else if (p.length > 1 && p.startsWith('0')) {
        v = int.tryParse(p.substring(1), radix: 8);
      } else {
        v = int.tryParse(p);
      }
      if (v == null || v < 0) return null;
      nums.add(v);
    }
    final lastBytes = 5 - nums.length;
    for (var i = 0; i < nums.length - 1; i++) {
      if (nums[i] > 255) return null;
    }
    if (nums.last > (1 << (8 * lastBytes)) - 1) return null;
    var addr = 0;
    for (var i = 0; i < nums.length - 1; i++) {
      addr = (addr << 8) | nums[i];
    }
    addr = (addr << (8 * lastBytes)) | nums.last;
    return [(addr >> 24) & 255, (addr >> 16) & 255, (addr >> 8) & 255, addr & 255];
  }
  static bool _privateV4(List<int> b) =>
      b[0] == 0 ||
      b[0] == 10 ||
      b[0] == 127 ||
      b[0] >= 224 ||
      (b[0] == 100 && b[1] >= 64 && b[1] <= 127) ||
      (b[0] == 169 && b[1] == 254) ||
      (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
      (b[0] == 192 && b[1] == 168) ||
      (b[0] == 192 && b[1] == 0 && b[2] == 0) ||
      (b[0] == 198 && (b[1] == 18 || b[1] == 19));
  static bool _privateV6(List<int> b) {
    if (b.length != 16) return true;
    final allZeroPrefix10 = b.sublist(0, 10).every((x) => x == 0);
    if (allZeroPrefix10 && b[10] == 0xff && b[11] == 0xff) return _privateV4(b.sublist(12)); // ::ffff:a.b.c.d
    if (b.sublist(0, 12).every((x) => x == 0)) return true; // ::, ::1, IPv4-compatible
    if (b[0] == 0x00 && b[1] == 0x64 && b[2] == 0xff && b[3] == 0x9b) return _privateV4(b.sublist(12)); // NAT64
    return (b[0] & 0xfe) == 0xfc || (b[0] == 0xfe && (b[1] & 0xc0) == 0x80) || b[0] == 0xff;
  }
  static bool isPrivateOrLocalHost(String rawHost) {
    final h = _clean(rawHost);
    if (h.isEmpty || !h.contains('.') && !h.contains(':')) return true; // empty or single-label intranet name
    if (h == 'localhost' || h.endsWith('.localhost')) return true;
    for (final s in const ['.local', '.internal', '.lan', '.localdomain', '.home.arpa', '.intranet']) {
      if (h.endsWith(s)) return true;
    }
    if (h.contains(':')) {
      final ip = InternetAddress.tryParse(h);
      return ip == null ? true : _privateV6(ip.rawAddress);
    }
    final v4 = _parseLegacyIPv4(h);
    return v4 != null && _privateV4(v4);
  }
  static bool isTrackerOrAdHost(String host) {
    final h = _clean(host);
    return kTrackerDomains.any((d) => h == d || h.endsWith('.$d'));
  }
  static bool isIpLiteral(String host) {
    final h = _clean(host);
    return h.contains(':') || _parseLegacyIPv4(h) != null;
  }
  static String baseDomain(String host) {
    final h = _clean(host);
    if (h.contains(':') || _parseLegacyIPv4(h) != null) return h; // IP literal
    final p = h.split('.');
    if (p.length <= 2) return h;
    final last2 = '${p[p.length - 2]}.${p.last}';
    if (_multiLabelSuffixes.contains(last2) && p.length >= 3) {
      return '${p[p.length - 3]}.$last2';
    }
    return last2;
  }
  static NavigationDecision evaluateNavigation({
    required Uri targetUri,
    required String? lockedBaseDomain,
    required bool domainLockEnabled,
    required bool hasUserGesture,
  }) {
    final scheme = targetUri.scheme.toLowerCase();
    if (targetUri.toString() == 'about:blank') return const NavigationDecision(true);
    if (scheme == 'http') return const NavigationDecision(false, 'Blocked insecure HTTP connection');
    if (scheme != 'https') return NavigationDecision(false, 'Blocked non-web scheme: $scheme');
    final host = targetUri.host;
    if (targetUri.userInfo.isNotEmpty) return const NavigationDecision(false, 'Blocked URL with embedded credentials');
    if (isPrivateOrLocalHost(host)) return NavigationDecision(false, 'Blocked local/private host: $host');
    if (isTrackerOrAdHost(host)) return NavigationDecision(false, 'Blocked tracker/ad domain: $host');
    if (domainLockEnabled &&
        !hasUserGesture &&
        lockedBaseDomain != null &&
        lockedBaseDomain.isNotEmpty &&
        baseDomain(host) != lockedBaseDomain) {
      return NavigationDecision(false, 'Domain Lock blocked automatic redirect to $host');
    }
    return const NavigationDecision(true);
  }
  static bool isTrackingParam(String rawName) {
    var n = rawName.toLowerCase();
    try {
      n = Uri.decodeQueryComponent(n);
    } catch (_) {
    }
    if (kTrackingParamNames.contains(n)) return true;
    for (final p in kTrackingParamPrefixes) {
      if (n.startsWith(p)) return true;
    }
    return false;
  }
  static Uri stripTrackingParams(Uri uri) {
    if (!uri.hasQuery || uri.query.isEmpty) return uri;
    final parts = uri.query.split('&').where((p) => p.isNotEmpty).toList();
    final kept = <String>[];
    for (final part in parts) {
      final eq = part.indexOf('=');
      final name = eq < 0 ? part : part.substring(0, eq);
      if (!isTrackingParam(name)) kept.add(part);
    }
    if (kept.length == parts.length) return uri;
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
      query: kept.isEmpty ? null : kept.join('&'),
      fragment: uri.hasFragment ? uri.fragment : null,
    );
  }
  static Uri? parseSearxBase(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return null;
    if (!s.contains('://')) s = 'https://$s';
    final u = Uri.tryParse(s);
    if (u == null || u.scheme != 'https' || u.host.isEmpty || u.userInfo.isNotEmpty) return null;
    if (isPrivateOrLocalHost(u.host) || isTrackerOrAdHost(u.host)) return null;
    return Uri(scheme: 'https', host: u.host, port: u.hasPort ? u.port : null);
  }
  static String homeFor(SearchEngine engine, {String searxBase = ''}) {
    switch (engine) {
      case SearchEngine.brave:
        return 'https://search.brave.com';
      case SearchEngine.startpage:
        return 'https://www.startpage.com';
      case SearchEngine.searxng:
        return parseSearxBase(searxBase)?.toString() ?? homeUrl;
      case SearchEngine.google:
        return 'https://www.google.com';
      case SearchEngine.bing:
        return 'https://www.bing.com';
      case SearchEngine.ecosia:
        return 'https://www.ecosia.org';
      case SearchEngine.duckDuckGo:
        return homeUrl;
    }
  }
  static Uri searchUri(String query, {SearchEngine engine = SearchEngine.duckDuckGo, String searxBase = ''}) {
    switch (engine) {
      case SearchEngine.brave:
        return Uri.https('search.brave.com', '/search', {'q': query});
      case SearchEngine.startpage:
        return Uri.https('www.startpage.com', '/sp/search', {'query': query});
      case SearchEngine.searxng:
        final base = parseSearxBase(searxBase);
        if (base != null) return base.replace(path: '/search', queryParameters: {'q': query});
        return Uri.https(_searchHost, '/', {'q': query});
      case SearchEngine.google:
        return Uri.https('www.google.com', '/search', {'q': query});
      case SearchEngine.bing:
        return Uri.https('www.bing.com', '/search', {'q': query});
      case SearchEngine.ecosia:
        return Uri.https('www.ecosia.org', '/search', {'q': query});
      case SearchEngine.duckDuckGo:
        return Uri.https(_searchHost, '/', {'q': query});
    }
  }
  static final RegExp _httpPrefix = RegExp(r'^https?://', caseSensitive: false);
  static final RegExp _domainLike = RegExp(
    r'^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}(?::\d{1,5})?(?:[/?#]\S*)?$',
    caseSensitive: false,
  );
  static String normalizeUserInput(
    String rawInput, {
    SearchEngine engine = SearchEngine.duckDuckGo,
    String searxBase = '',
  }) {
    final input = rawInput.trim();
    if (input.isEmpty) return homeFor(engine, searxBase: searxBase);
    final m = _httpPrefix.firstMatch(input);
    if (m != null) return 'https://${input.substring(m.end)}';
    if (_domainLike.hasMatch(input)) return 'https://$input';
    return searchUri(input, engine: engine, searxBase: searxBase).toString();
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/security/threat_heuristics.dart)"
cat > lib/security/threat_heuristics.dart <<'GHOSTLEAF_EOF'
import 'security_shield.dart';
class ThreatVerdict {
  final int score;
  final List<String> reasons;
  const ThreatVerdict(this.score, this.reasons);
  bool get suspicious => score >= 2;
  static const ThreatVerdict clean = ThreatVerdict(0, <String>[]);
}
class ThreatHeuristics {
  static const List<String> _brands = [
    'paypal', 'google', 'facebook', 'instagram', 'whatsapp', 'amazon', 'apple', 'microsoft', 'netflix',
    'binance', 'coinbase', 'metamask', 'hdfcbank', 'icicibank', 'sbi', 'onlinesbi', 'axisbank', 'kotak',
    'paytm', 'phonepe', 'flipkart', 'linkedin', 'twitter', 'dropbox', 'github', 'outlook', 'telegram',
    'chase', 'wellsfargo', 'bankofamerica', 'citibank', 'blockchain', 'steam', 'discord', 'yahoo',
    'icloud', 'office365', 'adobe', 'ebay', 'spotify', 'snapchat', 'tiktok', 'youtube',
  ];
  static const Set<String> _trusted = {
    'amazonaws.com', 'googleusercontent.com', 'githubusercontent.com', 'googleapis.com', 'gstatic.com',
    'microsoftonline.com', 'live.com', 'windows.net', 'azureedge.net', 'paypal.me', 'youtu.be',
    'onlinesbi.sbi', 'sbi.co.in', 'hdfcbank.com', 'icicibank.com', 'axisbank.com', 'kotak.com',
  };
  static const Set<String> _riskyTlds = {
    'zip', 'mov', 'xyz', 'top', 'tk', 'ml', 'ga', 'cf', 'gq', 'click', 'link', 'country', 'kim', 'work',
    'support', 'rest', 'loan', 'men', 'date', 'download', 'stream', 'gdn', 'racing', 'review', 'trade',
    'win', 'bid', 'cam', 'icu', 'buzz', 'monster',
  };
  static const List<String> _lureWords = [
    'login', 'signin', 'verify', 'secure', 'account', 'update', 'wallet', 'bank', 'support', 'billing',
    'confirm', 'recover', 'unlock', 'refund', 'claim', 'reward', 'kyc',
  ];
  static const Set<String> _banking = {
    'hdfcbank.com', 'icicibank.com', 'onlinesbi.sbi', 'sbi.co.in', 'axisbank.com', 'kotak.com',
    'paypal.com', 'chase.com', 'wellsfargo.com', 'bankofamerica.com', 'citibank.com', 'citi.com',
    'paytm.com', 'phonepe.com', 'coinbase.com', 'binance.com', 'revolut.com', 'wise.com', 'stripe.com',
  };
  static bool isBankingHost(String host) {
    final b = SecurityShield.baseDomain(host);
    return _banking.contains(b);
  }
  static String _normalizeLookalike(String s) {
    return s
        .replaceAll('0', 'o')
        .replaceAll('1', 'l')
        .replaceAll('3', 'e')
        .replaceAll('5', 's')
        .replaceAll('rn', 'm')
        .replaceAll('vv', 'w')
        .replaceAll('-', '');
  }
  static int _distance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0);
      cur[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        var v = prev[j] + 1;
        if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
        if (prev[j - 1] + cost < v) v = prev[j - 1] + cost;
        cur[j] = v;
      }
      prev = cur;
    }
    return prev[b.length];
  }
  static ThreatVerdict assess(String rawHost) {
    final host = rawHost.trim().toLowerCase();
    if (host.isEmpty || SecurityShield.isIpLiteral(host)) return ThreatVerdict.clean;
    final base = SecurityShield.baseDomain(host);
    if (_trusted.contains(base)) return ThreatVerdict.clean;
    var score = 0;
    final reasons = <String>[];
    if (host.split('.').any((l) => l.startsWith('xn--')) || host.codeUnits.any((c) => c > 127)) {
      score += 3;
      reasons.add('Address uses look-alike (internationalised) characters.');
    }
    final baseLabels = base.split('.');
    final label = baseLabels.first;
    final tld = baseLabels.last;
    final subPart = host.length > base.length ? host.substring(0, host.length - base.length - 1) : '';
    final subLabels = subPart.isEmpty ? <String>[] : subPart.split('.');
    final tokens = label.split('-');
    final squashed = label.replaceAll('-', '');
    final risky = _riskyTlds.contains(tld);
    for (final brand in _brands) {
      if (label == brand) {
        if (risky) {
          score += 2;
          reasons.add('Uses the name "$brand" on an unusual ".$tld" domain.');
        }
        break;
      }
      if (subLabels.contains(brand)) {
        score += 3;
        reasons.add('"$brand" appears as a subdomain of an unrelated site ($base).');
        break;
      }
      if (tokens.length > 1 && tokens.contains(brand)) {
        score += 3;
        reasons.add('Contains the brand name "$brand" plus extra words; the real site is not on this domain.');
        break;
      }
      if (_normalizeLookalike(label) == brand) {
        score += 3;
        reasons.add('Looks like "$brand" but is spelled differently.');
        break;
      }
      if (brand.length >= 6 && squashed.length >= 6 && _distance(squashed, brand) == 1) {
        score += 3;
        reasons.add('Looks like "$brand" but is spelled differently.');
        break;
      }
    }
    if (risky && _lureWords.any((w) => host.contains(w))) {
      score += 2;
      reasons.add('Unusual ".$tld" domain combined with account/login wording.');
    }
    if (subLabels.length >= 4) {
      score += 1;
      reasons.add('Unusually deep subdomain nesting.');
    }
    return ThreatVerdict(score, reasons);
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/download_manager.dart)"
cat > lib/services/download_manager.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import '../security/security_shield.dart';
import 'download_utils.dart';
import 'native_bridge.dart';
import 'settings_store.dart';
enum DownloadState { queued, running, paused, finishing, done, failed, canceled }
class _Fatal implements Exception {
  const _Fatal(this.message);
  final String message;
  @override
  String toString() => message;
}
class _Seg {
  _Seg(this.start, this.end) : pos = start;
  final int start;
  final int end; // inclusive; -1 = unbounded (unknown length)
  int pos; // next byte to write
}
class _Mutex {
  Future<void> _tail = Future<void>.value();
  Future<T> run<T>(Future<T> Function() f) {
    final c = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        c.complete(await f());
      } catch (e, s) {
        c.completeError(e, s);
      }
    });
    return c.future;
  }
}
class DownloadTask {
  DownloadTask({
    required this.id,
    required this.url,
    required this.fileName,
    required this.risk,
    this.mime,
    this.userAgent,
    this.expectedSha256,
  });
  final String id;
  final Uri url;
  String fileName;
  final String? mime;
  final String? userAgent;
  final String? expectedSha256;
  DownloadRisk risk;
  DownloadState state = DownloadState.queued;
  int total = -1;
  int received = 0;
  double bytesPerSec = 0;
  String? error;
  String? sha256;
  String? vaultId;
  int connections = 1;
  int autoRetries = 0;
  String? sessionToken;
  String? identityId;
  final List<_Seg> _segs = [];
  final _Mutex _io = _Mutex();
  RandomAccessFile? _raf;
  String? _tmpPath;
  HttpClient? _client;
  bool _pause = false;
  bool _stop = false;
  bool _abort = false;
  bool _ranged = false;
  Uri? _finalUri;
  String? _validator; // strong ETag or Last-Modified, sent as If-Range on resume
  int _lastRecv = 0;
  int _lastSpaceCheck = 0;
  DateTime _lastAt = DateTime.now();
  bool get _halt => _pause || _stop || _abort;
  bool get isActive => state == DownloadState.running || state == DownloadState.queued || state == DownloadState.finishing;
  double get progress => total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
  double get etaSeconds => bytesPerSec > 1 && total > 0 ? (total - received) / bytesPerSec : double.nan;
}
class DownloadManager extends ChangeNotifier {
  DownloadManager({required this.settings, required this.stats});
  final AppSettings settings;
  final PrivacyStats stats;
  final List<DownloadTask> tasks = [];
  static const int _maxParallel = 3;
  static const int _minSegmentedBytes = 4 * 1024 * 1024;
  static const int _segmentTarget = 2 * 1024 * 1024;
  Timer? _ticker;
  String? _tmpDir;
  int _seq = 0;
  bool _disposed = false;
  void _changed() {
    if (!_disposed) notifyListeners();
  }
  Future<DownloadTask> enqueue({
    required Uri url,
    required String fileName,
    String? mime,
    String? userAgent,
    String? expectedSha256,
  }) async {
    if (settings.useTor) {
      throw StateError('Direct downloads are off in Tor mode. Use "With login" from the page.');
    }
    if (settings.blockRiskyDownloads && RiskAnalyzer.assess(fileName, mime).level == RiskLevel.high) {
      throw StateError('Blocked: high-risk file type.');
    }
    _tmpDir ??= await NativeBridge.tempDir();
    final hash = (expectedSha256 ?? '').trim().toLowerCase();
    final t = DownloadTask(
      id: 'd${DateTime.now().microsecondsSinceEpoch}_${_seq++}',
      url: url,
      fileName: fileName,
      mime: mime,
      userAgent: userAgent,
      expectedSha256: RegExp(r'^[0-9a-f]{64}$').hasMatch(hash) ? hash : null,
      risk: RiskAnalyzer.assess(fileName, mime),
    );
    tasks.insert(0, t);
    _changed();
    _pump();
    return t;
  }
  void _pump() {
    var running = tasks.where((t) => t.state == DownloadState.running || t.state == DownloadState.finishing).length;
    for (final t in tasks.reversed) {
      if (running >= _maxParallel) break;
      if (t.state == DownloadState.queued) {
        running++;
        unawaited(_run(t));
      }
    }
    _ticker ??= Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
  }
  void _tick() {
    final now = DateTime.now();
    var any = false;
    for (final t in tasks) {
      if (t.state != DownloadState.running) continue;
      any = true;
      final dt = now.difference(t._lastAt).inMilliseconds / 1000.0;
      if (dt <= 0) continue;
      final inst = (t.received - t._lastRecv) / dt;
      t.bytesPerSec = t.bytesPerSec == 0 ? inst : t.bytesPerSec * 0.7 + inst * 0.3;
      t._lastRecv = t.received;
      t._lastAt = now;
    }
    if (any) {
      _changed();
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }
  void pause(DownloadTask t) {
    if (t.sessionToken != null) return;
    if (t.state == DownloadState.running) {
      t._pause = true;
      t._client?.close(force: true);
    } else if (t.state == DownloadState.queued) {
      t.state = DownloadState.paused;
      _changed();
    }
  }
  void pauseAll() {
    for (final t in tasks) {
      pause(t);
    }
  }
  void resumeAll() {
    for (final t in tasks) {
      if (t.state == DownloadState.paused) resume(t);
    }
  }
  Future<void> clearFinished() async {
    for (final t in List<DownloadTask>.of(tasks)) {
      if (t.state == DownloadState.done || t.state == DownloadState.canceled || t.state == DownloadState.failed) {
        await remove(t);
      }
    }
  }
  void resume(DownloadTask t) {
    // "With login" downloads belong to the browser engine: refetching them here would skip cookies and Tor.
    if (t.sessionToken != null) return;
    if (settings.useTor) {
      t.state = DownloadState.failed;
      t.error = 'Direct downloads are off in Tor mode.';
      _changed();
      return;
    }
    if (t.state == DownloadState.paused || t.state == DownloadState.failed) {
      t.autoRetries = 0;
      t.state = DownloadState.queued;
      t.error = null;
      _changed();
      _pump();
    }
  }
  void Function(String token)? onSessionCancel;
  DownloadTask trackSession({required String token, required String identityId, required Uri url, required String fileName, String? mime, int total = -1}) {
    final t = DownloadTask(id: 's$token', url: url, fileName: fileName, mime: mime, risk: RiskAnalyzer.assess(fileName, mime));
    t.sessionToken = token;
    t.identityId = identityId;
    t.total = total;
    t.state = DownloadState.running;
    tasks.insert(0, t);
    _changed();
    return t;
  }
  DownloadTask? _bySession(String token) {
    for (final t in tasks) {
      if (t.sessionToken == token) return t;
    }
    return null;
  }
  void sessionProgress(String token, int received, int total) {
    final t = _bySession(token);
    if (t == null || t.state != DownloadState.running) return;
    t.received = received;
    if (total > 0) t.total = total;
    _changed();
  }
  Future<void> sessionDone(String token, String path, String name, int size) async {
    final t = _bySession(token);
    if (t == null || t.state != DownloadState.running) {
      try {
        await File(path).delete();
      } catch (_) {}
      return;
    }
    t.state = DownloadState.finishing;
    _changed();
    try {
      final entry = await NativeBridge.vaultImport(path: path, name: name, mime: t.mime ?? 'application/octet-stream');
      t.fileName = name;
      t.sha256 = entry.sha256;
      t.vaultId = entry.id;
      t.total = entry.size;
      t.received = entry.size;
      t.state = DownloadState.done;
      stats.bump(downloads: 1);
    } catch (e) {
      t.state = DownloadState.failed;
      t.error = e is PlatformException ? (e.message ?? 'Could not store the file') : e.toString();
    }
    _changed();
  }
  void sessionFailed(String token, String message) {
    final t = _bySession(token);
    if (t == null || t.state == DownloadState.canceled) return;
    t.state = DownloadState.failed;
    t.error = message;
    _changed();
  }
  void dropIdentity(String identityId) {
    for (final t in List<DownloadTask>.of(tasks)) {
      if (t.identityId == identityId && t.sessionToken != null && t.state == DownloadState.running) {
        onSessionCancel?.call(t.sessionToken!);
        t.state = DownloadState.canceled;
      }
    }
    _changed();
  }
  Future<void> cancel(DownloadTask t) async {
    if (t.sessionToken != null) {
      if (t.state == DownloadState.running) {
        onSessionCancel?.call(t.sessionToken!);
        t.state = DownloadState.canceled;
        _changed();
      }
      return;
    }
    if (t.state == DownloadState.running) {
      t._stop = true;
      t._client?.close(force: true);
    } else if (t.state != DownloadState.done &&
        t.state != DownloadState.canceled &&
        t.state != DownloadState.finishing) {
      await _discard(t);
      t.state = DownloadState.canceled;
      _changed();
      _pump();
    }
  }
  Future<void> remove(DownloadTask t) async {
    if (t.state == DownloadState.running || t.state == DownloadState.finishing) return;
    await _discard(t);
    tasks.remove(t);
    _changed();
  }
  Future<void> cancelAll() async {
    for (final t in List<DownloadTask>.of(tasks)) {
      await cancel(t);
    }
    await NativeBridge.purgeTemp();
  }
  Future<void> _run(DownloadTask t) async {
    t.state = DownloadState.running;
    t.error = null;
    t._pause = false;
    t._stop = false;
    t._abort = false;
    t._lastRecv = t.received;
    t._lastAt = DateTime.now();
    _changed();
    try {
      await _transfer(t);
      if (t._pause) {
        t.state = DownloadState.paused;
      } else if (t._stop) {
        await _discard(t);
        t.state = DownloadState.canceled;
      } else {
        await _finish(t);
      }
    } on _Fatal catch (e) {
      _fail(t, e.message);
    } on PlatformException catch (e) {
      await _discard(t);
      _fail(t, e.code == 'HASH_MISMATCH' ? 'SHA-256 does not match the value you entered. File deleted.' : (e.message ?? 'Vault error'));
    } on TimeoutException {
      _halted(t, 'Connection timed out');
    } on SocketException catch (e) {
      _halted(t, 'Network error: ${e.message}');
    } on HandshakeException {
      _halted(t, 'Secure connection failed (TLS error)');
    } on HttpException catch (e) {
      _halted(t, e.message);
    } on FileSystemException catch (e) {
      _fail(t, 'Storage error: ${e.message}');
    } catch (e) {
      _halted(t, 'Unexpected error: $e');
    } finally {
      t._client?.close(force: true);
      t._client = null;
      _changed();
      _pump();
    }
  }
  void _fail(DownloadTask t, String message) {
    if (t._pause) {
      t.state = DownloadState.paused;
    } else if (t._stop) {
      t.state = DownloadState.canceled;
    } else {
      t.state = DownloadState.failed;
      t.error = message;
    }
  }
  void _halted(DownloadTask t, String message) {
    _fail(t, message);
    if (t.state != DownloadState.failed || t.autoRetries >= 3 || _disposed) return;
    t.autoRetries++;
    final n = t.autoRetries;
    t.error = '$message. Retrying ($n/3)…';
    unawaited(Future<void>.delayed(Duration(seconds: 5 * n), () {
      if (!_disposed && t.state == DownloadState.failed && t.autoRetries == n) {
        t.state = DownloadState.queued;
        _changed();
        _pump();
      }
    }));
  }
  Future<void> _discard(DownloadTask t) async {
    final raf = t._raf;
    t._raf = null;
    try {
      await raf?.close();
    } catch (_) {
    }
    final p = t._tmpPath;
    t._tmpPath = null;
    if (p != null) {
      try {
        await File(p).delete();
      } catch (_) {
      }
    }
    t._segs.clear();
    t._ranged = false;
    t.received = 0;
  }
  Future<void> _guard(Uri u) async {
    final d = SecurityShield.evaluateNavigation(
      targetUri: u,
      lockedBaseDomain: null,
      domainLockEnabled: false,
      hasUserGesture: true,
    );
    if (!d.allow) throw _Fatal(d.reason);
    if (SecurityShield.isIpLiteral(u.host)) return; // literal already vetted by evaluateNavigation
    final addrs = await InternetAddress.lookup(u.host).timeout(const Duration(seconds: 10));
    for (final a in addrs) {
      if (SecurityShield.isPrivateOrLocalHost(a.address)) {
        throw const _Fatal('Blocked: the server name resolves to a private/local address.');
      }
    }
  }
  Future<String?> _cookieFor(Uri u) async => null;
  Future<void> _drain(HttpClientResponse r) async {
    try {
      await r.listen(null).cancel();
    } catch (_) {
    }
  }
  Future<HttpClientResponse> _request(
    DownloadTask t,
    HttpClient c,
    Uri start, {
    String? cookie,
    String? range,
    String? ifRange,
  }) async {
    var uri = start;
    for (var hop = 0; hop < 6; hop++) {
      await _guard(uri);
      final req = await c.getUrl(uri).timeout(const Duration(seconds: 30));
      req.followRedirects = false;
      req.headers.set(HttpHeaders.acceptHeader, '*/*');
      req.headers.set(HttpHeaders.acceptLanguageHeader, 'en-US,en;q=0.5');
      req.headers.set('Sec-GPC', '1');
      req.headers.set('DNT', '1');
      if (cookie != null && cookie.isNotEmpty && uri.host == t.url.host) {
        req.headers.set(HttpHeaders.cookieHeader, cookie);
      }
      if (range != null) {
        req.headers.set(HttpHeaders.rangeHeader, range);
        if (ifRange != null) req.headers.set(HttpHeaders.ifRangeHeader, ifRange);
      }
      final resp = await req.close().timeout(const Duration(seconds: 30));
      final code = resp.statusCode;
      if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
        final loc = resp.headers.value(HttpHeaders.locationHeader);
        await _drain(resp);
        if (loc == null || loc.isEmpty) throw const HttpException('Redirect without a target');
        uri = uri.resolve(loc);
        continue;
      }
      if (code >= 400) {
        await _drain(resp);
        if (code == 401 || code == 403) {
          throw _Fatal('Access denied (HTTP $code). The site may require sign-in or block downloads.');
        }
        if (code == 404 || code == 410) throw _Fatal('File not found (HTTP $code).');
        if (code == 416) throw const _Fatal('The server rejected the requested byte range.');
        throw HttpException('Server error (HTTP $code)');
      }
      t._finalUri = uri;
      return resp;
    }
    throw const _Fatal('Too many redirects.');
  }
  Future<HttpClientResponse> _rangeRequest(DownloadTask t, HttpClient c, _Seg s, String? cookie) async {
    final r = await _request(
      t,
      c,
      t._finalUri ?? t.url,
      cookie: cookie,
      range: 'bytes=${s.pos}-${s.end < 0 ? '' : s.end}',
      ifRange: t._validator,
    );
    if (r.statusCode != 206) {
      await _drain(r);
      throw const _Fatal('The file changed on the server or resume is not supported. Start the download again.');
    }
    final m = RegExp(r'bytes\s+(\d+)-(\d+)/(\d+|\*)').firstMatch(r.headers.value('content-range') ?? '');
    if (m == null || int.parse(m.group(1)!) != s.pos) {
      await _drain(r);
      throw const _Fatal('The server answered with an unexpected byte range.');
    }
    return r;
  }
  Future<void> _transfer(DownloadTask t) async {
    _tmpDir ??= await NativeBridge.tempDir();
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..idleTimeout = const Duration(seconds: 15)
      ..autoUncompress = false;
    final ua = t.userAgent;
    if (ua != null && ua.isNotEmpty) client.userAgent = ua;
    t._client = client;
    final cookie = await _cookieFor(t.url);
    final maxBytes = settings.maxDownloadMiB * 1024 * 1024;
    if (await NativeBridge.availableSpace() < 256 * 1024 * 1024) {
      throw const _Fatal('Not enough free storage. GhostLeaf preserves a 256 MB safety reserve.');
    }
    if (t._raf != null && t._ranged) {
      final open = t._segs.where((s) => s.pos <= s.end).toList();
      t.connections = open.length;
      await _runAll(t, client, [for (final s in open) _runSeg(t, client, s, cookie, maxBytes)]);
      return;
    }
    if (t._raf != null) await _discard(t);
    final resp = await _request(t, client, t.url, cookie: cookie);
    final len = resp.contentLength;
    final available = await NativeBridge.availableSpace();
    if (len > 0 && len > available - 256 * 1024 * 1024) {
      await _drain(resp);
      throw _Fatal('Not enough free storage for ${formatBytes(len)} while preserving the 256 MB safety reserve.');
    }
    final etag = resp.headers.value(HttpHeaders.etagHeader);
    final lastMod = resp.headers.value(HttpHeaders.lastModifiedHeader);
    t._validator = (etag != null && etag.isNotEmpty && !etag.startsWith('W/')) ? etag : lastMod;
    final acceptsRanges = (resp.headers.value(HttpHeaders.acceptRangesHeader) ?? '').toLowerCase().contains('bytes');
    t.total = len > 0 ? len : -1;
    if (maxBytes > 0 && t.total > maxBytes) {
      await _drain(resp);
      throw _Fatal('File is ${formatBytes(t.total)}, above your configured limit of ${formatBytes(maxBytes)}.');
    }
    final path = '$_tmpDir/${t.id}.part';
    t._tmpPath = path;
    t._raf = await File(path).open(mode: FileMode.write);
    t.received = 0;
    t._lastRecv = 0;
    final canSegment = acceptsRanges && t.total >= _minSegmentedBytes && settings.segments > 1 && t._validator != null;
    if (!canSegment) {
      t._ranged = false;
      t.connections = 1;
      final seg = _Seg(0, t.total > 0 ? t.total - 1 : -1);
      t._segs.add(seg);
      await _runAll(t, client, [_runSeg(t, client, seg, cookie, maxBytes, first: resp)]);
      return;
    }
    t._ranged = true;
    await t._raf!.truncate(t.total);
    final n = math.max(2, math.min(settings.segments, (t.total / _segmentTarget).ceil()));
    final size = (t.total / n).ceil();
    for (var i = 0; i < n; i++) {
      final start = i * size;
      if (start >= t.total) break;
      t._segs.add(_Seg(start, math.min(t.total - 1, start + size - 1)));
    }
    t.connections = t._segs.length;
    final futures = <Future<void>>[
      for (var i = 0; i < t._segs.length; i++)
        _runSeg(t, client, t._segs[i], cookie, maxBytes, first: i == 0 ? resp : null),
    ];
    await _runAll(t, client, futures);
  }
  Future<void> _runAll(DownloadTask t, HttpClient client, List<Future<void>> futures) async {
    try {
      await Future.wait(futures, eagerError: true);
    } catch (_) {
      t._abort = true;
      client.close(force: true);
      await Future.wait(futures.map((f) => f.then<void>((_) {}, onError: (Object _) {})));
      rethrow;
    }
  }
  Future<void> _runSeg(
    DownloadTask t,
    HttpClient client,
    _Seg s,
    String? cookie,
    int maxBytes, {
    HttpClientResponse? first,
  }) async {
    var resp = first;
    var attempt = 0;
    while (true) {
      if (t._halt) return;
      try {
        resp ??= await _rangeRequest(t, client, s, cookie);
        await _pipe(t, s, resp, maxBytes);
        return;
      } catch (e) {
        resp = null;
        if (t._halt) return;
        if (e is _Fatal) rethrow;
        attempt++;
        if (attempt > 4) rethrow;
        await Future<void>.delayed(Duration(seconds: 1 << (attempt - 1)));
      }
    }
  }
  Future<void> _pipe(DownloadTask t, _Seg s, HttpClientResponse resp, int maxBytes) async {
    await for (final chunk in resp.timeout(const Duration(seconds: 30))) {
      if (t._halt) return;
      var data = chunk;
      if (s.end >= 0) {
        final remain = s.end - s.pos + 1;
        if (remain <= 0) break;
        if (data.length > remain) data = data.sublist(0, remain);
      }
      final pos = s.pos;
      final raf = t._raf;
      if (raf == null) return;
      await t._io.run(() async {
        await raf.setPosition(pos);
        await raf.writeFrom(data);
      });
      s.pos += data.length;
      t.received += data.length;
      if (t.received - t._lastSpaceCheck >= 8 * 1024 * 1024) {
        t._lastSpaceCheck = t.received;
        final available = await NativeBridge.availableSpace();
        if (available < 256 * 1024 * 1024) {
          throw const _Fatal('Stopped to preserve 256 MB of free device storage. Free space and resume.');
        }
      }
      if (s.end < 0 && maxBytes > 0 && s.pos > maxBytes) {
        throw _Fatal('Download exceeded your limit of ${formatBytes(maxBytes)}.');
      }
      if (s.end >= 0 && s.pos > s.end) break;
    }
    if (s.end >= 0 && s.pos <= s.end && !t._halt) {
      throw const SocketException('Connection closed before the segment finished');
    }
  }
  Future<void> _finish(DownloadTask t) async {
    t.state = DownloadState.finishing;
    _changed();
    final raf = t._raf;
    final path = t._tmpPath;
    if (raf == null || path == null) throw const _Fatal('Temporary file is missing.');
    final complete = t._segs.every((s) => s.end < 0 || s.pos > s.end) && (t.total <= 0 || t.received >= t.total);
    if (!complete) throw const HttpException('Download ended before all bytes arrived');
    await raf.flush();
    await raf.setPosition(0);
    final head = await raf.read(16);
    await raf.close();
    t._raf = null;
    t.risk = RiskAnalyzer.assess(t.fileName, t.mime, head: head);
    final entry = await NativeBridge.vaultImport(
      path: path,
      name: t.fileName,
      mime: t.mime ?? 'application/octet-stream',
      expectedSha256: t.expectedSha256,
    );
    try {
      await File(path).delete();
    } catch (_) {
    }
    t._tmpPath = null;
    t.sha256 = entry.sha256;
    t.vaultId = entry.id;
    t.total = t.total > 0 ? t.total : entry.size;
    t.received = t.total;
    t.state = DownloadState.done;
    stats.bump(downloads: 1);
  }
  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    for (final t in tasks) {
      t._stop = true;
      t._client?.close(force: true);
    }
    super.dispose();
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/download_utils.dart)"
cat > lib/services/download_utils.dart <<'GHOSTLEAF_EOF'
class FileNamer {
  static final RegExp _controlChars =
      RegExp(r'[\u0000-\u001F\u007F\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]');
  static final RegExp _badChars = RegExp(r'[\\/:*?"<>|]');
  static const Map<String, String> _mimeExt = {
    'application/pdf': 'pdf',
    'image/png': 'png',
    'image/jpeg': 'jpg',
    'image/gif': 'gif',
    'image/webp': 'webp',
    'text/plain': 'txt',
    'text/html': 'html',
    'application/zip': 'zip',
    'application/json': 'json',
    'video/mp4': 'mp4',
    'audio/mpeg': 'mp3',
    'application/vnd.android.package-archive': 'apk',
  };
  static String? _fromContentDisposition(String? cd) {
    if (cd == null || cd.isEmpty) return null;
    final star = RegExp(r"filename\*\s*=\s*([^']*)'[^']*'([^;]+)", caseSensitive: false).firstMatch(cd);
    if (star != null) {
      try {
        return Uri.decodeComponent(star.group(2)!.trim());
      } catch (_) {
      }
    }
    final quoted = RegExp(r'filename\s*=\s*"((?:[^"\\]|\\.)*)"', caseSensitive: false).firstMatch(cd);
    if (quoted != null) return quoted.group(1)!.replaceAll(r'\"', '"');
    final plain = RegExp(r'filename\s*=\s*([^;]+)', caseSensitive: false).firstMatch(cd);
    if (plain != null) return plain.group(1)!.trim();
    return null;
  }
  static String sanitize(String raw, {String fallback = 'download'}) {
    var s = raw.replaceAll(_controlChars, '');
    s = s.replaceAll(_badChars, '_');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    while (s.startsWith('.')) {
      s = s.substring(1);
    }
    s = s.replaceAll(RegExp(r'[. ]+$'), '');
    if (s.isEmpty) return fallback;
    if (s.length > 120) {
      final dot = s.lastIndexOf('.');
      if (dot > 0 && s.length - dot <= 12) {
        final ext = s.substring(dot);
        s = s.substring(0, 120 - ext.length) + ext;
      } else {
        s = s.substring(0, 120);
      }
    }
    return s;
  }
  static String fromHeaders({required Uri url, String? contentDisposition, String? suggested, String? mime}) {
    String? name = _fromContentDisposition(contentDisposition);
    if (name == null || name.trim().isEmpty) {
      if (suggested != null && suggested.trim().isNotEmpty) name = suggested;
    }
    if (name == null || name.trim().isEmpty) {
      final segs = url.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segs.isNotEmpty) {
        try {
          name = Uri.decodeComponent(segs.last);
        } catch (_) {
          name = segs.last;
        }
      }
    }
    var out = sanitize(name ?? 'download');
    if (!out.contains('.')) {
      final base = (mime ?? '').split(';').first.trim().toLowerCase();
      final ext = _mimeExt[base];
      if (ext != null) out = '$out.$ext';
    }
    return out;
  }
}
enum RiskLevel { low, medium, high }
class DownloadRisk {
  final RiskLevel level;
  final String note;
  const DownloadRisk(this.level, this.note);
  static const DownloadRisk none = DownloadRisk(RiskLevel.low, '');
}
class RiskAnalyzer {
  static const Set<String> _high = {
    'apk', 'xapk', 'apks', 'exe', 'msi', 'bat', 'cmd', 'com', 'scr', 'pif', 'js', 'jse', 'vbs', 'vbe',
    'wsf', 'wsh', 'ps1', 'psm1', 'sh', 'bash', 'jar', 'dex', 'so', 'appimage', 'dmg', 'pkg', 'deb',
    'rpm', 'iso', 'lnk', 'reg', 'hta', 'cpl', 'docm', 'xlsm', 'pptm', 'dotm',
  };
  static const Set<String> _medium = {
    'zip', 'rar', '7z', 'tar', 'gz', 'tgz', 'bz2', 'xz', 'html', 'htm', 'xhtml', 'svg', 'mht',
  };
  static String extensionOf(String fileName) {
    final lower = fileName.toLowerCase();
    final dot = lower.lastIndexOf('.');
    return dot >= 0 ? lower.substring(dot + 1) : '';
  }
  static DownloadRisk assess(String fileName, String? mime, {List<int>? head}) {
    final lower = fileName.toLowerCase();
    final ext = extensionOf(fileName);
    var level = RiskLevel.low;
    var note = '';
    if (_high.contains(ext)) {
      level = RiskLevel.high;
      note = ext == 'apk' || ext == 'xapk' || ext == 'apks'
          ? 'Android app package: installing it outside a trusted store can compromise your device.'
          : 'Executable or script file type.';
    } else if (_medium.contains(ext)) {
      level = RiskLevel.medium;
      note = 'Archives and web documents can carry harmful content.';
    }
    final dbl = RegExp(r'\.(pdf|docx?|xlsx?|pptx?|jpe?g|png|gif|txt|mp3|mp4|zip)\.([a-z0-9]{2,8})$').firstMatch(lower);
    if (dbl != null && _high.contains(dbl.group(2))) {
      level = RiskLevel.high;
      note = 'Disguised as .${dbl.group(1)} but is really .${dbl.group(2)}.';
    }
    if (head != null && head.length >= 4) {
      String? kind;
      if (head[0] == 0x4D && head[1] == 0x5A) {
        kind = 'Windows executable';
      } else if (head[0] == 0x7F && head[1] == 0x45 && head[2] == 0x4C && head[3] == 0x46) {
        kind = 'native executable (ELF)';
      } else if (head[0] == 0x64 && head[1] == 0x65 && head[2] == 0x78 && head[3] == 0x0A) {
        kind = 'Android DEX code';
      } else if (head[0] == 0x23 && head[1] == 0x21) {
        kind = 'script';
      }
      if (kind != null && !_high.contains(ext)) {
        level = RiskLevel.high;
        note = 'The file content is a $kind, which does not match ".$ext".';
      }
    }
    return DownloadRisk(level, note);
  }
}
String formatBytes(num bytes) {
  if (bytes < 0) return '?';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var v = bytes.toDouble();
  var i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(i == 0 || v >= 100 ? 0 : 1)} ${units[i]}';
}
String formatEta(double seconds) {
  if (seconds.isNaN || seconds.isInfinite || seconds < 0) return '--';
  final s = seconds.round();
  if (s < 60) return '${s}s';
  if (s < 3600) return '${s ~/ 60}m ${s % 60}s';
  return '${s ~/ 3600}h ${(s % 3600) ~/ 60}m';
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/gecko_api.dart)"
cat > lib/services/gecko_api.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Color;
import 'package:flutter/services.dart';
import 'native_bridge.dart';
class NativeFailure implements Exception {
  const NativeFailure(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => message.isEmpty ? code : message;
}
class IdentityInfo {
  const IdentityInfo({
    required this.id,
    required this.name,
    required this.temporary,
    required this.color,
    required this.icon,
    required this.isLocked,
    required this.lockMethod,
    required this.autoLock,
    required this.lockSeconds,
    required this.keepHistory,
    required this.closePolicy,
    required this.ttlMinutes,
    required this.reauthOnSwitch,
    required this.tabCount,
    required this.fingerprint,
    required this.pinWaitMs,
  });
  final String id;
  final String name;
  final bool temporary;
  final int color;
  final String icon;
  final bool isLocked;
  final String lockMethod; // none | pin | biometric | device
  final bool autoLock;
  final int lockSeconds;
  final bool keepHistory;
  final String closePolicy; // manual | lastTab | appExit | inactivity | oneTime
  final int ttlMinutes;
  final bool reauthOnSwitch;
  final int tabCount;
  final String fingerprint;
  final int pinWaitMs;
  bool get hasLock => lockMethod != 'none';
  Color get tint => Color(0xFF000000 | color);
  factory IdentityInfo.fromMap(Map<Object?, Object?> m) => IdentityInfo(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? '').toString(),
        temporary: m['temporary'] == true,
        color: (m['color'] as num?)?.toInt() ?? 0x10B981,
        icon: (m['icon'] ?? 'person').toString(),
        isLocked: m['isLocked'] == true,
        lockMethod: (m['lockMethod'] ?? 'none').toString(),
        autoLock: m['autoLock'] != false,
        lockSeconds: (m['lockSeconds'] as num?)?.toInt() ?? 300,
        keepHistory: m['keepHistory'] != false,
        closePolicy: (m['closePolicy'] ?? 'manual').toString(),
        ttlMinutes: (m['ttlMinutes'] as num?)?.toInt() ?? 0,
        reauthOnSwitch: m['reauthOnSwitch'] == true,
        tabCount: (m['tabCount'] as num?)?.toInt() ?? 0,
        fingerprint: (m['fingerprint'] ?? '').toString(),
        pinWaitMs: (m['pinWaitMs'] as num?)?.toInt() ?? 0,
      );
}
class TabInfo {
  const TabInfo({
    required this.id,
    required this.identityId,
    required this.url,
    required this.title,
    required this.pinned,
    required this.loading,
    required this.progress,
    required this.canBack,
    required this.canForward,
    required this.secure,
    required this.blocked,
  });
  final String id;
  final String identityId;
  final String url;
  final String title;
  final bool pinned;
  final bool loading;
  final int progress;
  final bool canBack;
  final bool canForward;
  final bool secure;
  final int blocked;
  factory TabInfo.fromMap(Map<Object?, Object?> m) => TabInfo(
        id: (m['id'] ?? '').toString(),
        identityId: (m['identityId'] ?? '').toString(),
        url: (m['url'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        pinned: m['pinned'] == true,
        loading: m['loading'] == true,
        progress: (m['progress'] as num?)?.toInt() ?? 0,
        canBack: m['canBack'] == true,
        canForward: m['canForward'] == true,
        secure: m['secure'] == true,
        blocked: (m['blocked'] as num?)?.toInt() ?? 0,
      );
  String get host => Uri.tryParse(url)?.host ?? '';
  String get label => title.isNotEmpty ? title : (host.isNotEmpty ? host : 'New tab');
}
class GeckoApi {
  static const MethodChannel _identity = MethodChannel('ghostleaf/identity');
  static const MethodChannel _tabs = MethodChannel('ghostleaf/tabs');
  static const MethodChannel _security = MethodChannel('ghostleaf/security');
  static const MethodChannel _privacy = MethodChannel('ghostleaf/privacy');
  static const MethodChannel _browser = MethodChannel('ghostleaf/browser');
  static const EventChannel _events = EventChannel('ghostleaf/events');
  static Stream<Map<Object?, Object?>>? _stream;
  static Stream<Map<Object?, Object?>> get events =>
      _stream ??= _events.receiveBroadcastStream().map((Object? e) => e is Map ? Map<Object?, Object?>.from(e) : <Object?, Object?>{}).asBroadcastStream();
  static Future<Object?> _call(MethodChannel ch, String method, [Map<String, Object?> args = const <String, Object?>{}]) async {
    final Object? raw;
    try {
      raw = await ch.invokeMethod<Object?>(method, args);
    } on PlatformException catch (e) {
      throw NativeFailure(e.code, e.message ?? '');
    } on MissingPluginException {
      throw const NativeFailure('UNAVAILABLE', 'The native module is not available');
    }
    if (raw is! Map) throw const NativeFailure('BAD_REPLY', 'Unexpected native reply');
    if (raw['ok'] == true) return raw['data'];
    throw NativeFailure((raw['code'] ?? 'NATIVE_ERROR').toString(), (raw['message'] ?? '').toString());
  }
  static List<Map<Object?, Object?>> _rows(Object? d) {
    if (d is! List) return const <Map<Object?, Object?>>[];
    return [for (final e in d) if (e is Map) Map<Object?, Object?>.from(e)];
  }
  static Future<List<IdentityInfo>> listIdentities() async {
    final d = await _call(_identity, 'list');
    final rows = d is Map ? _rows(d['identities']) : const <Map<Object?, Object?>>[];
    return [for (final m in rows) IdentityInfo.fromMap(m)];
  }
  static Future<({bool biometric, bool credential})> capabilities() async {
    final d = await _call(_identity, 'capabilities');
    final m = d is Map ? d : const <Object?, Object?>{};
    return (biometric: m['biometric'] == true, credential: m['credential'] == true);
  }
  static Future<IdentityInfo> createIdentity({
    required String name,
    required bool temporary,
    required int color,
    String icon = 'person',
    String closePolicy = 'manual',
    int ttlMinutes = 30,
  }) async {
    final d = await _call(_identity, 'create', {
      'name': name, 'temporary': temporary, 'color': color, 'icon': icon, 'closePolicy': closePolicy, 'ttlMinutes': ttlMinutes,
    });
    return IdentityInfo.fromMap(d is Map ? Map<Object?, Object?>.from(d) : const <Object?, Object?>{});
  }
  static Future<void> updateIdentity(String id, {String? name, int? color, String? icon, bool? keepHistory, String? closePolicy, int? ttlMinutes}) async {
    await _call(_identity, 'update', {
      'id': id, 'name': name, 'color': color, 'icon': icon, 'keepHistory': keepHistory, 'closePolicy': closePolicy, 'ttlMinutes': ttlMinutes,
    });
  }
  static Future<void> deleteIdentity(String id, {String? confirm}) => _call(_identity, 'delete', {'id': id, 'confirm': confirm});
  static Future<void> setLock(String id, {required String method, String? pin, bool autoLock = true, int lockSeconds = 300, bool reauth = false}) =>
      _call(_identity, 'setLock', {'id': id, 'method': method, 'pin': pin, 'autoLock': autoLock, 'lockSeconds': lockSeconds, 'reauth': reauth});
  static Future<bool> authenticate(String title) async => (await _call(_identity, 'authenticate', {'title': title})) == true;
  static Future<void> unlock(String id, {String? pin}) => _call(_identity, 'unlock', {'id': id, 'pin': pin});
  static Future<void> lock(String id) => _call(_identity, 'lock', {'id': id});
  static Future<void> lockAll() => _call(_identity, 'lockAll');
  static Future<void> touch(String id) => _call(_identity, 'touch', {'id': id});
  static Future<void> sweep(String? foreground) => _call(_identity, 'sweep', {'foreground': foreground});
  static Future<void> appState({required bool foreground}) => _call(_identity, 'appState', {'foreground': foreground});
  static Future<({List<TabInfo> tabs, String? selected})> listTabs(String identityId) async {
    final d = await _call(_tabs, 'list', {'identityId': identityId});
    final m = d is Map ? d : const <Object?, Object?>{};
    return (tabs: [for (final t in _rows(m['tabs'])) TabInfo.fromMap(t)], selected: m['selected'] as String?);
  }
  static Future<TabInfo> openTab(String identityId, {String? url}) async {
    final d = await _call(_tabs, 'open', {'identityId': identityId, 'url': url});
    return TabInfo.fromMap(d is Map ? Map<Object?, Object?>.from(d) : const <Object?, Object?>{});
  }
  static Future<void> closeTab(String identityId, String tabId) => _call(_tabs, 'close', {'identityId': identityId, 'tabId': tabId});
  static Future<void> selectTab(String identityId, String tabId) => _call(_tabs, 'select', {'identityId': identityId, 'tabId': tabId});
  static Future<void> navigate(String identityId, String tabId, String url) =>
      _call(_tabs, 'navigate', {'identityId': identityId, 'tabId': tabId, 'url': url});
  static Future<void> approveNavigationOnce(String identityId, String tabId, String url) =>
      _call(_tabs, 'approveNavigationOnce', {'identityId': identityId, 'tabId': tabId, 'url': url});
  static Future<void> back(String identityId, String tabId) => _call(_tabs, 'back', {'identityId': identityId, 'tabId': tabId});
  static Future<void> forward(String identityId, String tabId) => _call(_tabs, 'forward', {'identityId': identityId, 'tabId': tabId});
  static Future<void> reload(String identityId, String tabId) => _call(_tabs, 'reload', {'identityId': identityId, 'tabId': tabId});
  static Future<void> stop(String identityId, String tabId) => _call(_tabs, 'stop', {'identityId': identityId, 'tabId': tabId});
  static Future<void> pinTab(String identityId, String tabId, bool pinned) =>
      _call(_tabs, 'pin', {'identityId': identityId, 'tabId': tabId, 'pinned': pinned});
  static Future<void> sharePage(String identityId, String tabId) => _call(_tabs, 'sharePage', {'identityId': identityId, 'tabId': tabId});
  static Future<void> homeShortcut(String identityId, String tabId) => _call(_tabs, 'homeShortcut', {'identityId': identityId, 'tabId': tabId});
  static Future<void> savePdf(String identityId, String tabId) => _call(_tabs, 'savePdf', {'identityId': identityId, 'tabId': tabId});
  static Future<List<Map<Object?, Object?>>> recentlyClosed(String identityId) async => _rows(await _call(_tabs, 'recentlyClosed', {'identityId': identityId}));
  static Future<String?> reopenClosed(String identityId, int index) async {
    final d = await _call(_tabs, 'reopenClosed', {'identityId': identityId, 'index': index});
    return d is Map && d['id'] != null ? d['id'].toString() : null;
  }
  static Future<void> captureThumb(String identityId, String tabId) => _call(_tabs, 'captureThumb', {'identityId': identityId, 'tabId': tabId});
  static Future<Uint8List?> tabThumb(String identityId, String tabId) async {
    final d = await _call(_tabs, 'tabThumb', {'identityId': identityId, 'tabId': tabId});
    return d is Uint8List ? d : null;
  }
  static Future<void> setDesktopMode(String identityId, String tabId, bool enabled) =>
      _call(_tabs, 'setDesktopMode', {'identityId': identityId, 'tabId': tabId, 'enabled': enabled});
  static Future<void> printPage(String identityId, String tabId) => _call(_tabs, 'printPage', {'identityId': identityId, 'tabId': tabId});
  static Future<Map<Object?, Object?>> ytFormats(String identityId, String tabId, String videoId) async {
    final d = await _call(_browser, 'ytFormats', {'identityId': identityId, 'tabId': tabId, 'videoId': videoId});
    return d is Map ? Map<Object?, Object?>.from(d) : const <Object?, Object?>{};
  }
  static Future<void> ytDownload(String identityId, String token, String name, String videoUrl, String audioUrl, int videoSize, int audioSize, int maxBytes) =>
      _call(_browser, 'ytDownload', {
        'identityId': identityId, 'token': token, 'name': name, 'videoUrl': videoUrl, 'audioUrl': audioUrl,
        'videoSize': videoSize, 'audioSize': audioSize, 'maxBytes': maxBytes,
      });
  static Future<void> setPageZoom(String identityId, int percent) => _call(_tabs, 'pageZoom', {'identityId': identityId, 'percent': percent});
  static Future<void> exitFullscreen(String identityId, String tabId) => _call(_tabs, 'exitFullscreen', {'identityId': identityId, 'tabId': tabId});
  static Future<void> hideIdentity(String identityId) => _call(_tabs, 'hide', {'identityId': identityId});
  static Future<List<Map<Object?, Object?>>> bookmarks(String identityId) async => _rows(await _call(_browser, 'bookmarks', {'identityId': identityId}));
  static Future<void> addBookmark(String identityId, String url, String title, {String folder = ''}) =>
      _call(_browser, 'addBookmark', {'identityId': identityId, 'url': url, 'title': title, 'folder': folder});
  static Future<void> setBookmarkFolder(String identityId, int rowId, String folder) =>
      _call(_browser, 'setBookmarkFolder', {'identityId': identityId, 'rowId': rowId, 'folder': folder});
  static Future<void> removeBookmark(String identityId, int rowId) => _call(_browser, 'removeBookmark', {'identityId': identityId, 'rowId': rowId});
  static Future<List<Map<Object?, Object?>>> readingList(String identityId) async => _rows(await _call(_browser, 'readingList', {'identityId': identityId}));
  static Future<void> saveReadingItem(String identityId, String url, String title) =>
      _call(_browser, 'saveReadingItem', {'identityId': identityId, 'url': url, 'title': title});
  static Future<void> removeReadingItem(String identityId, int rowId) =>
      _call(_browser, 'removeReadingItem', {'identityId': identityId, 'rowId': rowId});
  static Future<List<Map<Object?, Object?>>> history(String identityId) async => _rows(await _call(_browser, 'history', {'identityId': identityId, 'limit': 200}));
  static Future<void> clearHistory(String identityId, {int sinceMillis = 0}) => _call(_browser, 'clearHistory', {'identityId': identityId, 'since': sinceMillis});
  static Future<void> clearCache(String identityId) => _call(_privacy, 'clearCache', {'identityId': identityId});
  static Future<void> clearTabs(String identityId) => _call(_privacy, 'clearTabs', {'identityId': identityId});
  static Future<void> clearPermissions(String identityId) => _call(_privacy, 'clearPermissions', {'identityId': identityId});
  static Future<void> clearSiteData(String identityId) => _call(_privacy, 'clearSiteData', {'identityId': identityId});
  static Future<Map<Object?, Object?>> pageTool(String identityId, String tabId, String which) async {
    final d = await _call(_browser, which, {'identityId': identityId, 'tabId': tabId});
    return d is Map ? Map<Object?, Object?>.from(d) : const <Object?, Object?>{};
  }
  static Future<Map<Object?, Object?>> probe(String identityId, String tabId) => pageTool(identityId, tabId, 'probe');
  static Future<Map<Object?, Object?>> rules(String identityId, String tabId) => pageTool(identityId, tabId, 'rules');
  static Future<Map<Object?, Object?>> updateRules(String identityId, String tabId) => pageTool(identityId, tabId, 'rulesUpdate');
  static Future<bool> forgetRule(String identityId, String tabId, String site) async {
    final d = await _call(_browser, 'rulesRemove', {'identityId': identityId, 'tabId': tabId, 'site': site});
    return d is Map && d['ok'] == true;
  }
  static Future<bool> findPage(String identityId, String tabId, String query, {bool backward = false}) async {
    final d = await _call(_browser, 'findPage', {
      'identityId': identityId, 'tabId': tabId, 'query': query, 'backward': backward,
    });
    return d is Map && d['found'] == true;
  }
  static Future<bool> toggleDesktopMode(String identityId, String tabId) async {
    final d = await _call(_browser, 'toggleDesktopMode', {
      'identityId': identityId, 'tabId': tabId,
    });
    return d == true;
  }
  static Future<void> setCosmetic(String identityId, bool on) => _call(_browser, 'setCosmetic', {'identityId': identityId, 'on': on});
  static Future<void> setAccessibility(String identityId) => _call(_browser, 'setAccessibility', {'identityId': identityId});
  static Future<void> refreshFilterConfig(String identityId) => _call(_browser, 'refreshFilterConfig', {'identityId': identityId});
  static Future<void> downloadStart(String identityId, String token, int maxBytes) =>
      _call(_browser, 'downloadStart', {'identityId': identityId, 'token': token, 'maxBytes': maxBytes});
  static Future<void> downloadCancel(String identityId, String token) => _call(_browser, 'downloadCancel', {'identityId': identityId, 'token': token});
  static Future<List<Map<Object?, Object?>>> permissions(String identityId) async => _rows(await _call(_privacy, 'permissions', {'identityId': identityId}));
  static Future<void> setPermission(String identityId, String origin, String perm, bool allow) =>
      _call(_privacy, 'setPermission', {'identityId': identityId, 'origin': origin, 'perm': perm, 'allow': allow});
  static Future<void> removePermission(String identityId, String key, String perm) =>
      _call(_privacy, 'removePermission', {'identityId': identityId, 'key': key, 'perm': perm});
  static Future<void> clearData(String identityId, {String? confirm}) => _call(_privacy, 'clearData', {'identityId': identityId, 'confirm': confirm});
  static Future<Map<Object?, Object?>> panic(String mode, {String identityId = '', String? confirm, bool wipeVault = false}) async {
    final d = await _call(_privacy, 'panic', {'mode': mode, 'identityId': identityId, 'confirm': confirm});
    if (wipeVault) await NativeBridge.vaultWipe();
    return d is Map ? Map<Object?, Object?>.from(d) : const <Object?, Object?>{};
  }
  static Future<List<Map<Object?, Object?>>> securityEvents() async => _rows(await _call(_security, 'events', {'limit': 100}));
  static Future<void> clearSecurityEvents() => _call(_security, 'clearEvents');
  static Future<List<Map<Object?, Object?>>> selfTest() async => _rows(await _call(_security, 'selfTest'));
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/identity_controller.dart)"
cat > lib/services/identity_controller.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'download_manager.dart';
import 'gecko_api.dart';
import 'secure_stores.dart';
import 'settings_store.dart';
String? homeNavigationTabId({required String? selectedTabId, required String? startupTabId, required Iterable<String> tabIds}) {
  final existing = tabIds.toSet();
  if (selectedTabId != null && existing.contains(selectedTabId)) return selectedTabId;
  if (startupTabId != null && existing.contains(startupTabId)) return startupTabId;
  return null;
}
class IdentityController extends ChangeNotifier {
  IdentityController({required this.settings, required this.stats, required this.downloads}) {
    _sub = GeckoApi.events.listen(_onEvent, onError: (Object _) {});
    downloads.onSessionCancel = (t) {
      final id = _tokenOwner[t];
      if (id != null) unawaited(_safe(() => GeckoApi.downloadCancel(id, t)));
    };
  }
  final AppSettings settings;
  final PrivacyStats stats;
  final DownloadManager downloads;
  StreamSubscription<Map<Object?, Object?>>? _sub;
  final Map<String, String> _tokenOwner = {};
  List<IdentityInfo> identities = const [];
  String? activeId;
  List<TabInfo> tabs = const [];
  String? selectedTabId;
  String? homeTabId;
  bool ready = false;
  String? fatal;
  bool biometric = false;
  bool credential = false;
  final ValueNotifier<Map<Object?, Object?>?> downloadOffer = ValueNotifier<Map<Object?, Object?>?>(null);
  final ValueNotifier<String?> incomingUrl = ValueNotifier<String?>(null);
  final ValueNotifier<bool> fullscreen = ValueNotifier<bool>(false);
  final ValueNotifier<Map<Object?, Object?>?> redirectWarning = ValueNotifier<Map<Object?, Object?>?>(null);
  final ValueNotifier<String?> securityWarning = ValueNotifier<String?>(null);
  final ValueNotifier<String?> toast = ValueNotifier<String?>(null);
  /// Page-load progress ticks: only the thin progress bar listens, so the rest of the screen is not rebuilt every tick.
  final ValueNotifier<int> progressTick = ValueNotifier<int>(0);
  /// True while the page is being scrolled down, so the bars can slide away.
  final ValueNotifier<bool> scrollingDown = ValueNotifier<bool>(false);
  IdentityInfo? get active {
    for (final i in identities) {
      if (i.id == activeId) return i;
    }
    return null;
  }
  TabInfo? get selected {
    for (final t in tabs) {
      if (t.id == selectedTabId) return t;
    }
    return null;
  }
  Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } on NativeFailure catch (e) {
      toast.value = e.toString();
    }
  }
  Future<void> start() async {
    try {
      final c = await GeckoApi.capabilities();
      biometric = c.biometric;
      credential = c.credential;
      identities = await GeckoApi.listIdentities();
      if (identities.isEmpty) {
        await GeckoApi.createIdentity(name: 'Personal', temporary: false, color: 0x10B981);
        identities = await GeckoApi.listIdentities();
      }
      ready = true;
      notifyListeners();
      final first = identities.firstWhere((i) => !i.temporary, orElse: () => identities.first);
      await switchTo(first.id);
      if (!settings.restoreSession) {
        // Keep the native selected tab available for the first Home navigation,
        // but do not select or display it until the user opens a site.
        homeTabId = selectedTabId;
        selectedTabId = null;
        notifyListeners();
      }
    } on NativeFailure catch (e) {
      fatal = e.toString();
      notifyListeners();
    }
  }
  Future<void> refreshIdentities() async {
    identities = await GeckoApi.listIdentities();
    notifyListeners();
  }
  Future<void> switchTo(String id) async {
    final old = activeId;
    if (old != null && old != id) {
      await _safe(() => GeckoApi.hideIdentity(old));
    }
    activeId = id;
    tabs = const [];
    selectedTabId = null;
    homeTabId = null;
    notifyListeners();
    await refreshIdentities();
    final i = active;
    if (i == null) return;
    if (i.isLocked) return;
    await loadTabs();
    unawaited(_safe(() => GeckoApi.sweep(id)));
  }
  Future<void> loadTabs() async {
    final id = activeId;
    if (id == null) return;
    try {
      final r = await GeckoApi.listTabs(id);
      if (activeId != id) return;
      tabs = r.tabs;
      selectedTabId = r.selected ?? (r.tabs.isEmpty ? null : r.tabs.first.id);
    } on NativeFailure catch (e) {
      if (e.code != 'LOCKED') toast.value = e.toString();
      tabs = const [];
      selectedTabId = null;
    }
    notifyListeners();
  }
  Future<void> unlock(String id, {String? pin}) async {
    await GeckoApi.unlock(id, pin: pin);
    await refreshIdentities();
    if (id == activeId) await loadTabs();
  }
  Future<void> newTab({String? url}) async {
    final id = activeId;
    if (id == null) return;
    await _safe(() async {
      final t = await GeckoApi.openTab(id, url: url);
      await GeckoApi.selectTab(id, t.id);
      selectedTabId = t.id;
      homeTabId = null;
      await loadTabs();
    });
  }
  Future<void> selectTab(String tabId) async {
    final id = activeId;
    if (id == null) return;
    selectedTabId = tabId;
    notifyListeners();
    await _safe(() => GeckoApi.selectTab(id, tabId));
  }
  Future<void> closeTab(String tabId) async {
    final id = activeId;
    if (id == null) return;
    await _safe(() => GeckoApi.closeTab(id, tabId));
    await loadTabs();
    if (tabs.isEmpty) await newTab();
  }
  Future<void> go(String input) async {
    final id = activeId;
    final t = selectedTabId;
    if (id == null || t == null) return;
    await _safe(() => GeckoApi.navigate(id, t, input));
  }
  Future<void> navigateFromHome(String input) async {
    final id = activeId;
    if (id == null) return;
    final target = homeNavigationTabId(
      selectedTabId: selectedTabId,
      startupTabId: homeTabId,
      tabIds: tabs.map((tab) => tab.id),
    );
    if (target == null) {
      homeTabId = null;
      await newTab(url: input);
      return;
    }
    await _safe(() async {
      await GeckoApi.selectTab(id, target);
      selectedTabId = target;
      homeTabId = null;
      await GeckoApi.navigate(id, target, input);
      await loadTabs();
    });
  }
  Future<IdentityInfo?> create({required String name, required bool temporary, required int color, String closePolicy = 'manual', int ttl = 30}) async {
    try {
      final i = await GeckoApi.createIdentity(name: name, temporary: temporary, color: color, closePolicy: closePolicy, ttlMinutes: ttl);
      await refreshIdentities();
      return i;
    } on NativeFailure catch (e) {
      toast.value = e.toString();
      return null;
    }
  }
  Future<void> remove(String id, {String? confirm}) async {
    await GeckoApi.deleteIdentity(id, confirm: confirm);
    await _afterRemoval(id);
  }
  Future<void> _afterRemoval(String id) async {
    downloads.dropIdentity(id);
    try {
      await OfflineArticles.removeIdentity(id);
    } catch (_) {
      toast.value = 'Saved offline pages could not be erased';
    }
    identities = await GeckoApi.listIdentities();
    if (activeId == id) {
      activeId = null;
      tabs = const [];
      selectedTabId = null;
      if (identities.isEmpty) {
        await GeckoApi.createIdentity(name: 'Personal', temporary: false, color: 0x10B981);
        identities = await GeckoApi.listIdentities();
      }
      notifyListeners();
      await switchTo(identities.first.id);
    } else {
      notifyListeners();
    }
  }
  Future<void> acceptDownload(Map<Object?, Object?> offer, {required bool sessionMode}) async {
    final identity = (offer['identityId'] ?? '').toString();
    final token = (offer['token'] ?? '').toString();
    final url = Uri.tryParse((offer['url'] ?? '').toString());
    final name = (offer['name'] ?? 'download').toString();
    final mime = (offer['mime'] ?? '').toString();
    final length = (offer['length'] as num?)?.toInt() ?? -1;
    if (url == null) return;
    if (sessionMode || url.scheme != 'https') {
      _tokenOwner[token] = identity;
      downloads.trackSession(token: token, identityId: identity, url: url, fileName: name, mime: mime.isEmpty ? null : mime, total: length);
      await _safe(() => GeckoApi.downloadStart(identity, token, settings.maxDownloadMiB * 1024 * 1024));
    } else {
      await downloads.enqueue(url: url, fileName: name, mime: mime.isEmpty ? null : mime);
      if (token.isNotEmpty) await _safe(() => GeckoApi.downloadCancel(identity, token));
    }
  }
  Future<void> startVideoDownload({required String name, required String page, required String videoUrl, required String audioUrl, required int videoSize, required int audioSize}) async {
    final identity = activeId;
    if (identity == null) return;
    final token = 'yt${DateTime.now().microsecondsSinceEpoch}';
    _tokenOwner[token] = identity;
    downloads.trackSession(token: token, identityId: identity, url: Uri.parse(page), fileName: name, mime: audioUrl.isNotEmpty && videoUrl.isEmpty ? 'audio/mp4' : 'video/mp4', total: videoSize + audioSize);
    await _safe(() => GeckoApi.ytDownload(identity, token, name, videoUrl, audioUrl, videoSize, audioSize, settings.maxDownloadMiB * 1024 * 1024));
  }
  Future<void> declineDownload(Map<Object?, Object?> offer) async {
    final identity = (offer['identityId'] ?? '').toString();
    final token = (offer['token'] ?? '').toString();
    if (token.isEmpty) return;
    await _safe(() => GeckoApi.downloadCancel(identity, token));
  }
  void _onEvent(Map<Object?, Object?> e) {
    final type = (e['type'] ?? '').toString();
    switch (type) {
      case 'tab':
        final t = TabInfo.fromMap(e);
        if (t.identityId != activeId) return;
        final k = tabs.indexWhere((x) => x.id == t.id);
        if (k >= 0) {
          final old = tabs[k];
          final onlyProgress = old.loading && t.loading && old.progress != t.progress && old.url == t.url && old.title == t.title && old.pinned == t.pinned && old.canBack == t.canBack && old.canForward == t.canForward && old.secure == t.secure && old.blocked == t.blocked;
          final list = List<TabInfo>.of(tabs);
          list[k] = t;
          tabs = list;
          if (onlyProgress) {
            progressTick.value = t.progress;
          } else {
            notifyListeners();
          }
        }
        break;
      case 'tabList':
        if ((e['identityId'] ?? '').toString() != activeId) return;
        final rows = e['tabs'];
        if (rows is List) {
          tabs = [for (final r in rows) if (r is Map) TabInfo.fromMap(Map<Object?, Object?>.from(r))];
          if (!tabs.any((t) => t.id == selectedTabId)) selectedTabId = tabs.isEmpty ? null : tabs.first.id;
          notifyListeners();
        }
        break;
      case 'blocked':
        stats.bump(blocked: 1);
        break;
      case 'scrollDir':
        if ((e['identityId'] ?? '').toString() == activeId && (e['tabId'] ?? '').toString() == selectedTabId) scrollingDown.value = e['dir'] == 'down';
        break;
      case 'fullscreen':
        if ((e['identityId'] ?? '').toString() == activeId && (e['tabId'] ?? '').toString() == selectedTabId) fullscreen.value = e['on'] == true;
        break;
      case 'securityDegraded':
        securityWarning.value = (e['message'] ?? 'A security component did not start').toString();
        break;
      case 'blockedNavigation':
        stats.bump(blocked: 1);
        final reason = (e['reason'] ?? '').toString();
        final httpOnly = reason.startsWith('HTTPS-only');
        final confirmable = reason.contains('Domain Lock') || reason.startsWith('Potential phishing site') || httpOnly;
        if (e['redirect'] == true && confirmable &&
            ((e['url'] ?? '').toString().startsWith('https://') || (httpOnly && (e['url'] ?? '').toString().startsWith('http://'))) &&
            (e['identityId'] ?? '').toString() == activeId && (e['tabId'] ?? '').toString() == selectedTabId) {
          redirectWarning.value = Map<Object?, Object?>.from(e);
        } else {
          toast.value = (e['reason'] ?? 'A navigation was blocked').toString();
        }
        break;
      case 'identityLocked':
        unawaited(refreshIdentities());
        if ((e['identityId'] ?? '').toString() == activeId) {
          tabs = const [];
          selectedTabId = null;
          notifyListeners();
        }
        break;
      case 'identityUnlocked':
        unawaited(refreshIdentities());
        break;
      case 'identityRemoved':
        unawaited(_afterRemoval((e['identityId'] ?? '').toString()));
        stats.bump(wipe: 1);
        break;
      case 'permissionDenied':
        toast.value = 'Blocked ${(e['perm'] ?? '').toString()} request from ${Uri.tryParse((e['origin'] ?? '').toString())?.host ?? 'a site'}';
        break;
      case 'tabCrashed':
        toast.value = 'A tab crashed and was suspended';
        break;
      case 'download':
        downloadOffer.value = e;
        break;
      case 'incomingUrl':
        incomingUrl.value = (e['url'] ?? '').toString();
        break;
      case 'downloadProgress':
        downloads.sessionProgress((e['token'] ?? '').toString(), (e['received'] as num?)?.toInt() ?? 0, (e['total'] as num?)?.toInt() ?? -1);
        break;
      case 'downloadDone':
        unawaited(downloads.sessionDone((e['token'] ?? '').toString(), (e['path'] ?? '').toString(), (e['name'] ?? 'download').toString(), (e['size'] as num?)?.toInt() ?? 0));
        break;
      case 'downloadFailed':
        downloads.sessionFailed((e['token'] ?? '').toString(), (e['message'] ?? 'Download failed').toString());
        break;
    }
  }
  @override
  void dispose() {
    _sub?.cancel();
    downloadOffer.dispose();
    incomingUrl.dispose();
    redirectWarning.dispose();
    fullscreen.dispose();
    securityWarning.dispose();
    toast.dispose();
    progressTick.dispose();
    scrollingDown.dispose();
    super.dispose();
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/native_bridge.dart)"
cat > lib/services/native_bridge.dart <<'GHOSTLEAF_EOF'
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
class VaultEntry {
  final String id;
  final String name;
  final String mime;
  final int size;
  final String sha256;
  final int addedMs;
  const VaultEntry({
    required this.id,
    required this.name,
    required this.mime,
    required this.size,
    required this.sha256,
    required this.addedMs,
  });
  factory VaultEntry.fromJson(Map<String, dynamic> m) => VaultEntry(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? '').toString(),
        mime: (m['mime'] ?? 'application/octet-stream').toString(),
        size: (m['size'] as num?)?.toInt() ?? 0,
        sha256: (m['sha256'] ?? '').toString(),
        addedMs: (m['added'] as num?)?.toInt() ?? 0,
      );
}
class IntegrityReport {
  final bool rooted;
  final bool hooked;
  final bool debugger;
  final bool debuggable;
  final bool? certOk; // null = no official certificate configured at build time
  final String certSha256;
  final List<String> findings;
  const IntegrityReport({
    required this.rooted,
    required this.hooked,
    required this.debugger,
    required this.debuggable,
    required this.certOk,
    required this.certSha256,
    required this.findings,
  });
  static const IntegrityReport unknown = IntegrityReport(
    rooted: false,
    hooked: false,
    debugger: false,
    debuggable: false,
    certOk: null,
    certSha256: '',
    findings: <String>[],
  );
  bool get compromised => hooked || debugger || debuggable || certOk == false;
  bool get clean => findings.isEmpty;
  factory IntegrityReport.fromMap(Map<String, dynamic> m) {
    final raw = m['findings'];
    return IntegrityReport(
      rooted: m['root'] == true,
      hooked: m['hooks'] == true,
      debugger: m['debugger'] == true,
      debuggable: m['debuggable'] == true,
      certOk: m['certOk'] as bool?,
      certSha256: (m['cert'] ?? '').toString(),
      findings: raw is List<dynamic> ? raw.map((e) => e.toString()).toList() : <String>[],
    );
  }
}
class NativeBridge {
  static const MethodChannel _ch = MethodChannel('ghostleaf/native');
  static Future<String> tempDir() async => await _ch.invokeMethod<String>('tempDir') ?? '';
  static Future<String?> takeIncomingUrl() async {
    try {
      return await _ch.invokeMethod<String>('takeIncomingUrl');
    } catch (_) {
      return null;
    }
  }
  static Future<void> purgeTemp() async {
    await _ch.invokeMethod<void>('purgeTemp');
  }
  static Future<int> availableSpace() async =>
      await _ch.invokeMethod<int>('availableSpace') ?? 0;
  static Future<void> shareText(String text) async {
    await _ch.invokeMethod<bool>('shareText', <String, dynamic>{'text': text});
  }
  static Future<String> readDiagnostics() async =>
      await _ch.invokeMethod<String>('readDiagnostics') ?? 'No diagnostic data returned.';
  static Future<void> setScreenshotProtection(bool enabled) async {
    await _ch.invokeMethod<void>('setScreenshotProtection', <String, Object>{'enabled': enabled});
  }
  static Future<List<VaultEntry>> vaultList() async {
    final s = await _ch.invokeMethod<String>('vaultList') ?? '[]';
    final decoded = jsonDecode(s) as List<dynamic>;
    return [for (final e in decoded) VaultEntry.fromJson(e as Map<String, dynamic>)];
  }
  static Future<VaultEntry> vaultImport({
    required String path,
    required String name,
    required String mime,
    String? expectedSha256,
  }) async {
    final s = await _ch.invokeMethod<String>('vaultImport', <String, dynamic>{
          'path': path,
          'name': name,
          'mime': mime,
          'expected': expectedSha256 ?? '',
        }) ??
        '{}';
    return VaultEntry.fromJson(jsonDecode(s) as Map<String, dynamic>);
  }
  static Future<String> blobGet(String name) async =>
      await _ch.invokeMethod<String>('blobGet', <String, dynamic>{'name': name}) ?? '';
  static Future<void> blobPut(String name, String json) async {
    await _ch.invokeMethod<void>('blobPut', <String, dynamic>{'name': name, 'json': json});
  }
  static Future<Uint8List> vaultRead(String id, int maxBytes) async =>
      await _ch.invokeMethod<Uint8List>('vaultRead', <String, dynamic>{'id': id, 'max': maxBytes}) ?? Uint8List(0);
  static Future<bool> vaultExport(String id) async =>
      await _ch.invokeMethod<bool>('vaultExport', <String, dynamic>{'id': id}) ?? false;
  static Future<void> vaultDelete(String id) async {
    await _ch.invokeMethod<void>('vaultDelete', <String, dynamic>{'id': id});
  }
  static Future<void> vaultWipe() async {
    await _ch.invokeMethod<void>('vaultWipe');
  }
  static Future<String> privateDnsMode() async => await _ch.invokeMethod<String>('privateDnsMode') ?? 'unknown';
  static Future<String> scanQr() async {
    try {
      return await _ch.invokeMethod<String>('scanQr') ?? '';
    } catch (_) {
      return '';
    }
  }
  static Future<String> voiceSearch() async {
    try {
      return await _ch.invokeMethod<String>('voiceSearch') ?? '';
    } catch (_) {
      return '';
    }
  }
  static Future<bool> saveTextFile(String name, String mime, String text) async {
    try {
      return await _ch.invokeMethod<bool>('saveTextFile', <String, dynamic>{'name': name, 'mime': mime, 'text': text}) ?? false;
    } catch (_) {
      return false;
    }
  }
  static Future<String> pickTextFile() async {
    try {
      return await _ch.invokeMethod<String>('pickTextFile') ?? '';
    } catch (_) {
      return '';
    }
  }
  static Future<String> backupSeal(String text, String password) async =>
      await _ch.invokeMethod<String>('backupSeal', {'text': text, 'password': password}) ?? '';
  static Future<String> backupOpen(String text, String password) async =>
      await _ch.invokeMethod<String>('backupOpen', {'text': text, 'password': password}) ?? '';
  static Future<void> copySensitive(String text, {int seconds = 30}) async {
    await _ch.invokeMethod<bool>('copySensitive', {'text': text, 'seconds': seconds});
  }
  static Future<String> defaultBrowser() async {
    try {
      return await _ch.invokeMethod<String>('defaultBrowser') ?? 'failed';
    } catch (_) {
      return 'failed';
    }
  }
  static Future<bool> openWith(String uri, String mime) async =>
      await _ch.invokeMethod<bool>('openWith', <String, dynamic>{'uri': uri, 'mime': mime}) ?? false;
  static Future<String> vaultSaveToDevice(String id) async =>
      await _ch.invokeMethod<String>('vaultSaveToDevice', <String, dynamic>{'id': id}) ?? '';
  static Future<void> openNetworkSettings() async {
    await _ch.invokeMethod<void>('openNetworkSettings');
  }
  static Future<IntegrityReport> integrity(String expectedCertSha256) async {
    try {
      final m = await _ch.invokeMapMethod<String, dynamic>('integrity', <String, dynamic>{'expected': expectedCertSha256});
      return m == null ? IntegrityReport.unknown : IntegrityReport.fromMap(m);
    } catch (_) {
      return IntegrityReport.unknown;
    }
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/secure_stores.dart)"
cat > lib/services/secure_stores.dart <<'GHOSTLEAF_EOF'
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'native_bridge.dart';
class PasswordEntry {
  final String id;
  final String site;
  final String user;
  final String password;
  final String note;
  const PasswordEntry({
    required this.id,
    required this.site,
    required this.user,
    required this.password,
    required this.note,
  });
}
class PasswordStore extends ChangeNotifier {
  final List<PasswordEntry> items = [];
  bool _loaded = false;
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final s = await NativeBridge.blobGet('passwords');
    items.clear();
    if (s.isNotEmpty) {
      // Damaged data throws, so the store stays unloaded and nothing overwrites it.
      for (final e in jsonDecode(s) as List<dynamic>) {
        final m = e as Map<String, dynamic>;
        items.add(PasswordEntry(
          id: m['id'].toString(),
          site: m['site'].toString(),
          user: m['user'].toString(),
          password: m['password'].toString(),
          note: (m['note'] ?? '').toString(),
        ));
      }
    }
    _loaded = true;
    notifyListeners();
  }
  Future<void> _save() => NativeBridge.blobPut(
        'passwords',
        jsonEncode([
          for (final p in items)
            <String, String>{'id': p.id, 'site': p.site, 'user': p.user, 'password': p.password, 'note': p.note},
        ]),
      );
  Future<void> upsert(PasswordEntry e) async {
    await ensureLoaded();
    final i = items.indexWhere((x) => x.id == e.id);
    if (i >= 0) {
      items[i] = e;
    } else {
      items.insert(0, e);
    }
    notifyListeners();
    await _save();
  }
  Future<void> remove(PasswordEntry e) async {
    await ensureLoaded();
    items.removeWhere((x) => x.id == e.id);
    notifyListeners();
    await _save();
  }
  Future<void> clearAll() async {
    items.clear();
    _loaded = true;
    notifyListeners();
    await _save();
  }
  void forget() {
    items.clear();
    _loaded = false;
    notifyListeners();
  }
  static String newId() => '${DateTime.now().microsecondsSinceEpoch}${math.Random.secure().nextInt(1 << 20)}';
}
/// Article text saved with Reading List items so they can be read without a connection. Stored in the encrypted blob store.
class OfflineArticles {
  static const int _max = 40;
  static Future<void> _queue = Future<void>.value();

  /// Every change reads then rewrites one blob, so changes run one at a time.
  static Future<void> _locked(Future<void> Function() change) {
    final next = _queue.then((_) => change());
    _queue = next.catchError((Object _) {});
    return next;
  }
  static Future<Map<String, dynamic>> _all() async {
    final raw = await NativeBridge.blobGet('offline');
    if (raw.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }
  static Future<void> save(String identityId, String url, String title, List<List<String>> blocks) => _locked(() async {
    final all = await _all();
    final key = '$identityId|$url';
    all.remove(key);
    all[key] = {'t': title, 'b': blocks};
    while (all.length > _max) {
      all.remove(all.keys.first);
    }
    await NativeBridge.blobPut('offline', jsonEncode(all));
  });
  static Future<Set<String>> urls(String identityId) async {
    final all = await _all();
    final prefix = '$identityId|';
    return {for (final k in all.keys) if (k.startsWith(prefix)) k.substring(prefix.length)};
  }
  static Future<Map<String, dynamic>?> load(String identityId, String url) async {
    final v = (await _all())['$identityId|$url'];
    return v is Map ? Map<String, dynamic>.from(v) : null;
  }
  static Future<void> remove(String identityId, String url) => _locked(() async {
    final all = await _all();
    if (all.remove('$identityId|$url') != null) await NativeBridge.blobPut('offline', jsonEncode(all));
  });

  static Future<void> removeIdentity(String identityId) => _locked(() async {
    final all = await _all();
    final prefix = '$identityId|';
    final before = all.length;
    all.removeWhere((k, _) => k.startsWith(prefix));
    if (all.length != before) await NativeBridge.blobPut('offline', jsonEncode(all));
  });

  /// Writes without reading first, so a damaged file is replaced too.
  static Future<void> clearAll() => _locked(() => NativeBridge.blobPut('offline', '{}'));
}

String generatePassword({int length = 20}) {
  const chars = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#\$%^&*-_=+?';
  final r = math.Random.secure();
  return String.fromCharCodes([for (var i = 0; i < length; i++) chars.codeUnitAt(r.nextInt(chars.length))]);
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/services/settings_store.dart)"
cat > lib/services/settings_store.dart <<'GHOSTLEAF_EOF'
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../security/security_shield.dart';
class AppSettings extends ChangeNotifier {
  AppSettings._(this._p);
  final SharedPreferences _p;
  static Future<AppSettings> load() async => AppSettings._(await SharedPreferences.getInstance());
  Future<void> _set(String key, Object value) async {
    if (value is bool) {
      await _p.setBool(key, value);
    } else if (value is int) {
      await _p.setInt(key, value);
    } else if (value is String) {
      await _p.setString(key, value);
    }
    notifyListeners();
  }
  SearchEngine get searchEngine {
    final i = _p.getInt('searchEngine') ?? 0;
    return SearchEngine.values[math.max(0, math.min(i, SearchEngine.values.length - 1))];
  }
  Future<void> setSearchEngine(SearchEngine e) => _set('searchEngine', e.index);
  String get searxBase => _p.getString('searxBase') ?? '';
  Future<void> setSearxBase(String v) => _set('searxBase', v.trim());
  int get dohMode => _p.getInt('dohMode') ?? 2;
  Future<void> setDohMode(int v) => _set('dohMode', v);
  int get dohProvider => _p.getInt('dohProvider') ?? 0;
  Future<void> setDohProvider(int v) => _set('dohProvider', v);
  String get dohCustom => _p.getString('dohCustom') ?? '';
  Future<void> setDohCustom(String v) => _set('dohCustom', v.trim());
  bool get blockWebRtc => _p.getBool('blockWebRtc') ?? false;
  Future<void> setBlockWebRtc(bool v) => _set('blockWebRtc', v);
  bool get fingerprintProtection => _p.getBool('fingerprintProtection') ?? false;
  Future<void> setFingerprintProtection(bool v) => _set('fingerprintProtection', v);
  bool get cosmeticCleanup => _p.getBool('cosmeticCleanup') ?? true;
  Future<void> setCosmeticCleanup(bool v) => _set('cosmeticCleanup', v);
  bool get maximumSecurity => _p.getBool('maximumSecurity') ?? false;
  Future<void> setMaximumSecurity(bool v) => _set('maximumSecurity', v);
  bool get useTor => _p.getBool('useTor') ?? false;
  Future<void> setUseTor(bool v) => _set('useTor', v);
  bool get blockRiskyDownloads => _p.getBool('blockRiskyDownloads') ?? true;
  Future<void> setBlockRiskyDownloads(bool v) => _set('blockRiskyDownloads', v);
  bool get safeBrowsing => _p.getBool('safeBrowsing') ?? true;
  Future<void> setSafeBrowsing(bool v) => _set('safeBrowsing', v);
  bool get androidAutofill => _p.getBool('androidAutofill') ?? true;
  Future<void> setAndroidAutofill(bool v) => _set('androidAutofill', v);
  int get pageTextZoom => (_p.getInt('pageTextZoom') ?? 100).clamp(50, 200).toInt();
  Future<void> setPageTextZoom(int v) => _set('pageTextZoom', v.clamp(50, 200));
  bool get allowAutoplay => _p.getBool('allowAutoplay') ?? true;
  Future<void> setAllowAutoplay(bool v) => _set('allowAutoplay', v);
  bool get domainLockEnabled => _p.getBool('domainLockEnabled') ?? true;
  Future<void> setDomainLockEnabled(bool v) => _set('domainLockEnabled', v);
  bool get bankingOnlyMode => _p.getBool('bankingOnlyMode') ?? false;
  Future<void> setBankingOnlyMode(bool v) => _set('bankingOnlyMode', v);
  bool get appLock => _p.getBool('appLock') ?? true;
  Future<void> setAppLock(bool v) => _set('appLock', v);
  bool get restoreSession => _p.getBool('restoreSession') ?? false;
  Future<void> setRestoreSession(bool v) => _set('restoreSession', v);
  String? _tgRaw;
  Map<String, String> _tgMap = <String, String>{};
  Map<String, String> get tabGroups {
    final raw = _p.getString('tabGroups');
    if (raw != null && raw == _tgRaw) return Map<String, String>.of(_tgMap);
    var out = <String, String>{};
    if (raw != null && raw.isNotEmpty) {
      try {
        final m = jsonDecode(raw);
        if (m is Map) out = {for (final e in m.entries) e.key.toString(): e.value.toString()};
      } catch (_) {/* damaged value: start again */}
    }
    _tgRaw = raw;
    _tgMap = out;
    return Map<String, String>.of(out);
  }
  Future<void> setTabGroup(String tabId, String? group) async {
    final m = tabGroups;
    if (group == null || group.trim().isEmpty) {
      m.remove(tabId);
    } else {
      m[tabId] = group.trim();
    }
    await _set('tabGroups', jsonEncode(m));
  }
  String? _ssRaw;
  Map<String, dynamic> _ssMap = <String, dynamic>{};
  Map<String, dynamic> get siteSettings {
    final raw = _p.getString('siteSettings');
    if (raw != null && raw == _ssRaw) return Map<String, dynamic>.of(_ssMap);
    var out = <String, dynamic>{};
    if (raw != null && raw.isNotEmpty) {
      try {
        final m = jsonDecode(raw);
        if (m is Map) out = {for (final e in m.entries) e.key.toString(): e.value};
      } catch (_) {/* damaged value: start again */}
    }
    _ssRaw = raw;
    _ssMap = out;
    return Map<String, dynamic>.of(out);
  }
  Map<String, dynamic>? siteSetting(String host) {
    final v = siteSettings[host.toLowerCase()];
    return v is Map ? {for (final e in v.entries) e.key.toString(): e.value} : null;
  }
  Future<void> clearSiteSettings() => _set('siteSettings', '{}');
  Future<void> saveSiteSetting(String host, {bool desktop = false, int? zoom}) async {
    final m = siteSettings;
    final key = host.toLowerCase();
    if (!desktop && zoom == null) {
      m.remove(key);
    } else {
      m[key] = {'d': desktop, if (zoom != null) 'z': zoom.clamp(50, 200)};
    }
    await _set('siteSettings', jsonEncode(m));
  }
  bool get clearOnExit => _p.getBool('clearOnExit') ?? false;
  Future<void> setClearOnExit(bool v) => _set('clearOnExit', v);
  bool get webForceDark => _p.getBool('webForceDark') ?? false;
  Future<void> setWebForceDark(bool v) => _set('webForceDark', v);
  bool get searchSuggestions => _p.getBool('searchSuggestions') ?? false;
  Future<void> setSearchSuggestions(bool v) => _set('searchSuggestions', v);
  String get homepage => _p.getString('homepage') ?? '';
  Future<void> setHomepage(String v) => _set('homepage', v.trim());
  bool get showLibrary => _p.getBool('showLibrary') ?? false;
  Future<void> setShowLibrary(bool v) => _set('showLibrary', v);
  bool get showRecentlyVisited => _p.getBool('showRecentlyVisited') ?? false;
  Future<void> setShowRecentlyVisited(bool v) => _set('showRecentlyVisited', v);
  String get themeMode => _p.getString('themeMode') ?? 'dark';
  Future<void> setThemeMode(String v) => _set('themeMode', v);
  int get accentColor => _p.getInt('accentColor') ?? 0;
  Future<void> setAccentColor(int v) => _set('accentColor', v);
  // Only appearance and convenience settings travel in a backup. Security switches (app lock, safe browsing,
  // WebRTC, Tor, DNS, integrity and the like) are never exported or restored, so a backup cannot weaken the browser.
  static const Set<String> _backupBool = {'hideBarsOnScroll', 'addressAtBottom', 'allowAutoplay', 'compactMode', 'cosmeticCleanup', 'restoreSession', 'searchSuggestions', 'showLibrary', 'showRecentlyVisited', 'webForceDark', 'webHighContrast'};
  static const Set<String> _backupString = {'homepage', 'quickTiles', 'siteSettings', 'tabGroups', 'themeMode', 'searchEngine'};
  static const Set<String> _backupNumber = {'appFontScale', 'pageTextZoom', 'webTextScale', 'accentColor', 'appTextColor', 'webBackgroundColor', 'webTextColor'};
  Map<String, Object> exportAll() {
    final out = <String, Object>{};
    for (final k in _p.getKeys()) {
      final v = _p.get(k);
      if (v == null) continue;
      if ((_backupBool.contains(k) && v is bool) || (_backupString.contains(k) && v is String) || (_backupNumber.contains(k) && (v is int || v is double))) out[k] = v;
    }
    return out;
  }
  Future<void> importAll(Map<String, dynamic> m) async {
    for (final e in m.entries) {
      final k = e.key;
      final v = e.value;
      if (_backupBool.contains(k) && v is bool) {
        await _p.setBool(k, v);
      } else if (_backupString.contains(k) && v is String && v.length <= 20000) {
        if (k == 'homepage' && v.isNotEmpty && !v.startsWith('https://')) continue;
        await _p.setString(k, v);
      } else if (_backupNumber.contains(k) && v is int) {
        await _p.setInt(k, v);
      } else if (_backupNumber.contains(k) && v is double && v.isFinite) {
        await _p.setDouble(k, v);
      }
    }
    notifyListeners();
  }
  bool get hideBarsOnScroll => _p.getBool('hideBarsOnScroll') ?? false;
  Future<void> setHideBarsOnScroll(bool v) => _set('hideBarsOnScroll', v);
  bool get addressAtBottom => _p.getBool('addressAtBottom') ?? false;
  Future<void> setAddressAtBottom(bool v) => _set('addressAtBottom', v);
  List<List<String>> get quickTiles {
    final raw = _p.getString('quickTiles');
    if (raw == null) {
      return [
        ['DuckDuckGo', 'https://duckduckgo.com'],
        ['YouTube', 'https://www.youtube.com'],
        ['Wikipedia', 'https://www.wikipedia.org'],
        ['GitHub', 'https://github.com'],
      ];
    }
    try {
      final d = jsonDecode(raw);
      if (d is List) return [for (final e in d) if (e is List && e.length >= 2) [e[0].toString(), e[1].toString()]];
    } catch (_) {/* damaged value: start again */}
    return <List<String>>[];
  }
  Future<void> setQuickTiles(List<List<String>> tiles) => _set('quickTiles', jsonEncode(tiles));
  bool get compactMode => _p.getBool('compactMode') ?? false;
  Future<void> setCompactMode(bool v) => _set('compactMode', v);
  int get appFontScale => (_p.getInt('appFontScale') ?? 100).clamp(100, 150).toInt();
  Future<void> setAppFontScale(int v) => _set('appFontScale', v.clamp(100, 150));
  int get appTextColor => (_p.getInt('appTextColor') ?? 0).clamp(0, 3).toInt();
  Future<void> setAppTextColor(int v) => _set('appTextColor', v.clamp(0, 3));
  int get webTextScale => (_p.getInt('webTextScale') ?? 100).clamp(100, 200).toInt();
  Future<void> setWebTextScale(int v) => _set('webTextScale', v.clamp(100, 200));
  int get webTextColor => (_p.getInt('webTextColor') ?? 0).clamp(0, 4).toInt();
  Future<void> setWebTextColor(int v) => _set('webTextColor', v.clamp(0, 4));
  int get webBackgroundColor => (_p.getInt('webBackgroundColor') ?? 0).clamp(0, 4).toInt();
  Future<void> setWebBackgroundColor(int v) => _set('webBackgroundColor', v.clamp(0, 4));
  bool get webHighContrast => _p.getBool('webHighContrast') ?? false;
  Future<void> setWebHighContrast(bool v) => _set('webHighContrast', v);
  Future<void> resetAccessibility() async {
    await _p.setInt('appFontScale', 100);
    await _p.setInt('appTextColor', 0);
    await _p.setInt('webTextScale', 100);
    await _p.setInt('webTextColor', 0);
    await _p.setInt('webBackgroundColor', 0);
    await _p.setBool('webHighContrast', false);
    notifyListeners();
  }
  bool get screenshotProtection => _p.getBool('screenshotProtection') ?? true;
  Future<void> setScreenshotProtection(bool v) => _set('screenshotProtection', v);
  bool get strictIntegrity => _p.getBool('strictIntegrity') ?? const String.fromEnvironment('EXPECTED_CERT_SHA256') != '';
  Future<void> setStrictIntegrity(bool v) => _set('strictIntegrity', v);
  bool get panicWipesVault => _p.getBool('panicWipesVault') ?? false;
  Future<void> setPanicWipesVault(bool v) => _set('panicWipesVault', v);
  int get maxDownloadMiB => 0; // No fixed per-file size cap; low-storage guard remains active.
  Future<void> setMaxDownloadMiB(int v) => _set('maxDownloadMiB', v);
  int get segments => _p.getInt('segments') ?? 4;
  Future<void> setSegments(int v) => _set('segments', v);
  Map<String, Object?> _filterConfig(String identityId) {
    final raw = _p.getString('filterConfig.$identityId');
    Map<String, dynamic> saved = <String, dynamic>{};
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) saved = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    final stored = saved['categories'] is Map
        ? Map<String, dynamic>.from(saved['categories'] as Map)
        : <String, dynamic>{};
    return <String, Object?>{
      'categories': <String, bool>{
        for (final key in const ['advertising', 'analytics', 'social', 'attribution'])
          key: stored[key] != false,
        'adult': stored['adult'] == true,
        'learned': stored['learned'] != false,
      },
      'allow': saved['allow'] is List ? List<String>.from((saved['allow'] as List).whereType<String>()) : <String>[],
      'block': saved['block'] is List ? List<String>.from((saved['block'] as List).whereType<String>()) : <String>[],
    };
  }
  Map<String, bool> filterCategories(String identityId) =>
      Map<String, bool>.from(_filterConfig(identityId)['categories'] as Map);
  List<String> filterExceptions(String identityId, String action) =>
      List<String>.from(_filterConfig(identityId)[action] as List);
  Future<void> setFilterCategory(String identityId, String category, bool enabled) async {
    const valid = {'advertising', 'analytics', 'social', 'attribution', 'adult', 'learned'};
    if (!valid.contains(category)) throw ArgumentError('Unknown filter category');
    final config = _filterConfig(identityId);
    final categories = Map<String, bool>.from(config['categories'] as Map);
    categories[category] = enabled;
    config['categories'] = categories;
    await _set('filterConfig.$identityId', jsonEncode(config));
  }
  Future<void> addFilterException(String identityId, String action, String rawHost) async {
    if (action != 'allow' && action != 'block') throw ArgumentError('Invalid exception action');
    final host = rawHost.trim().toLowerCase().replaceFirst(RegExp(r'\.$'), '');
    final validHost = host.length <= 253 &&
        RegExp(r'^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)(?:\.(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?))+$').hasMatch(host);
    if (!validHost) throw ArgumentError('Enter a valid domain name, such as example.com');
    final config = _filterConfig(identityId);
    final opposite = action == 'allow' ? 'block' : 'allow';
    final oppositeList = List<String>.from(config[opposite] as List)..remove(host);
    final target = List<String>.from(config[action] as List);
    if (!target.contains(host)) target.add(host);
    config[opposite] = oppositeList;
    config[action] = target;
    await _set('filterConfig.$identityId', jsonEncode(config));
  }
  Future<void> removeFilterException(String identityId, String action, String host) async {
    final config = _filterConfig(identityId);
    final values = List<String>.from(config[action] as List)..remove(host);
    config[action] = values;
    await _set('filterConfig.$identityId', jsonEncode(config));
  }
}
class PrivacyStats extends ChangeNotifier {
  int blockedNavigations = 0;
  int linksCleaned = 0;
  int fingerprintAttempts = 0;
  int cookiesDeleted = 0;
  int tabsExpired = 0;
  int downloadsSecured = 0;
  int wipes = 0;
  void bump({
    int blocked = 0,
    int links = 0,
    int fingerprint = 0,
    int cookies = 0,
    int expired = 0,
    int downloads = 0,
    int wipe = 0,
  }) {
    blockedNavigations += blocked;
    linksCleaned += links;
    fingerprintAttempts += fingerprint;
    cookiesDeleted += cookies;
    tabsExpired += expired;
    downloadsSecured += downloads;
    wipes += wipe;
    notifyListeners();
  }
  void reset() {
    blockedNavigations = 0;
    linksCleaned = 0;
    fingerprintAttempts = 0;
    cookiesDeleted = 0;
    tabsExpired = 0;
    downloadsSecured = 0;
    wipes = 0;
    notifyListeners();
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/ui/browser_screen.dart)"
cat > lib/ui/browser_screen.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'dart:convert';
import 'dart:io' show HttpClient;
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../security/security_shield.dart';
import '../security/threat_heuristics.dart';
import '../services/download_manager.dart';
import '../services/download_utils.dart';
import '../services/gecko_api.dart';
import '../services/identity_controller.dart';
import '../services/native_bridge.dart';
import '../services/secure_stores.dart';
import '../services/settings_store.dart';
import 'gecko_view.dart';
import 'identity_screens.dart';
import 'screens.dart';
import 'vault_screens.dart';
const String _kExpectedCert = String.fromEnvironment('EXPECTED_CERT_SHA256');
class _Suggestion {
  const _Suggestion(this.text, this.title, this.isPage);
  final String text;
  final String title;
  final bool isPage;
}
class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key, required this.settings});
  final AppSettings settings;
  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}
class _BrowserScreenState extends State<BrowserScreen> with WidgetsBindingObserver {
  late final PrivacyStats _stats = PrivacyStats();
  late final DownloadManager _downloads = DownloadManager(settings: widget.settings, stats: _stats);
  late final IdentityController _c = IdentityController(settings: widget.settings, stats: _stats, downloads: _downloads);
  final PasswordStore _passwords = PasswordStore();
  final TextEditingController _urlCtl = TextEditingController();
  final FocusNode _urlFocus = FocusNode();
  IntegrityReport _integrity = IntegrityReport.unknown;
  bool _booted = false;
  bool _showHome = true;
  bool _returnedFromBackground = false;
  Future<List<Map<Object?, Object?>>> _homeHistory = Future.value(const <Map<Object?, Object?>>[]);
  String _shownUrl = '';
  AppSettings get _s => widget.settings;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _c.addListener(_syncUrl);
    _c.scrollingDown.addListener(_onScrollDir);
    _s.addListener(_onSettingsChanged);
    _c.downloadOffer.addListener(_onOffer);
    _c.incomingUrl.addListener(_onIncomingUrl);
    _c.redirectWarning.addListener(_onRedirectWarning);
    _c.fullscreen.addListener(_onFullscreen);
    _c.securityWarning.addListener(_onSecurityWarning);
    _c.toast.addListener(_onToast);
    _urlFocus.addListener(_onUrlFocus);
    unawaited(_boot());
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c.removeListener(_syncUrl);
    _c.scrollingDown.removeListener(_onScrollDir);
    _s.removeListener(_onSettingsChanged);
    _c.downloadOffer.removeListener(_onOffer);
    _c.incomingUrl.removeListener(_onIncomingUrl);
    _c.redirectWarning.removeListener(_onRedirectWarning);
    _c.fullscreen.removeListener(_onFullscreen);
    _c.securityWarning.removeListener(_onSecurityWarning);
    _c.toast.removeListener(_onToast);
    _urlFocus.removeListener(_onUrlFocus);
    _tabFilter.dispose();
    _thumbVersion.dispose();
    _suggTimer?.cancel();
    _c.dispose();
    _downloads.dispose();
    _stats.dispose();
    _urlCtl.dispose();
    _urlFocus.dispose();
    super.dispose();
  }
  Future<void> _boot() async {
    _integrity = await NativeBridge.integrity(_kExpectedCert);
    await NativeBridge.purgeTemp();
    if (!_integrity.compromised || !_s.strictIntegrity) {
      await _c.start();
      await GeckoApi.setCosmetic(_c.activeId ?? '', _s.cosmeticCleanup).then((_) {}, onError: (Object _) {});
      await GeckoApi.setAccessibility('').then((_) {}, onError: (Object _) {});
    }
    final homeIdentity = _c.activeId;
    if (homeIdentity != null) _homeHistory = GeckoApi.history(homeIdentity);
    if (mounted) setState(() { _booted = true; _showHome = true; });
    final incoming = await NativeBridge.takeIncomingUrl();
    if (incoming != null && incoming.isNotEmpty && mounted) {
      unawaited(_openIncoming(incoming));
    } else if (_s.homepage.isNotEmpty && mounted && _c.activeId != null && _c.tabs.isEmpty) {
      unawaited(_navigateFromHome(_s.homepage));
    }
  }
  void _onIncomingUrl() {
    final u = _c.incomingUrl.value;
    if (u == null || u.isEmpty || !mounted) return;
    _c.incomingUrl.value = null;
    unawaited(_openIncoming(u));
  }
  /// Opens a link another app sent to GhostLeaf (it is the system "open with" target). Plain http is upgraded to https.
  Future<void> _openIncoming(String raw) async {
    // Give the resume handler (which shows Home) time to run first.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final u = Uri.tryParse(raw);
    if (u == null || !(u.scheme == 'https' || u.scheme == 'http') || u.host.isEmpty) return;
    final target = u.scheme == 'http' ? u.replace(scheme: 'https').toString() : u.toString();
    await _navigateFromHome(target);
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _returnedFromBackground = true;
      unawaited(GeckoApi.appState(foreground: false).then((_) {}, onError: (Object _) {}));
    } else if (state == AppLifecycleState.resumed) {
      if (_returnedFromBackground) {
        _returnedFromBackground = false;
        _urlFocus.unfocus();
        if (mounted) {
          setState(() => _showHome = true);
          _shownUrl = '';
          _urlCtl.clear();
        }
      }
      unawaited(() async {
        try {
          await GeckoApi.appState(foreground: true);
          await _c.refreshIdentities();
          final a = _c.active;
          if (a != null && !a.isLocked && _c.tabs.isEmpty) await _c.loadTabs();
        } catch (_) {
        }
      }());
    }
  }
  void _onSettingsChanged() {
    unawaited(GeckoApi.setAccessibility('').then((_) {}, onError: (Object _) {}));
  }
  Future<void> _scanQr() async {
    final text = (await NativeBridge.scanQr()).trim();
    if (text.isEmpty || !mounted) return;
    final shown = text.length > 300 ? '${text.substring(0, 300)}…' : text;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('QR code scanned'),
        content: SelectableText(shown),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Copy only')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Open / search')),
        ],
      ),
    );
    if (go == true) {
      unawaited(_submit(text));
    } else if (go == false) {
      await Clipboard.setData(ClipboardData(text: text));
      _toast('Copied');
    }
  }
  String _siteKey = '';
  Future<void> _applySite(TabInfo t) async {
    final id = _c.activeId;
    if (id == null) return;
    final p = _s.siteSetting(t.host);
    final z = p != null && p['z'] is num ? (p['z'] as num).toInt() : _s.pageTextZoom;
    try {
      await GeckoApi.setPageZoom(id, z);
      if (p != null && p['d'] == true) await GeckoApi.setDesktopMode(id, t.id, true);
    } catch (_) {/* best effort */}
  }
  Future<void> _siteSettings() async {
    final tab = _c.selected;
    if (tab == null || tab.host.isEmpty) return _toast('Open a webpage first');
    final cur = _s.siteSetting(tab.host);
    var desktop = cur != null && cur['d'] == true;
    var custom = cur != null && cur['z'] is num;
    var zoom = custom ? (cur['z'] as num).toDouble() : _s.pageTextZoom.toDouble();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text('Settings for ${tab.host}'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Always request desktop site'), value: desktop, onChanged: (v) => set(() => desktop = v)),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Own text size for this site'), value: custom, onChanged: (v) => set(() => custom = v)),
            if (custom) Slider(value: zoom.clamp(50, 200), min: 50, max: 200, divisions: 30, label: '${zoom.round()}%', onChanged: (v) => set(() => zoom = v)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, 'reset'), child: const Text('Reset')),
            FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (res == null) return;
    if (res == 'reset') {
      await _s.saveSiteSetting(tab.host);
    } else {
      await _s.saveSiteSetting(tab.host, desktop: desktop, zoom: custom ? zoom.round() : null);
    }
    _siteKey = '';
    await _applySite(tab);
    _toast(res == 'reset' ? 'Site settings reset' : 'Saved for ${tab.host}');
  }
  void _syncUrl() {
    final cur = _c.selected;
    if (cur != null && !_showHome && cur.host.isNotEmpty) {
      final key = '${cur.id}|${cur.host}';
      if (key != _siteKey) {
        _siteKey = key;
        _c.scrollingDown.value = false;
        unawaited(_applySite(cur));
      }
    }
    final t = _c.selected;
    final u = _showHome ? '' : (t?.url ?? '');
    if (u != _shownUrl && !_urlFocus.hasFocus) {
      _shownUrl = u;
      _urlCtl.value = TextEditingValue(
        text: u,
        selection: TextSelection.collapsed(offset: u.length),
      );
    }
  }
  void _onToast() {
    final m = _c.toast.value;
    if (m == null || !mounted) return;
    _c.toast.value = null;
    _toast(m);
  }
  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m), duration: const Duration(seconds: 4)));
  }
  void _onSecurityWarning() {
    if (mounted) setState(() {});
  }
  void _onFullscreen() {
    final on = _c.fullscreen.value;
    unawaited(SystemChrome.setEnabledSystemUIMode(on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge));
    if (mounted) setState(() {});
  }
  bool _redirectDialogOpen = false;
  void _onRedirectWarning() {
    final warning = _c.redirectWarning.value;
    if (warning == null || !mounted || _redirectDialogOpen) return;
    _c.redirectWarning.value = null;
    _redirectDialogOpen = true;
    unawaited(_showRedirectWarning(warning).whenComplete(() => _redirectDialogOpen = false));
  }
  Future<void> _showRedirectWarning(Map<Object?, Object?> warning) async {
    final identityId = (warning['identityId'] ?? '').toString();
    final tabId = (warning['tabId'] ?? '').toString();
    final destination = (warning['url'] ?? '').toString();
    final from = (warning['from'] ?? 'current site').toString();
    final to = (warning['to'] ?? Uri.tryParse(destination)?.host ?? 'unknown site').toString();
    final reason = (warning['reason'] ?? '').toString();
    final phishing = reason.startsWith('Potential phishing site');
    final httpOnly = reason.startsWith('HTTPS-only');
    if (identityId.isEmpty || tabId.isEmpty || destination.isEmpty || !(destination.startsWith('https://') || (httpOnly && destination.startsWith('http://')))) return;
    final choice = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF111827),
          icon: const Icon(Icons.shield_outlined, color: Color(0xFFFBBF24), size: 34),
          title: Text(phishing ? 'Potential phishing site blocked' : httpOnly ? 'This site is not encrypted' : 'Redirect stopped by Domain Lock',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(phishing
                ? 'GhostLeaf detected warning signs in this website address. The page was stopped before it could load.'
                : httpOnly
                    ? 'This address uses plain http. Anything you type or send on it can be read by others on the network.'
                    : 'This page tried to move you to a different website automatically.',
                style: const TextStyle(color: Color(0xFFE5E7EB))),
            if (phishing) ...[
              const SizedBox(height: 10),
              Text(reason.replaceFirst('Potential phishing site blocked: ', ''),
                  style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 12)),
            ],
            const SizedBox(height: 14),
            const Text('FROM', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, fontWeight: FontWeight.bold)),
            SelectableText(from, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text('DESTINATION', style: TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.bold)),
            SelectableText(to, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(phishing
                ? 'Proceed once allows only this exact URL one time. GhostLeaf will check later navigations again.'
                : httpOnly
                ? 'Proceed once opens only this page over http. Do not enter passwords or card details on it.'
                : 'Open once approves only this destination navigation. Domain Lock stays enabled for later redirects.',
                style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 12)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay here', style: TextStyle(color: Color(0xFFE5E7EB)))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(phishing || httpOnly ? 'Proceed once' : 'Open once')),
          ],
        ),
    );
    if (choice == true && mounted && _c.activeId == identityId && _c.selectedTabId == tabId) {
      try {
        if (phishing || httpOnly) {
          await GeckoApi.approveNavigationOnce(identityId, tabId, destination);
        } else {
          await GeckoApi.navigate(identityId, tabId, destination);
        }
        await _c.loadTabs();
      } on NativeFailure catch (e) {
        _toast(e.toString());
      }
    }
  }
  List<_Suggestion> _sugg = const <_Suggestion>[];
  Timer? _suggTimer;
  void _onScrollDir() {
    if (mounted && _s.hideBarsOnScroll) setState(() {});
  }
  void _onUrlFocus() {
    if (!_urlFocus.hasFocus) _sugg = const <_Suggestion>[];
    if (mounted) setState(() {});
  }
  void _onUrlChanged(String q) {
    _suggTimer?.cancel();
    final text = q.trim();
    if (text.isEmpty) {
      if (_sugg.isNotEmpty && mounted) setState(() => _sugg = const <_Suggestion>[]);
      return;
    }
    _suggTimer = Timer(const Duration(milliseconds: 200), () => unawaited(_loadSuggestions(text)));
  }
  Future<void> _loadSuggestions(String text) async {
    final out = <_Suggestion>[];
    final id = _c.activeId;
    if (id != null) {
      try {
        final rows = await GeckoApi.history(id);
        final low = text.toLowerCase();
        final seen = <String>{};
        for (final r in rows) {
          final url = (r['url'] ?? '').toString();
          final title = (r['title'] ?? '').toString();
          if (url.isEmpty || !seen.add(url)) continue;
          if (url.toLowerCase().contains(low) || title.toLowerCase().contains(low)) {
            out.add(_Suggestion(url, title.isEmpty ? url : title, true));
            if (out.length >= 4) break;
          }
        }
      } catch (_) {/* history unavailable */}
    }
    if (_s.searchSuggestions && !_s.useTor && !text.contains('://')) {
      final remote = await _fetchSuggestions(text);
      for (final r in remote) {
        if (out.length >= 9) break;
        out.add(_Suggestion(r, r, false));
      }
    }
    if (!mounted || _urlCtl.text.trim() != text || !_urlFocus.hasFocus) return;
    setState(() => _sugg = out);
  }
  /// Sends the typed text to the chosen search engine, only when the person turned suggestions on.
  Future<List<String>> _fetchSuggestions(String text) async {
    final Uri u;
    switch (_s.searchEngine) {
      case SearchEngine.duckDuckGo:
        u = Uri.https('duckduckgo.com', '/ac/', {'q': text, 'type': 'list'});
        break;
      case SearchEngine.brave:
        u = Uri.https('search.brave.com', '/api/suggest', {'q': text});
        break;
      case SearchEngine.google:
        u = Uri.https('suggestqueries.google.com', '/complete/search', {'client': 'firefox', 'q': text});
        break;
      case SearchEngine.bing:
        u = Uri.https('api.bing.com', '/osjson.aspx', {'query': text});
        break;
      case SearchEngine.ecosia:
        u = Uri.https('ac.ecosia.org', '/autocomplete', {'q': text, 'type': 'list'});
        break;
      case SearchEngine.startpage:
      case SearchEngine.searxng:
        return const <String>[];
    }
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    try {
      final req = await client.getUrl(u).timeout(const Duration(seconds: 3));
      req.headers.set('Accept', 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) return const <String>[];
      final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 3));
      final data = jsonDecode(body);
      final out = <String>[];
      if (data is List && data.length > 1 && data[1] is List) {
        for (final e in data[1] as List) {
          if (e is String) {
            out.add(e);
          } else if (e is Map && e['phrase'] != null) {
            out.add(e['phrase'].toString());
          } else if (e is Map && e['q'] != null) {
            out.add(e['q'].toString());
          }
        }
      }
      return out.where((e) => e.trim().isNotEmpty && e.length < 120).take(6).toList();
    } catch (_) {
      return const <String>[];
    } finally {
      client.close(force: true);
    }
  }
  Widget _suggestionList() {
    return Container(
      color: kBar,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          for (final sg in _sugg)
            ListTile(
              dense: true,
              leading: Icon(sg.isPage ? Icons.history : Icons.search, size: 18, color: sg.isPage ? kGreen : Colors.white54),
              title: Text(sg.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
              subtitle: sg.isPage ? Text(sg.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)) : null,
              trailing: IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Use in address bar',
                icon: const Icon(Icons.north_west, size: 16),
                onPressed: () {
                  _urlCtl.text = sg.isPage ? sg.text : sg.title;
                  _urlCtl.selection = TextSelection.collapsed(offset: _urlCtl.text.length);
                  _onUrlChanged(_urlCtl.text);
                },
              ),
              onTap: () {
                final pick = sg.isPage ? sg.text : sg.title;
                _sugg = const <_Suggestion>[];
                unawaited(_submit(pick));
              },
            ),
        ],
      ),
    );
  }
  Future<void> _submit(String text) async {
    _sugg = const <_Suggestion>[];
    _urlFocus.unfocus();
    final url = SecurityShield.normalizeUserInput(text, engine: _s.searchEngine, searxBase: _s.searxBase);
    if (mounted) setState(() => _showHome = false);
    await _c.navigateFromHome(url);
    final id = _c.activeId;
    if (id != null) unawaited(GeckoApi.touch(id).then((_) {}, onError: (Object _) {}));
  }
  Future<void> _home() async {
    _urlFocus.unfocus();
    final hp = _s.homepage;
    if (hp.isNotEmpty && _c.activeId != null) {
      await _navigateFromHome(hp);
      return;
    }
    final id = _c.activeId;
    if (id != null) _homeHistory = GeckoApi.history(id);
    if (mounted) {
      setState(() => _showHome = true);
      _shownUrl = '';
      _urlCtl.clear();
    }
  }
  Future<void> _navigateFromHome(String input) async {
    final url = SecurityShield.normalizeUserInput(input, engine: _s.searchEngine, searxBase: _s.searxBase);
    if (mounted) setState(() => _showHome = false);
    await _c.navigateFromHome(url);
  }
  Future<void> _showMoreSheet() => _showActionSheet('More', const [
        ('newTab', Icons.add_box_outlined, 'New tab'),
        ('reopenClosed', Icons.restore_from_trash_outlined, 'Reopen closed tab'),
        ('bookmark', Icons.bookmark_add_outlined, 'Bookmark this page'),
        ('bookmarks', Icons.bookmarks_outlined, 'Bookmarks'),
        ('pageTools', Icons.web_outlined, 'Page tools  ›'),
        ('history', Icons.history, 'History'),
        ('clearBrowsing', Icons.cleaning_services_outlined, 'Clear browsing data'),
        ('backup', Icons.backup_outlined, 'Backup and restore'),
        ('readingList', Icons.bookmark_added_outlined, 'Reading list'),
        ('downloads', Icons.download_outlined, 'Downloads and vault'),
        ('passwords', Icons.key_outlined, 'Password vault'),
        ('report', Icons.shield_outlined, 'Site privacy report'),
        ('probe', Icons.radar, 'Probe and rules'),
        ('security', Icons.security, 'Security centre'),
        ('privacy', Icons.privacy_tip_outlined, 'Privacy centre'),
        ('settings', Icons.settings_outlined, 'Settings'),
        ('exit', Icons.exit_to_app, 'Exit GhostLeaf'),
      ]);
  Future<void> _showPageTools() => _showActionSheet('Page tools', const [
        ('find', Icons.search, 'Find in page'),
        ('reader', Icons.chrome_reader_mode_outlined, 'Reader mode'),
        ('translate', Icons.translate, 'Translate page'),
        ('desktop', Icons.desktop_windows_outlined, 'Toggle desktop site'),
        ('textSize', Icons.format_size, 'Page text size'),
        ('siteSettings', Icons.tune, 'Site settings'),
        ('saveLater', Icons.bookmark_added_outlined, 'Save to reading list'),
        ('copyLink', Icons.link, 'Copy page link'),
        ('share', Icons.share_outlined, 'Share page'),
        ('pdf', Icons.picture_as_pdf_outlined, 'Save as PDF'),
        ('print', Icons.print_outlined, 'Print page'),
        ('ytDownload', Icons.download_for_offline_outlined, 'Download YouTube video'),
        ('homeShortcut', Icons.add_to_home_screen, 'Add to Home screen'),
      ]);
  Future<void> _showActionSheet(String title, List<(String, IconData, String)> actions) async {
    final dark = Theme.of(context).brightness == Brightness.dark;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBar,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.80),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                child: Row(children: [
                  Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                ]),
              ),
              Flexible(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 7,
                  childAspectRatio: 2.85,
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  children: [
                    for (final action in actions)
                      Material(
                        color: dark ? const Color(0xFF1F2937) : const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            Navigator.pop(ctx);
                            unawaited(_menu(action.$1));
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            child: Row(children: [
                              Icon(action.$2, size: 18, color: action.$1 == 'exit' ? Colors.redAccent : kGreen),
                              const SizedBox(width: 7),
                              Expanded(child: Text(
                                action.$3,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                                  color: action.$1 == 'exit' ? Colors.redAccent : null),
                              )),
                            ]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
  Future<void> _tabAction(Future<void> Function(String id, String tab) f) async {
    final id = _c.activeId;
    final t = _c.selectedTabId;
    if (id == null || t == null) return;
    try {
      await f(id, t);
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  void _onOffer() {
    final o = _c.downloadOffer.value;
    if (o == null || !mounted) return;
    _c.downloadOffer.value = null;
    unawaited(_askDownload(o));
  }
  Future<void> _askDownload(Map<Object?, Object?> o) async {
    final name = (o['name'] ?? 'download').toString();
    final mime = (o['mime'] ?? '').toString();
    final len = (o['length'] as num?)?.toInt() ?? -1;
    final url = Uri.tryParse((o['url'] ?? '').toString());
    final risk = RiskAnalyzer.assess(name, mime.isEmpty ? null : mime);
    if (widget.settings.blockRiskyDownloads && risk.level == RiskLevel.high) {
      await _c.declineDownload(o);
      _toast('Blocked a high-risk download. You can change this in Settings.');
      return;
    }
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Download file?'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('${url?.host ?? ''}${len > 0 ? '  ·  ${_size(len)}' : ''}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
          if (risk.level != RiskLevel.low) Padding(padding: const EdgeInsets.only(top: 8), child: Text('⚠ ${risk.note}', style: const TextStyle(color: Colors.orange))),
          const SizedBox(height: 8),
          const Text('The file is encrypted into the vault. Nothing is saved to shared storage.', style: TextStyle(fontSize: 11, color: Colors.white54)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'no'), child: const Text('Cancel')),
          if (!widget.settings.useTor && url != null && url.scheme == 'https') TextButton(onPressed: () => Navigator.pop(ctx, 'fast'), child: const Text('Fast (public)')),
          if (o['direct'] != true) FilledButton(onPressed: () => Navigator.pop(ctx, 'session'), child: const Text('With login')),
        ],
      ),
    );
    if (choice == 'session' || choice == 'fast') {
      await _c.acceptDownload(o, sessionMode: choice == 'session');
      _toast('Added to downloads');
    } else {
      await _c.declineDownload(o);
    }
  }
  String _size(int b) {
    if (b >= 1 << 30) return '${(b / (1 << 30)).toStringAsFixed(1)} GB';
    if (b >= 1 << 20) return '${(b / (1 << 20)).toStringAsFixed(1)} MB';
    return '${math.max(1, b ~/ 1024)} KB';
  }
  Future<void> _reader() async {
    final id = _c.activeId;
    final t = _c.selectedTabId;
    if (id == null || t == null) return;
    try {
      final res = await GeckoApi.pageTool(id, t, 'reader');
      final list = res['blocks'];
      final blocks = <ReaderBlock>[
        if (list is List)
          for (final b in list)
            if (b is Map) ReaderBlock((b['t'] ?? 'P').toString(), (b['x'] ?? '').toString()),
      ];
      if (blocks.isEmpty) return _toast('No readable article found on this page');
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReaderScreen(title: (res['title'] ?? '').toString(), blocks: blocks)));
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _translatePage() async {
    final tab = _c.selected;
    if (tab == null || tab.url.isEmpty) return _toast('Open a webpage first');
    final page = Uri.tryParse(tab.url);
    if (page == null || !page.hasScheme || !{'http', 'https'}.contains(page.scheme)) {
      return _toast('This page cannot be translated');
    }
    const languages = <(String, String)>[
      ('Hindi', 'hi'), ('English', 'en'), ('Bengali', 'bn'), ('Tamil', 'ta'),
      ('Telugu', 'te'), ('Marathi', 'mr'), ('Gujarati', 'gu'), ('Kannada', 'kn'),
      ('Malayalam', 'ml'), ('Punjabi', 'pa'), ('Urdu', 'ur'),
      ('French', 'fr'), ('German', 'de'), ('Spanish', 'es'), ('Japanese', 'ja'),
    ];
    final target = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: kBar,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Translate page', style: TextStyle(fontWeight: FontWeight.bold))),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('The page URL will be sent to Google Translate. Choose a language.',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
            ),
            for (final language in languages)
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(language.$1),
                onTap: () => Navigator.pop(ctx, language.$2),
              ),
          ],
        ),
      ),
    );
    if (target == null || !mounted) return;
    final translated = Uri.https('translate.google.com', '/translate', {
      'sl': 'auto',
      'tl': target,
      'u': page.toString(),
    }).toString();
    await _navigateFromHome(translated);
  }
  Future<void> _findPage(String query, {bool backward = false}) async {
    final id = _c.activeId;
    final tab = _c.selected;
    if (id == null || tab == null) return _toast('Open a webpage first');
    try {
      final found = await GeckoApi.findPage(id, tab.id, query, backward: backward);
      if (query.isNotEmpty) _toast(found ? 'Match found' : 'No further match');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _findInPage() async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Find in page'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(hintText: 'Search this page'),
          onSubmitted: (value) => unawaited(_findPage(value)),
        ),
        actions: [
          TextButton(onPressed: () => unawaited(_findPage('')), child: const Text('Clear')),
          TextButton(onPressed: () => unawaited(_findPage(controller.text, backward: true)), child: const Text('Previous')),
          FilledButton(onPressed: () => unawaited(_findPage(controller.text)), child: const Text('Next')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
    controller.dispose();
  }
  Future<void> _toggleDesktopSite() async {
    final id = _c.activeId;
    final tab = _c.selected;
    if (id == null || tab == null || tab.url.isEmpty) return _toast('Open a webpage first');
    try {
      final enabled = await GeckoApi.toggleDesktopMode(id, tab.id);
      _toast(enabled ? 'Desktop site requested. Reloading page…' : 'Mobile site requested. Reloading page…');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _clearBrowsingData() async {
    final id = _c.activeId;
    if (id == null) return;
    try {
      await _passwords.ensureLoaded();
    } catch (_) {/* unreadable passwords must not block clearing other data */}
    var history = true;
    var site = true;
    var cache = true;
    var tabsOpt = false;
    var pass = false;
    var siteSet = false;
    var range = 3;
    final tabCount = _c.tabs.length;
    final passCount = _passwords.items.length;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          Widget row(IconData icon, String title, String sub, bool v, void Function(bool) f) => CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                secondary: Icon(icon),
                value: v,
                onChanged: (x) => set(() => f(x ?? false)),
                title: Text(title),
                subtitle: Text(sub, style: const TextStyle(fontSize: 11)),
              );
          return AlertDialog(
            title: const Text('Delete browsing data'),
            content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                DropdownButton<int>(
                  value: range,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Last hour')),
                    DropdownMenuItem(value: 1, child: Text('Last 24 hours')),
                    DropdownMenuItem(value: 2, child: Text('Last 7 days')),
                    DropdownMenuItem(value: 3, child: Text('All time')),
                  ],
                  onChanged: (v) => set(() => range = v ?? range),
                ),
                const Text('The time range applies to browsing history. Everything else is cleared completely.', style: TextStyle(fontSize: 11)),
                row(Icons.history, 'Browsing history', 'Pages you visited in this identity', history, (v) => history = v),
                row(Icons.cookie_outlined, 'Cookies and site data', 'Signs you out of most sites', site, (v) => site = v),
                row(Icons.image_outlined, 'Cached images and files', 'Some sites may load more slowly next time', cache, (v) => cache = v),
                row(Icons.tab, 'Tabs', '$tabCount ${tabCount == 1 ? 'tab' : 'tabs'} in this identity, plus recently closed', tabsOpt, (v) => tabsOpt = v),
                row(Icons.key_outlined, 'Saved passwords', '$passCount saved in the password vault', pass, (v) => pass = v),
                row(Icons.tune, 'Site settings', 'Permissions, desktop mode and zoom per site', siteSet, (v) => siteSet = v),
              ]),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(
                onPressed: history || site || cache || tabsOpt || pass || siteSet ? () => Navigator.pop(ctx, true) : null,
                child: const Text('Delete data'),
              ),
            ],
          );
        },
      ),
    );
    if (go != true) return;
    try {
      if (history) {
        final spans = <int>[3600000, 86400000, 604800000, 0];
        final span = spans[range];
        await GeckoApi.clearHistory(id, sinceMillis: span == 0 ? 0 : DateTime.now().millisecondsSinceEpoch - span);
        _homeHistory = GeckoApi.history(id);
      }
      if (site) await GeckoApi.clearSiteData(id);
      if (cache && !site) await GeckoApi.clearCache(id);
      if (siteSet) {
        await GeckoApi.clearPermissions(id);
        await _s.clearSiteSettings();
      }
      if (pass) await _passwords.clearAll();
      if (tabsOpt) {
        await GeckoApi.clearTabs(id);
        for (final t in List<TabInfo>.from(_c.tabs)) {
          await _s.setTabGroup(t.id, null);
        }
        await _c.loadTabs();
      }
      if (mounted) setState(() {});
      _toast('Browsing data deleted');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _showRecentlyClosed({bool reopenLatest = false}) async {
    final id = _c.activeId;
    if (id == null) return;
    List<Map<Object?, Object?>> rows;
    try {
      rows = await GeckoApi.recentlyClosed(id);
    } on NativeFailure catch (e) {
      return _toast(e.toString());
    }
    if (!mounted) return;
    if (rows.isEmpty) return _toast('No recently closed tabs');
    var index = 0;
    if (!reopenLatest) {
      final pick = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        backgroundColor: kBar,
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.fromLTRB(20, 16, 20, 8), child: Text('Recently closed', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (var k = 0; k < rows.length; k++)
                    ListTile(
                      leading: Icon(Icons.history_toggle_off, color: kGreen),
                      title: Text(((rows[k]['title'] ?? '').toString().trim().isEmpty ? (rows[k]['url'] ?? '').toString() : (rows[k]['title'] ?? '').toString()), maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(Uri.tryParse((rows[k]['url'] ?? '').toString())?.host ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => Navigator.pop(ctx, k),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      );
      if (pick == null) return;
      index = pick;
    }
    try {
      final tid = await GeckoApi.reopenClosed(id, index);
      if (tid == null) return _toast('That tab could not be reopened');
      await _c.loadTabs();
      await _c.selectTab(tid);
      if (mounted) setState(() => _showHome = false);
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  String? _youtubeId(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return null;
    final h = u.host.toLowerCase();
    String? id;
    if (h == 'youtu.be') {
      id = u.pathSegments.isNotEmpty ? u.pathSegments.first : null;
    } else if (h == 'youtube.com' || h.endsWith('.youtube.com')) {
      if (u.path == '/watch') {
        id = u.queryParameters['v'];
      } else if (u.pathSegments.length >= 2 && {'shorts', 'embed', 'live'}.contains(u.pathSegments.first)) {
        id = u.pathSegments[1];
      }
    }
    return id != null && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id) ? id : null;
  }
  Future<void> _downloadYoutube() async {
    final id = _c.activeId;
    final tab = _c.selected;
    if (id == null || tab == null) return _toast('Open a YouTube video first');
    final vid = _youtubeId(tab.url);
    if (vid == null) return _toast('Open a YouTube video page first');
    if (_s.useTor) return _toast('Video downloads connect straight to YouTube, so they are off while Tor is on');
    _toast('Looking up the available qualities…');
    Map<Object?, Object?> res;
    try {
      res = await GeckoApi.ytFormats(id, tab.id, vid);
    } on NativeFailure catch (e) {
      return _toast(e.toString());
    }
    if (!mounted) return;
    final err = res['error'];
    if (err != null) return _toast(err.toString());
    final list = res['formats'];
    final formats = <Map<Object?, Object?>>[
      if (list is List)
        for (final f in list)
          if (f is Map) Map<Object?, Object?>.from(f),
    ];
    if (formats.isEmpty) return _toast('No downloadable qualities were found for this video');
    final title = (res['title'] ?? 'video').toString();
    final pick = await showModalBottomSheet<Map<Object?, Object?>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBar,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.75),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 2),
              child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Choose a quality. Only save videos you are allowed to download.', style: TextStyle(fontSize: 11, color: Colors.white54)),
            ),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final f in formats)
                  ListTile(
                    leading: Icon(f['kind'] == 'audio' ? Icons.audiotrack_outlined : Icons.videocam_outlined, color: kGreen),
                    title: Text((f['label'] ?? '').toString()),
                    subtitle: Text(_size(((f['size'] as num?) ?? 0).toInt())),
                    onTap: () => Navigator.pop(ctx, f),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
    if (pick == null || !mounted) return;
    var base = title.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '').trim();
    if (base.length > 80) base = base.substring(0, 80).trim();
    if (base.isEmpty) base = 'video';
    final label = (pick['kind'] == 'audio') ? 'audio' : (pick['label'] ?? '').toString();
    final name = '$base $label.${(pick['ext'] ?? 'mp4').toString()}';
    await _c.startVideoDownload(
      name: name,
      page: 'https://www.youtube.com/watch?v=$vid',
      videoUrl: (pick['vurl'] ?? '').toString(),
      audioUrl: (pick['aurl'] ?? '').toString(),
      videoSize: ((pick['vsize'] as num?) ?? 0).toInt(),
      audioSize: ((pick['asize'] as num?) ?? 0).toInt(),
    );
    _toast('Added to downloads');
  }
  Future<void> _tabCommand(Future<void> Function(String, String) action) async {
    final id = _c.activeId;
    final tab = _c.selected;
    if (id == null || tab == null || tab.url.isEmpty) return _toast('Open a webpage first');
    try {
      await action(id, tab.id);
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _pageTextSize() async {
    final id = _c.activeId;
    if (id == null) return;
    var value = _s.pageTextZoom.toDouble();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Page text size'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${value.round()}%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            Slider(
              value: value, min: 50, max: 200, divisions: 15, label: '${value.round()}%',
              onChanged: (v) => setLocal(() => value = v),
              onChangeEnd: (v) {
                unawaited(_s.setPageTextZoom(v.round()));
                unawaited(GeckoApi.setPageZoom(id, v.round()).then((_) {}, onError: (Object _) {}));
              },
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () {
                setLocal(() => value = 100);
                unawaited(_s.setPageTextZoom(100));
                unawaited(GeckoApi.setPageZoom(id, 100).then((_) {}, onError: (Object _) {}));
              },
              child: const Text('Reset'),
            ),
            FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')),
          ],
        ),
      ),
    );
  }
  Future<void> _copyPageLink() async {
    final url = _c.selected?.url ?? '';
    if (url.isEmpty) return _toast('Open a webpage first');
    await Clipboard.setData(ClipboardData(text: url));
    _toast('Page link copied');
  }
  Future<void> _openProbeRules() async {
    final id = _c.activeId;
    final tab = _c.selected;
    if (id == null || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ProbeRulesScreen(identityId: id, tabId: tab?.id ?? '', host: tab?.host ?? ''),
    ));
  }
  Future<void> _report() async {
    final id = _c.activeId;
    final tab = _c.selected;
    if (id == null || tab == null) return;
    final host = tab.host;
    if (host.isEmpty) return _toast('Open a page first');
    var hosts = <String>{};
    var cookies = 0;
    var ownBlocked = 0;
    try {
      final res = await GeckoApi.pageTool(id, tab.id, 'report');
      final h = res['hosts'];
      if (h is List) hosts = {for (final x in h) x.toString()};
      cookies = (res['cookies'] as num?)?.toInt() ?? 0;
      ownBlocked = (res['blocked'] as num?)?.toInt() ?? 0;
    } on NativeFailure {
    }
    final base = SecurityShield.baseDomain(host);
    final third = hosts.where((h) => h.isNotEmpty && SecurityShield.baseDomain(h) != base).toSet();
    final trackers = third.where(SecurityShield.isTrackerOrAdHost).length;
    final verdict = ThreatHeuristics.assess(host);
    var score = 100;
    score -= math.min(40, third.length * 4);
    score -= math.min(45, trackers * 15);
    score -= math.min(10, cookies);
    if (!tab.url.startsWith('https://')) score -= 50;
    if (verdict.suspicious) score -= 30;
    score = math.max(0, score);
    final report = SiteReport(
      host: host,
      score: score,
      grade: SiteReport.gradeFor(score),
      thirdParties: third.length,
      trackerHits: trackers,
      blockedByEngine: tab.blocked + ownBlocked,
      cookies: cookies,
      notes: verdict.reasons,
    );
    if (!mounted) return;
    await showModalBottomSheet<void>(context: context, builder: (_) => SiteReportSheet(report: report));
  }
  Future<void> _bookmarkThis() async {
    final id = _c.activeId;
    final t = _c.selected;
    if (id == null || t == null || t.url.isEmpty) return;
    try {
      await GeckoApi.addBookmark(id, t.url, t.title);
      _toast('Bookmarked in ${_c.active?.name ?? 'this identity'}');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _openBookmarks() async {
    final id = _c.activeId;
    if (id == null) return;
    final url = await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder: (_) => BookmarksScreen(identityId: id, title: 'Bookmarks: ${_c.active?.name ?? ''}')));
    if (url != null) {
      if (mounted) setState(() => _showHome = false);
      if (_c.selectedTabId == null) await _c.newTab(url: url); else await _c.go(url);
    }
  }
  Future<void> _saveForLater() async {
    final id = _c.activeId;
    final t = _c.selected;
    if (id == null || t == null || t.url.isEmpty) return _toast('Open a webpage first');
    try {
      await GeckoApi.saveReadingItem(id, t.url, t.title);
      var offline = false;
      try {
        final res = await GeckoApi.pageTool(id, t.id, 'reader');
        final list = res['blocks'];
        final blocks = <List<String>>[
          if (list is List)
            for (final b in list)
              if (b is Map) [(b['t'] ?? 'P').toString(), (b['x'] ?? '').toString()],
        ];
        if (blocks.isNotEmpty) {
          await OfflineArticles.save(id, t.url, t.title, blocks);
          offline = true;
        }
      } catch (_) {/* saved without offline text */}
      _toast(offline ? 'Saved to Reading List, readable offline' : 'Saved to Reading List');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _openReadingList() async {
    final id = _c.activeId;
    if (id == null) return;
    final url = await Navigator.of(context).push<String>(MaterialPageRoute<String>(
      builder: (_) => ReadingListScreen(identityId: id, title: 'Reading List: ${_c.active?.name ?? ''}')));
    if (url != null) {
      if (mounted) setState(() => _showHome = false);
      if (_c.selectedTabId == null) await _c.newTab(url: url); else await _c.go(url);
    }
  }
  Future<void> _openHistory() async {
    final id = _c.activeId;
    if (id == null) return;
    final url = await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder: (_) => HistoryScreen(identityId: id, title: 'History: ${_c.active?.name ?? ''}')));
    if (url != null) {
      if (mounted) setState(() => _showHome = false);
      if (_c.selectedTabId == null) await _c.newTab(url: url); else await _c.go(url);
    }
  }
  Future<bool> _authForVault() async {
    if (!_c.credential && !_c.biometric) return true;
    try {
      return await GeckoApi.authenticate('Open the password vault');
    } on NativeFailure {
      return false;
    }
  }
  Future<void> _openPasswords() async {
    if (!await _authForVault()) return;
    if (!mounted) return;
    final host = _c.selected?.host ?? '';
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PasswordsScreen(store: _passwords, currentHost: host)));
    _passwords.forget();
  }
  Future<void> _openDownloads() async {
    if (!await _authForVault()) return;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DownloadsScreen(manager: _downloads)));
  }
  Future<void> _closeOtherTabs(String keepId) async {
    final identityId = _c.activeId;
    if (identityId == null) return;
    final targets = List<TabInfo>.from(_c.tabs.where((tab) => tab.id != keepId));
    for (final tab in targets) {
      await GeckoApi.closeTab(identityId, tab.id);
    }
    await _c.loadTabs();
    if (_c.tabs.any((tab) => tab.id == keepId)) await _c.selectTab(keepId);
    if (mounted) setState(() => _showHome = false);
  }
  Future<void> _closeAllTabs() async {
    final identityId = _c.activeId;
    if (identityId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Close all tabs?'),
        content: Text('Close all ${_c.tabs.length} tabs in ${_c.active?.name ?? 'this identity'}? Other identities are not affected.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Close all')),
        ],
      ),
    );
    if (confirmed != true) return;
    for (final tab in List<TabInfo>.from(_c.tabs)) {
      await GeckoApi.closeTab(identityId, tab.id);
    }
    await _c.loadTabs();
    if (mounted) setState(() => _showHome = true);
  }
  Future<void> _showTabActions(TabInfo tab) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: kBar,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(tab.label, maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(tab.host)),
          ListTile(leading: const Icon(Icons.open_in_browser), title: const Text('Switch to tab'), onTap: () => Navigator.pop(ctx, 'select')),
          ListTile(leading: Icon(tab.pinned ? Icons.push_pin : Icons.push_pin_outlined), title: Text(tab.pinned ? 'Unpin tab' : 'Pin tab'), onTap: () => Navigator.pop(ctx, 'pin')),
          ListTile(leading: const Icon(Icons.folder_outlined), title: Text(_s.tabGroups.containsKey(tab.id) ? 'Change group' : 'Add to group'), onTap: () => Navigator.pop(ctx, 'group')),
          if (_s.tabGroups.containsKey(tab.id)) ListTile(leading: const Icon(Icons.folder_off_outlined), title: const Text('Remove from group'), onTap: () => Navigator.pop(ctx, 'ungroup')),
          ListTile(leading: const Icon(Icons.tab_unselected), title: const Text('Close other tabs'), onTap: () => Navigator.pop(ctx, 'others')),
          ListTile(leading: const Icon(Icons.close), title: const Text('Close tab'), onTap: () => Navigator.pop(ctx, 'close')),
        ]),
      ),
    );
    final id = _c.activeId;
    if (id == null || !mounted) return;
    if (choice == 'select') {
      setState(() => _showHome = false);
      await _c.selectTab(tab.id);
    } else if (choice == 'pin') {
      await GeckoApi.pinTab(id, tab.id, !tab.pinned);
      await _c.loadTabs();
    } else if (choice == 'group') {
      await _pickTabGroup(tab);
    } else if (choice == 'ungroup') {
      await _s.setTabGroup(tab.id, null);
      if (mounted) setState(() {});
    } else if (choice == 'others') {
      await _closeOtherTabs(tab.id);
    } else if (choice == 'close') {
      await _c.closeTab(tab.id);
    }
  }
  final ValueNotifier<String> _tabFilter = ValueNotifier<String>('');
  final ValueNotifier<int> _thumbVersion = ValueNotifier<int>(0);
  final Map<String, Uint8List> _thumbs = <String, Uint8List>{};
  Future<void> _loadThumbs() async {
    final id = _c.activeId;
    if (id == null) return;
    for (final t in List<TabInfo>.from(_c.tabs)) {
      if (t.url.isEmpty || ThreatHeuristics.isBankingHost(t.host)) {
        _thumbs.remove(t.id);
        continue;
      }
      try {
        final b = await GeckoApi.tabThumb(id, t.id);
        if (b != null) _thumbs[t.id] = b;
      } catch (_) {/* no picture yet */}
    }
    _thumbVersion.value++;
  }
  List<Widget> _tabSections(BuildContext ctx) {
    final f = _tabFilter.value;
    final groupOf = _s.tabGroups;
    final shown = _c.tabs.where((x) => f.isEmpty || x.label.toLowerCase().contains(f) || x.url.toLowerCase().contains(f)).toList();
    final plain = <TabInfo>[];
    final byGroup = <String, List<TabInfo>>{};
    for (final t in shown) {
      final g = groupOf[t.id];
      if (g == null || g.isEmpty) {
        plain.add(t);
      } else {
        byGroup.putIfAbsent(g, () => <TabInfo>[]).add(t);
      }
    }
    Widget grid(List<TabInfo> list) => GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.18,
          children: [for (final t in list) _tabCard(ctx, t)],
        );
    final names = byGroup.keys.toList()..sort();
    return [
      if (plain.isNotEmpty) grid(plain),
      for (final g in names) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 6),
          child: Row(children: [
            Icon(Icons.folder_outlined, size: 16, color: kGreen),
            const SizedBox(width: 6),
            Expanded(child: Text('$g · ${byGroup[g]!.length}', style: const TextStyle(fontWeight: FontWeight.w700))),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                unawaited(_closeGroup(byGroup[g]!));
              },
              child: const Text('Close group'),
            ),
          ]),
        ),
        grid(byGroup[g]!),
      ],
    ];
  }
  Future<void> _closeGroup(List<TabInfo> list) async {
    final id = _c.activeId;
    if (id == null) return;
    for (final t in list) {
      await GeckoApi.closeTab(id, t.id);
      await _s.setTabGroup(t.id, null);
    }
    await _c.loadTabs();
    if (_c.tabs.isEmpty && mounted) setState(() => _showHome = true);
  }
  Widget _tabCard(BuildContext ctx, TabInfo t) {
    final thumb = _thumbs[t.id];
    return Card(
      color: t.id == _c.selectedTabId ? const Color(0xFF1D3432) : kCard,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.pop(ctx);
          if (mounted) setState(() => _showHome = false);
          unawaited(_c.selectTab(t.id));
        },
        onLongPress: () {
          Navigator.pop(ctx);
          unawaited(_showTabActions(t));
        },
        child: Stack(children: [
          if (thumb != null) Positioned.fill(child: Image.memory(thumb, fit: BoxFit.cover, alignment: Alignment.topCenter, gaplessPlayback: true)),
          if (thumb != null)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87], stops: [0.4, 1.0]),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (thumb == null) Icon(ThreatHeuristics.isBankingHost(t.host) ? Icons.account_balance : (t.pinned ? Icons.push_pin : Icons.public), color: kGreen, size: 22),
              const Spacer(),
              Text(t.label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(t.host, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.white70)),
            ]),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: 'Close tab',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => unawaited(_closeWithUndo(t.id)),
            ),
          ),
          if (t.loading)
            const Positioned(left: 0, right: 0, bottom: 0, child: LinearProgressIndicator(minHeight: 2)),
        ]),
      ),
    );
  }
  Future<void> _pickTabGroup(TabInfo tab) async {
    final existing = _s.tabGroups.values.toSet().toList()..sort();
    final ctl = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add to group'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final g in existing) ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.folder_outlined, color: kGreen), title: Text(g), onTap: () => Navigator.pop(ctx, g)),
          TextField(controller: ctl, decoration: const InputDecoration(hintText: 'New group name'), maxLength: 30),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Add')),
        ],
      ),
    );
    ctl.dispose();
    if (res == null || res.trim().isEmpty) return;
    await _s.setTabGroup(tab.id, res);
    if (mounted) setState(() {});
  }
  Future<void> _closeWithUndo(String tabId) async {
    final id = _c.activeId;
    await _c.closeTab(tabId);
    if (!mounted || id == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Tab closed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            try {
              final tid = await GeckoApi.reopenClosed(id, 0);
              if (tid == null) return;
              await _c.loadTabs();
              await _c.selectTab(tid);
              if (mounted) setState(() => _showHome = false);
            } on NativeFailure catch (e) {
              _toast(e.toString());
            }
          },
        ),
      ));
  }
  Future<void> _showTabs() async {
    _tabFilter.value = '';
    final capId = _c.activeId;
    final capTab = _c.selected;
    if (capId != null && capTab != null && !_showHome && capTab.url.isNotEmpty && !ThreatHeuristics.isBankingHost(capTab.host)) {
      unawaited(GeckoApi.captureThumb(capId, capTab.id).timeout(const Duration(milliseconds: 900)).then((_) => _loadThumbs()).catchError((Object _) {/* no picture this time */}));
    }
    unawaited(_loadThumbs());
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBar,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        maxChildSize: 0.96,
        builder: (ctx, scroll) => ListenableBuilder(
          listenable: Listenable.merge([_c, _tabFilter, _thumbVersion, _s]),
          builder: (ctx, _) => ListView(controller: scroll, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(children: [
                Row(children: [
                  Expanded(child: Text('Tabs · ${_c.active?.name ?? ''}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      unawaited(_c.newTab());
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('New tab'),
                  ),
                ]),
                Row(children: [
                  TextButton(onPressed: _c.selectedTabId == null || _c.tabs.length < 2 ? null : () => unawaited(_closeOtherTabs(_c.selectedTabId!)), child: const Text('Close others')),
                  TextButton(onPressed: () {
                    Navigator.pop(ctx);
                    unawaited(_showRecentlyClosed());
                  }, child: const Text('Recently closed')),
                  const Spacer(),
                  TextButton(onPressed: _c.tabs.isEmpty ? null : () {
                    Navigator.pop(ctx);
                    unawaited(_closeAllTabs());
                  }, child: const Text('Close all')),
                ]),
              ]),
            ),
            if (_c.tabs.length >= 4)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: TextField(
                  decoration: const InputDecoration(isDense: true, prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search tabs'),
                  onChanged: (v) => _tabFilter.value = v.trim().toLowerCase(),
                ),
              ),
            if (_c.tabs.isEmpty)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No open tabs. Create a new tab to start browsing.'))),
            ..._tabSections(ctx),
          ]),
        ),
      ),
    );
  }
  Future<void> _menu(String v) async {
    switch (v) {
      case 'newTab':
        return _c.newTab();
      case 'pageTools':
        return _showPageTools();
      case 'siteSettings':
        return _siteSettings();
      case 'clearBrowsing':
        return _clearBrowsingData();
      case 'reopenClosed':
        return _showRecentlyClosed(reopenLatest: true);
      case 'recentlyClosed':
        return _showRecentlyClosed();
      case 'bookmark':
        return _bookmarkThis();
      case 'bookmarks':
        return _openBookmarks();
      case 'saveLater':
        return _saveForLater();
      case 'backup':
        return _backupMenu();
      case 'readingList':
        return _openReadingList();
      case 'history':
        return _openHistory();
      case 'reader':
        return _reader();
      case 'translate':
        return _translatePage();
      case 'find':
        return _findInPage();
      case 'desktop':
        return _toggleDesktopSite();
      case 'copyLink':
        return _copyPageLink();
      case 'share':
        return _tabCommand(GeckoApi.sharePage);
      case 'pdf':
        return _tabCommand(GeckoApi.savePdf);
      case 'print':
        return _tabCommand(GeckoApi.printPage);
      case 'ytDownload':
        return _downloadYoutube();
      case 'homeShortcut':
        return _tabCommand(GeckoApi.homeShortcut);
      case 'textSize':
        return _pageTextSize();
      case 'report':
        return _report();
      case 'probe':
        return _openProbeRules();
      case 'downloads':
        return _openDownloads();
      case 'passwords':
        return _openPasswords();
      case 'security':
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SecurityCenterScreen(controller: _c, settings: _s)));
        return;
      case 'privacy':
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => PrivacyScreen(stats: _stats, settings: _s, integrity: _integrity, identity: _c.active, biometric: _c.biometric || _c.credential)));
        return;
      case 'settings':
        final settingsIdentity = _c.activeId;
        if (settingsIdentity == null) return;
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(settings: _s, identityId: settingsIdentity)));
        if (mounted) setState(() {});
        unawaited(GeckoApi.setCosmetic(_c.activeId ?? '', _s.cosmeticCleanup).then((_) {}, onError: (Object _) {}));
        return;
      case 'lock':
        final id = _c.activeId;
        if (id != null) await GeckoApi.lock(id);
        return;
      case 'exit':
        await _exitApp();
        return;
    }
  }
  Future<void> _quickPanic() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quick Panic'),
        content: Text(_s.panicWipesVault
          ? 'This will destroy all temporary identities, lock every permanent identity, cancel active downloads, and permanently erase the encrypted download vault.'
          : 'This will destroy all temporary identities, lock every permanent identity, and cancel active downloads. Permanent identity data and saved vault downloads will be kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm panic'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final authenticated = await GeckoApi.authenticate('Confirm Quick Panic');
      if (!authenticated || !mounted) {
        _toast('Quick Panic cancelled: device authentication was not completed.');
        return;
      }
      try {
        await _downloads.cancelAll();
      } catch (_) {}
      await GeckoApi.panic('quick', wipeVault: _s.panicWipesVault);
      _stats.bump(wipe: 1);
      await _c.refreshIdentities();
      final current = _c.activeId;
      if (current == null || _c.identities.every((i) => i.id != current)) {
        if (_c.identities.isNotEmpty) await _c.switchTo(_c.identities.first.id);
      } else {
        await _c.loadTabs();
      }
      _toast('Quick Panic complete. Temporary identities removed; permanent identities are locked. Unlock an identity to continue.');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    } catch (e) {
      _toast('Quick Panic failed: $e');
    }
  }
  Future<void> _exitApp() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit GhostLeaf?'),
        content: const Text('Open tabs will be saved according to their identity settings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Exit')),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    final exitId = _c.activeId;
    if (_s.clearOnExit && exitId != null) {
      try {
        await GeckoApi.clearHistory(exitId);
        await GeckoApi.clearSiteData(exitId);
      } catch (_) {/* best effort */}
    }
    _urlFocus.unfocus();
    setState(() {
      _showHome = true;
      _shownUrl = '';
      _urlCtl.clear();
    });
    try {
      await GeckoApi.appState(foreground: false);
    } catch (_) {
    }
    if (mounted) SystemNavigator.pop();
  }
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = const [
      Color(0xFF10B981), Color(0xFF3B82F6), Color(0xFF8B5CF6),
      Color(0xFFEC4899), Color(0xFFF59E0B), Color(0xFF34D399),
      Color(0xFFFB7185), Color(0xFF6366F1), Color(0xFF14B8A6),
    ][_s.accentColor.clamp(0, 8).toInt()];
    kBar = dark ? const Color(0xFF111827) : const Color(0xFFE8EDF2);
    kCard = dark ? const Color(0xFF1F2937) : const Color(0xFFFFFFFF);
    kGreen = accent;
    if (!_booted) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_integrity.compromised && _s.strictIntegrity) {
      return IntegrityBlockedScreen(report: _integrity, onExit: () => SystemNavigator.pop());
    }
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        if (_c.fatal != null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.orange),
                  const SizedBox(height: 12),
                  const Text('The browser engine could not start', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(_c.fatal!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: () {
                    _c.fatal = null;
                    unawaited(_c.start());
                  }, child: const Text('Try again')),
                ]),
              ),
            ),
          );
        }
        final a = _c.active;
        final t = _c.selected;
        final verdict = t == null ? ThreatVerdict.clean : ThreatHeuristics.assess(t.host);
        if (_c.fullscreen.value && a != null && t != null) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              unawaited(GeckoApi.exitFullscreen(a.id, t.id));
            },
            child: Scaffold(backgroundColor: Colors.black, body: _body(a, t)),
          );
        }
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            final homeUrl = SecurityShield.homeFor(_s.searchEngine, searxBase: _s.searxBase);
            // The Home screen is a browser UI state, not a navigation entry in Gecko history.
            // Pressing Back from Home must exit even when the selected tab still holds a prior page.
            if (_showHome || (t != null && t.url == homeUrl)) {
              unawaited(_exitApp());
            } else if (t != null && t.canBack) {
              unawaited(_tabAction(GeckoApi.back));
            } else if (_c.tabs.length > 1 && t != null) {
              unawaited(_c.closeTab(t.id));
            } else {
              unawaited(_exitApp());
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: SafeArea(
              child: Column(children: [
                if (!_s.addressAtBottom) _hideable(_topBar(a, t)),
                if (_c.securityWarning.value != null)
                  Container(
                    width: double.infinity,
                    color: const Color(0xFF7F1D1D),
                    padding: const EdgeInsets.fromLTRB(12, 9, 4, 9),
                    child: Row(children: [
                      const Icon(Icons.shield_outlined, color: Color(0xFFFCA5A5), size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_c.securityWarning.value!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))),
                      IconButton(tooltip: 'Dismiss warning', visualDensity: VisualDensity.compact, onPressed: () => _c.securityWarning.value = null, icon: const Icon(Icons.close, color: Colors.white70, size: 18)),
                    ]),
                  ),
                if (_s.bankingOnlyMode)
                  Container(
                    width: double.infinity,
                    color: const Color(0xFF064E3B),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    child: const Row(children: [
                      Icon(Icons.account_balance, color: Color(0xFF6EE7B7), size: 17),
                      SizedBox(width: 8),
                      Expanded(child: Text('BANKING-ONLY MODE ACTIVE · Only approved financial sites can open', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                    ]),
                  ),
                if (t != null && t.loading)
                  ValueListenableBuilder<int>(
                    valueListenable: _c.progressTick,
                    builder: (ctx, _, __) {
                      final cur = _c.tabs.where((x) => x.id == t.id).toList();
                      final p = cur.isEmpty ? t.progress : cur.first.progress;
                      return LinearProgressIndicator(value: p > 0 ? p / 100 : null, minHeight: 2, color: kGreen);
                    },
                  ),
                if (verdict.suspicious)
                  Container(
                    width: double.infinity,
                    color: const Color(0xFF451A03),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.warning_amber_rounded, color: Color(0xFFFBBF24), size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text('POSSIBLE LOOK-ALIKE SITE\n${verdict.reasons.join('; ')}',
                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600))),
                    ]),
                  ),
                Expanded(child: _urlFocus.hasFocus && _sugg.isNotEmpty ? _suggestionList() : _body(a, t)),
                if (_s.addressAtBottom) _hideable(_topBar(a, t)),
                _hideable(_bottomBar(a, t)),
              ]),
            ),
          ),
        );
      },
    );
  }
  Widget _body(IdentityInfo? a, TabInfo? t) {
    if (a == null) return const Center(child: CircularProgressIndicator());
    if (a.isLocked) return IdentityLockedView(key: ValueKey<String>('lock-${a.id}'), controller: _c, identity: a);
    if (_showHome) return _homeDashboard(a, t);
    if (t == null) return const Center(child: CircularProgressIndicator());
    final key = _surfaceKeys.putIfAbsent('${a.id}/${t.id}', () => GlobalKey(debugLabel: 'surface-${t.id}'));
    return KeyedSubtree(key: key, child: GeckoSurface(identityId: a.id, tabId: t.id));
  }
  // One key per tab so the web view moves between the normal and full-screen layouts instead of being rebuilt (a rebuild stops the video).
  final Map<String, GlobalKey> _surfaceKeys = <String, GlobalKey>{};
  Future<String?> _askBackupPassword(String title, {bool confirm = false}) async {
    final a = TextEditingController();
    final b = TextEditingController();
    var shown = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(title),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: a, obscureText: !shown, decoration: InputDecoration(labelText: 'Backup password', suffixIcon: IconButton(icon: Icon(shown ? Icons.visibility_off : Icons.visibility), onPressed: () => set(() => shown = !shown)))),
            if (confirm) TextField(controller: b, obscureText: !shown, decoration: const InputDecoration(labelText: 'Repeat password')),
            if (confirm) const Padding(padding: EdgeInsets.only(top: 8), child: Text('At least 8 characters. If you lose it, the backup cannot be opened.', style: TextStyle(fontSize: 11))),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
          ],
        ),
      ),
    );
    final pw = a.text;
    final again = b.text;
    a.dispose();
    b.dispose();
    if (ok != true) return null;
    if (pw.length < 8) {
      _toast('Use a password of at least 8 characters');
      return null;
    }
    if (confirm && pw != again) {
      _toast('The two passwords do not match');
      return null;
    }
    return pw;
  }
  Future<void> _backupMenu() async {
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: kBar,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Backup and restore'), subtitle: Text('Appearance settings, saved passwords, and the bookmarks and reading list of every unlocked identity, in one password-protected file.')),
          ListTile(leading: const Icon(Icons.upload_file), title: const Text('Create backup'), onTap: () => Navigator.pop(ctx, 'make')),
          ListTile(leading: const Icon(Icons.download_for_offline_outlined), title: const Text('Restore from backup'), onTap: () => Navigator.pop(ctx, 'restore')),
        ]),
      ),
    );
    if (pick == 'make') await _makeBackup();
    if (pick == 'restore') await _restoreBackup();
  }
  Future<void> _makeBackup() async {
    final id = _c.activeId;
    if (id == null) return;
    final pw = await _askBackupPassword('Protect the backup', confirm: true);
    if (pw == null) return;
    try {
      await _passwords.ensureLoaded();
      final people = <Map<String, Object>>[];
      var skipped = 0;
      for (final who in _c.identities.where((x) => !x.temporary)) {
        try {
          people.add({
            'name': who.name,
            'color': who.color,
            'bookmarks': [for (final b in await GeckoApi.bookmarks(who.id)) {'url': (b['url'] ?? '').toString(), 'title': (b['title'] ?? '').toString(), 'folder': (b['folder'] ?? '').toString()}],
            'reading': [for (final r in await GeckoApi.readingList(who.id)) {'url': (r['url'] ?? '').toString(), 'title': (r['title'] ?? '').toString()}],
          });
        } on NativeFailure {
          skipped++; // a locked identity cannot be read until it is unlocked
        }
      }
      final data = jsonEncode(<String, Object>{
        'v': 2,
        'settings': _s.exportAll(),
        'identities': people,
        'passwords': [for (final p in _passwords.items) {'site': p.site, 'user': p.user, 'password': p.password, 'note': p.note}],
      });
      final sealed = await NativeBridge.backupSeal(data, pw);
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final saved = await NativeBridge.saveTextFile('GhostLeaf-backup-$stamp.glbk', 'application/octet-stream', sealed);
      _toast(saved ? (skipped > 0 ? 'Backup saved. $skipped locked identities were left out. Unlock them and back up again to include them.' : 'Backup saved') : 'Backup cancelled');
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Backup failed');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    }
  }
  Future<void> _restoreBackup() async {
    final id = _c.activeId;
    if (id == null) return;
    final text = await NativeBridge.pickTextFile();
    if (text.trim().isEmpty) return;
    final pw = await _askBackupPassword('Backup password');
    if (pw == null) return;
    try {
      final plain = await NativeBridge.backupOpen(text, pw);
      final d = jsonDecode(plain);
      if (d is! Map) return _toast('The backup file is damaged');
      final settings = d['settings'];
      if (settings is Map) await _s.importAll(Map<String, dynamic>.from(settings));
      Future<void> restoreInto(String target, List<dynamic> marks, List<dynamic> reads) async {
        final haveB = {for (final b in await GeckoApi.bookmarks(target)) (b['url'] ?? '').toString()};
        for (final b in marks) {
          if (b is Map && !haveB.contains(b['url'].toString())) await GeckoApi.addBookmark(target, b['url'].toString(), b['title'].toString(), folder: (b['folder'] ?? '').toString());
        }
        final haveR = {for (final r in await GeckoApi.readingList(target)) (r['url'] ?? '').toString()};
        for (final r in reads) {
          if (r is Map && !haveR.contains(r['url'].toString())) await GeckoApi.saveReadingItem(target, r['url'].toString(), r['title'].toString());
        }
      }
      final people = d['identities'];
      if (people is List) {
        for (final who in people) {
          if (who is! Map) continue;
          final name = who['name'].toString();
          var match = _c.identities.where((x) => !x.temporary && x.name == name).toList();
          if (match.isEmpty) {
            await GeckoApi.createIdentity(name: name, temporary: false, color: (who['color'] as num?)?.toInt() ?? 0x10B981);
            await _c.refreshIdentities();
            match = _c.identities.where((x) => !x.temporary && x.name == name).toList();
          }
          if (match.isEmpty || match.first.isLocked) continue;
          await restoreInto(match.first.id, who['bookmarks'] as List? ?? const [], who['reading'] as List? ?? const []);
        }
      } else {
        await restoreInto(id, d['bookmarks'] as List? ?? const [], d['reading'] as List? ?? const []);
      }
      await _passwords.ensureLoaded();
      for (final p in (d['passwords'] as List? ?? const [])) {
        if (p is! Map) continue;
        final site = p['site'].toString();
        final user = p['user'].toString();
        if (_passwords.items.any((x) => x.site == site && x.user == user)) continue;
        await _passwords.upsert(PasswordEntry(id: PasswordStore.newId(), site: site, user: user, password: p['password'].toString(), note: (p['note'] ?? '').toString()));
      }
      if (mounted) setState(() {});
      _toast('Backup restored. Restart GhostLeaf to apply every setting.');
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Restore failed');
    } on NativeFailure catch (e) {
      _toast(e.toString());
    } on FormatException {
      _toast('The backup file is damaged');
    }
  }
  Future<void> _addTile() async {
    final name = TextEditingController();
    final url = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add quick access site'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: url, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'Address, for example example.com')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    final n = name.text.trim();
    var u = url.text.trim();
    name.dispose();
    url.dispose();
    if (ok != true || u.isEmpty) return;
    if (!u.contains('://')) u = 'https://$u';
    final parsed = Uri.tryParse(u);
    if (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty) return _toast('Only https addresses can be added');
    await _s.setQuickTiles([..._s.quickTiles, [n.isEmpty ? parsed.host : n, u]]);
    if (mounted) setState(() {});
  }
  Future<void> _removeTile(List<String> tile) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${tile[0]}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (yes != true) return;
    await _s.setQuickTiles([for (final t in _s.quickTiles) if (t[1] != tile[1] || t[0] != tile[0]) t]);
    if (mounted) setState(() {});
  }
  Widget _homeDashboard(IdentityInfo identity, TabInfo? tab) {
    final secure = tab?.secure ?? false;
    final compact = _s.compactMode;
    final gap = compact ? 12.0 : 20.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(compact ? 14 : 20, compact ? 16 : 28, compact ? 14 : 20, 24),
      children: [
        SizedBox(height: compact ? 2 : 10),
        const Center(child: Icon(Icons.eco, size: 42, color: Color(0xFF5EEAD4))),
        const SizedBox(height: 8),
        const Center(child: Text('GhostLeaf', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: 0.4))),
        const Center(child: Text('Private browsing, on your terms', style: TextStyle(color: Colors.white60, fontSize: 12))),
        SizedBox(height: gap),
        Card(color: kCard, child: ListTile(
          leading: Icon(Icons.shield_outlined, color: secure ? kGreen : Colors.white54, size: 28),
          title: Text(secure ? 'Secure connection' : 'Security overview'),
          subtitle: Text('${tab?.blocked ?? 0} trackers blocked · ${identity.name} identity'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(_menu('security')),
        )),
        SizedBox(height: gap),
        const Text('Quick access', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final site in _s.quickTiles)
            GestureDetector(
              onLongPress: () => unawaited(_removeTile(site)),
              child: ActionChip(avatar: const Icon(Icons.public, size: 18), label: Text(site[0]), onPressed: () => unawaited(_navigateFromHome(site[1]))),
            ),
          ActionChip(avatar: const Icon(Icons.add, size: 18), label: const Text('Add'), onPressed: () => unawaited(_addTile())),
        ]),
        if (_s.showLibrary) ...[
          SizedBox(height: gap),
          const Text('Your library', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(color: kCard, child: Column(children: [
            ListTile(leading: const Icon(Icons.bookmarks_outlined), title: const Text('Bookmarks'), trailing: const Icon(Icons.chevron_right), onTap: _openBookmarks),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.bookmark_added_outlined), title: const Text('Reading List'), trailing: const Icon(Icons.chevron_right), onTap: _openReadingList),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.download_outlined), title: const Text('Downloads'), trailing: const Icon(Icons.chevron_right), onTap: _openDownloads),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.history), title: const Text('History'), trailing: const Icon(Icons.chevron_right), onTap: _openHistory),
          ])),
        ],
        if (_s.showRecentlyVisited) ...[
          SizedBox(height: gap),
          Row(children: [
            const Expanded(child: Text('Recently visited', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            TextButton(onPressed: _openHistory, child: const Text('See all')),
          ]),
          FutureBuilder<List<Map<Object?, Object?>>>(future: _homeHistory, builder: (context, snapshot) {
            final rows = snapshot.data ?? const <Map<Object?, Object?>>[];
            if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
            if (rows.isEmpty) return const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Your recent sites will appear here when history is enabled.', style: TextStyle(color: Colors.white54)));
            return Card(color: kCard, child: Column(children: [
              for (final row in rows.take(5))
                ListTile(dense: true, leading: const Icon(Icons.public, size: 19),
                  title: Text((row['title'] ?? row['url'] ?? 'Website').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text((row['url'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () => unawaited(_navigateFromHome((row['url'] ?? '').toString()))),
            ]));
          }),
        ],
      ],
    );
  }
  Widget _hideable(Widget bar) {
    final hide = _s.hideBarsOnScroll && _c.scrollingDown.value && !_showHome && !_urlFocus.hasFocus;
    return AnimatedSize(duration: const Duration(milliseconds: 160), alignment: Alignment.topCenter, child: hide ? const SizedBox(width: double.infinity) : bar);
  }
  Future<void> _swipeTab(double velocity) async {
    if (_urlFocus.hasFocus || velocity.abs() < 500 || _c.tabs.length < 2) return;
    final i = _c.tabs.indexWhere((x) => x.id == _c.selected?.id);
    if (i < 0) return;
    final next = (i + (velocity < 0 ? 1 : -1)).clamp(0, _c.tabs.length - 1);
    if (next == i) return;
    await _c.selectTab(_c.tabs[next].id);
    if (mounted) setState(() => _showHome = false);
  }
  Widget _topBar(IdentityInfo? a, TabInfo? t) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (d) => unawaited(_swipeTab(d.primaryVelocity ?? 0)),
      child: _topBarBody(a, t),
    );
  }
  Widget _topBarBody(IdentityInfo? a, TabInfo? t) {
    return Container(
      color: kBar,
      padding: const EdgeInsets.fromLTRB(6, 4, 2, 4),
      child: Row(children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showIdentitySwitcher(context, _c),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: a == null ? const Icon(Icons.person) : IdentityAvatar(identity: a, size: 34),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: TextField(
            controller: _urlCtl,
            focusNode: _urlFocus,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.go,
            style: const TextStyle(fontSize: 14),
            onSubmitted: _submit,
            onChanged: _onUrlChanged,
            onTap: () => _urlCtl.selection = TextSelection(baseOffset: 0, extentOffset: _urlCtl.text.length),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: kCard,
              hintText: 'Search or enter address',
              prefixIcon: Icon(t != null && t.secure ? Icons.lock : Icons.lock_open, size: 16, color: t != null && t.secure ? kGreen : Colors.white38),
              prefixIconConstraints: const BoxConstraints(minWidth: 32),
              suffixIcon: t == null || _showHome ? Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: 'Scan QR code', visualDensity: VisualDensity.compact, icon: const Icon(Icons.qr_code_scanner, size: 19), onPressed: a == null || a.isLocked ? null : _scanQr),
                IconButton(tooltip: 'Voice search', visualDensity: VisualDensity.compact, icon: const Icon(Icons.mic_none, size: 19), onPressed: a == null || a.isLocked ? null : () async {
                final heard = await NativeBridge.voiceSearch();
                if (heard.trim().isNotEmpty && mounted) {
                  _urlCtl.text = heard.trim();
                  unawaited(_submit(heard.trim()));
                }
              }),
              ]) : _urlFocus.hasFocus ? Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: 'Copy link', visualDensity: VisualDensity.compact, icon: const Icon(Icons.copy, size: 18), onPressed: a == null || a.isLocked ? null : () => unawaited(_copyPageLink())),
                IconButton(tooltip: 'Share page', visualDensity: VisualDensity.compact, icon: const Icon(Icons.share, size: 18), onPressed: a == null || a.isLocked ? null : () => unawaited(_tabCommand(GeckoApi.sharePage))),
              ]) : IconButton(tooltip: t.loading ? 'Stop loading' : 'Refresh', visualDensity: VisualDensity.compact, icon: Icon(t.loading ? Icons.close : Icons.refresh, size: 19), onPressed: a == null || a.isLocked ? null : () => _tabAction(t.loading ? GeckoApi.stop : GeckoApi.reload)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
          ),
        ),
        if (t != null && t.blocked > 0)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Tooltip(message: '${t.blocked} trackers blocked', child: Chip(avatar: Icon(Icons.shield, size: 14, color: kGreen), label: Text('${t.blocked}', style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero)),
          ),
        IconButton(icon: const Icon(Icons.local_fire_department, color: Color(0xFFEF4444), size: 22), tooltip: 'Quick panic', onPressed: _quickPanic),
      ]),
    );
  }
  Widget _bottomBar(IdentityInfo? a, TabInfo? t) {
    final locked = a == null || a.isLocked;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: kBar,
        border: Border(top: BorderSide(color: dark ? Colors.white10 : const Color(0xFFD5DCE5))),
      ),
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _navItem(Icons.arrow_back, 'Back', false, () => unawaited(_tabAction(GeckoApi.back)), disabled: locked || _showHome || t == null || !t.canBack),
        _navItem(Icons.arrow_forward, 'Forward', false, () => unawaited(_tabAction(GeckoApi.forward)), disabled: locked || _showHome || t == null || !t.canForward),
        _navItem(Icons.home_outlined, 'Home', _showHome, _home),
        _navItem(Icons.tab, 'Tabs ${_c.tabs.length}', false, _showTabs, disabled: locked),
        _navItem(Icons.more_horiz, 'More', false, _showMoreSheet),
      ]),
    );
  }
  Widget _navItem(IconData icon, String label, bool selected, VoidCallback action, {bool disabled = false}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final inactive = dark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final disabledColor = dark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
    return Expanded(
      child: InkWell(
        onTap: disabled ? null : action,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 21, color: disabled ? disabledColor : selected ? kGreen : inactive),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: disabled ? disabledColor : selected ? kGreen : inactive)),
          ]),
        ),
      ),
    );
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/ui/gecko_view.dart)"
cat > lib/ui/gecko_view.dart <<'GHOSTLEAF_EOF'
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
class GeckoSurface extends StatelessWidget {
  const GeckoSurface({super.key, required this.identityId, required this.tabId});
  final String identityId;
  final String tabId;
  static const String viewType = 'ghostleaf/gecko';
  @override
  Widget build(BuildContext context) {
    return PlatformViewLink(
      key: ValueKey<String>('$identityId/$tabId'),
      viewType: viewType,
      surfaceFactory: (BuildContext context, PlatformViewController controller) {
        return AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
            Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
          },
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        );
      },
      onCreatePlatformView: (PlatformViewCreationParams params) {
        return PlatformViewsService.initExpensiveAndroidView(
          id: params.id,
          viewType: viewType,
          layoutDirection: TextDirection.ltr,
          creationParams: <String, Object?>{'identityId': identityId, 'tabId': tabId},
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () => params.onFocusChanged(true),
        )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..create();
      },
    );
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/ui/identity_screens.dart)"
cat > lib/ui/identity_screens.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../services/gecko_api.dart';
import '../services/identity_controller.dart';
import '../services/secure_stores.dart';
import '../services/settings_store.dart';
import 'screens.dart';
const Map<String, IconData> kIdentityIcons = {
  'person': Icons.person,
  'work': Icons.work,
  'shopping': Icons.shopping_bag,
  'bank': Icons.account_balance,
  'game': Icons.sports_esports,
  'school': Icons.school,
  'shield': Icons.shield,
  'bolt': Icons.bolt,
};
const List<int> kIdentityColors = [0x10B981, 0x3B82F6, 0xF59E0B, 0xEF4444, 0x8B5CF6, 0xEC4899, 0x14B8A6, 0x64748B];
const Map<String, String> kClosePolicies = {
  'manual': 'Only when I delete it',
  'lastTab': 'When its last tab closes',
  'appExit': 'When the app exits',
  'inactivity': 'After a period of inactivity',
  'oneTime': 'One-time: when I leave it',
};
IconData iconFor(IdentityInfo i) => i.temporary ? Icons.timer_outlined : (kIdentityIcons[i.icon] ?? Icons.person);
class IdentityAvatar extends StatelessWidget {
  const IdentityAvatar({super.key, required this.identity, this.size = 36});
  final IdentityInfo identity;
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: identity.tint.withValues(alpha: 0.25), shape: BoxShape.circle, border: Border.all(color: identity.tint, width: 2)),
      child: Icon(iconFor(identity), size: size * 0.55, color: identity.tint),
    );
  }
}
String _plain(Object e) => e is NativeFailure ? e.toString() : 'Something went wrong';
void _say(BuildContext context, String m) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
}
Future<void> showIdentitySwitcher(BuildContext context, IdentityController c) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kBar,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => ListenableBuilder(
        listenable: c,
        builder: (ctx, _) => ListView(controller: scroll, children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Identities', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Each identity is a separate browser: its own cookies, storage, history, tabs and permissions.',
                style: TextStyle(fontSize: 12, color: Colors.white60)),
          ),
          for (final i in c.identities)
            ListTile(
              leading: IdentityAvatar(identity: i),
              title: Row(children: [
                Flexible(child: Text(i.name, overflow: TextOverflow.ellipsis)),
                if (i.temporary) const Padding(padding: EdgeInsets.only(left: 6), child: Chip(label: Text('temporary', style: TextStyle(fontSize: 10)), visualDensity: VisualDensity.compact)),
                if (i.hasLock) Padding(padding: const EdgeInsets.only(left: 6), child: Icon(i.isLocked ? Icons.lock : Icons.lock_open, size: 16, color: Colors.white54)),
              ]),
              subtitle: Text('${i.tabCount} tab${i.tabCount == 1 ? '' : 's'}${i.id == c.activeId ? ' · current' : ''}', style: const TextStyle(fontSize: 12)),
              selected: i.id == c.activeId,
              onTap: () async {
                Navigator.pop(ctx);
                await _switch(context, c, i);
              },
              trailing: PopupMenuButton<String>(
                onSelected: (v) => _menu(context, c, i, v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(value: 'lock', child: Text('Lock settings')),
                  if (i.hasLock && !i.isLocked) const PopupMenuItem(value: 'lockNow', child: Text('Lock now')),
                  const PopupMenuItem(value: 'perms', child: Text('Site permissions')),
                  const PopupMenuItem(value: 'clear', child: Text('Clear its data')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ),
          const Divider(),
          ListTile(leading: Icon(Icons.add_circle_outline, color: kGreen), title: const Text('New permanent identity'), onTap: () {
            Navigator.pop(ctx);
            unawaited(showIdentityEditor(context, c, temporary: false));
          }),
          ListTile(leading: Icon(Icons.timer_outlined, color: kGreen), title: const Text('New temporary identity'), subtitle: const Text('Kept in memory only, destroyed by its policy'), onTap: () {
            Navigator.pop(ctx);
            unawaited(showIdentityEditor(context, c, temporary: true));
          }),
          const SizedBox(height: 24),
        ]),
      ),
    ),
  );
}
Future<void> _switch(BuildContext context, IdentityController c, IdentityInfo i) async {
  try {
    await c.switchTo(i.id);
  } catch (e) {
    if (context.mounted) _say(context, _plain(e));
  }
}
Future<void> _menu(BuildContext context, IdentityController c, IdentityInfo i, String v) async {
  try {
    switch (v) {
      case 'edit':
        await showIdentityEditor(context, c, edit: i);
        break;
      case 'lock':
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LockSettingsScreen(controller: c, identity: i)));
        break;
      case 'lockNow':
        await GeckoApi.lock(i.id);
        break;
      case 'perms':
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PermissionsScreen(identity: i)));
        break;
      case 'clear':
        await _confirmData(context, c, i);
        break;
      case 'delete':
        await _confirmDelete(context, c, i);
        break;
    }
  } catch (e) {
    if (context.mounted) _say(context, _plain(e));
  }
}
Future<String?> _typeToConfirm(BuildContext context, String title, String body, String phrase) {
  final ctl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(body),
        const SizedBox(height: 12),
        Text('Type "$phrase" to confirm.', style: const TextStyle(fontSize: 12, color: Colors.white60)),
        TextField(controller: ctl, autofocus: true),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Confirm')),
      ],
    ),
  );
}
Future<void> _confirmDelete(BuildContext context, IdentityController c, IdentityInfo i) async {
  String? typed;
  if (!i.temporary) {
    typed = await _typeToConfirm(context, 'Delete "${i.name}"?',
        'Its cookies, logins, tabs, history, bookmarks and permissions are destroyed. This cannot be undone.', i.name);
    if (typed == null) return;
  }
  try {
    await c.remove(i.id, confirm: typed);
  } catch (e) {
    if (context.mounted) _say(context, _plain(e));
  }
}
Future<void> _confirmData(BuildContext context, IdentityController c, IdentityInfo i) async {
  String? typed;
  if (!i.temporary) {
    typed = await _typeToConfirm(context, 'Clear data of "${i.name}"?', 'Closes its tabs and erases its cookies, storage, cache and history. The identity, its lock and its bookmarks stay.', i.name);
    if (typed == null) return;
  }
  try {
    await GeckoApi.clearData(i.id, confirm: typed);
    await OfflineArticles.removeIdentity(i.id);
    if (i.id == c.activeId) await c.loadTabs();
    if (context.mounted) _say(context, 'Data cleared');
  } catch (e) {
    if (context.mounted) _say(context, _plain(e));
  }
}
Future<void> showIdentityEditor(BuildContext context, IdentityController c, {IdentityInfo? edit, bool temporary = false}) async {
  final isTemp = edit?.temporary ?? temporary;
  final name = TextEditingController(text: edit?.name ?? '');
  var color = edit?.color ?? kIdentityColors[c.identities.length % kIdentityColors.length];
  var icon = edit?.icon ?? 'person';
  var policy = edit?.closePolicy ?? (isTemp ? 'appExit' : 'manual');
  var ttl = (edit?.ttlMinutes ?? 0) > 0 ? edit!.ttlMinutes : 30;
  var keepHistory = edit?.keepHistory ?? true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(edit == null ? (isTemp ? 'New temporary identity' : 'New identity') : 'Edit identity'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(controller: name, maxLength: 40, decoration: const InputDecoration(labelText: 'Name'), autofocus: edit == null),
            Wrap(spacing: 8, children: [
              for (final k in kIdentityColors)
                GestureDetector(
                  onTap: () => set(() => color = k),
                  child: CircleAvatar(radius: 14, backgroundColor: Color(0xFF000000 | k), child: color == k ? const Icon(Icons.check, size: 16, color: Colors.white) : null),
                ),
            ]),
            const SizedBox(height: 12),
            if (!isTemp)
              Wrap(spacing: 6, children: [
                for (final e in kIdentityIcons.entries)
                  ChoiceChip(label: Icon(e.value, size: 18), selected: icon == e.key, onSelected: (_) => set(() => icon = e.key)),
              ]),
            if (isTemp) ...[
              const Text('Destroy this identity', style: TextStyle(fontSize: 12, color: Colors.white60)),
              DropdownButton<String>(
                isExpanded: true,
                value: policy,
                items: [for (final e in kClosePolicies.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                onChanged: (v) => set(() => policy = v ?? policy),
              ),
              if (policy == 'inactivity')
                DropdownButton<int>(
                  isExpanded: true,
                  value: const [5, 15, 30, 60, 240].contains(ttl) ? ttl : 30,
                  items: [for (final m in const [5, 15, 30, 60, 240]) DropdownMenuItem(value: m, child: Text('After $m min idle'))],
                  onChanged: (v) => set(() => ttl = v ?? ttl),
                ),
              const Text('Temporary identities live in memory only: nothing about them is written to disk.', style: TextStyle(fontSize: 11, color: Colors.white54)),
            ] else
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Keep history'), value: keepHistory, onChanged: (v) => set(() => keepHistory = v)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(edit == null ? 'Create' : 'Save')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  try {
    if (edit == null) {
      final i = await c.create(name: name.text, temporary: isTemp, color: color, closePolicy: policy, ttl: ttl);
      if (i != null) await c.switchTo(i.id);
    } else {
      await GeckoApi.updateIdentity(edit.id, name: name.text, color: color, icon: icon, keepHistory: keepHistory, closePolicy: isTemp ? policy : null, ttlMinutes: isTemp ? ttl : null);
      await c.refreshIdentities();
    }
  } catch (e) {
    if (context.mounted) _say(context, _plain(e));
  }
}
class LockSettingsScreen extends StatefulWidget {
  const LockSettingsScreen({super.key, required this.controller, required this.identity});
  final IdentityController controller;
  final IdentityInfo identity;
  @override
  State<LockSettingsScreen> createState() => _LockSettingsScreenState();
}
class _LockSettingsScreenState extends State<LockSettingsScreen> {
  late String _method = widget.identity.lockMethod;
  late bool _auto = widget.identity.autoLock;
  late int _secs = widget.identity.lockSeconds;
  late bool _reauth = widget.identity.reauthOnSwitch;
  final TextEditingController _pin = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }
  Future<void> _save() async {
    if (_method == 'pin' && _pin.text.isEmpty && widget.identity.lockMethod != 'pin') {
      _say(context, 'Choose a PIN of at least 6 digits');
      return;
    }
    if (_method == 'pin' && _pin.text.isNotEmpty && _pin.text.length < 6) {
      _say(context, 'The PIN needs at least 6 characters');
      return;
    }
    setState(() => _busy = true);
    try {
      await GeckoApi.setLock(widget.identity.id,
          method: _method, pin: _pin.text.isEmpty ? null : _pin.text, autoLock: _auto, lockSeconds: _secs, reauth: _reauth);
      await widget.controller.refreshIdentities();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _say(context, _plain(e));
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: Text('Lock: ${widget.identity.name}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('This lock protects only this identity. Opening it, or its saved logins and history, needs the method below.',
            style: TextStyle(color: Colors.white70)),
        RadioGroup<String>(
          groupValue: _method,
          onChanged: (v) => setState(() => _method = v ?? _method),
          child: Column(children: [
            const RadioListTile<String>(title: Text('No lock'), value: 'none'),
            if (c.biometric || _method == 'biometric')
              const RadioListTile<String>(title: Text('Fingerprint / face'), subtitle: Text('Biometric only'), value: 'biometric'),
            if (c.credential || _method == 'device')
              const RadioListTile<String>(title: Text('Device screen lock'), subtitle: Text('Biometric, PIN, pattern or password of the phone'), value: 'device'),
            const RadioListTile<String>(title: Text('Separate PIN'), subtitle: Text('Its own PIN, with lockout after wrong tries'), value: 'pin'),
          ]),
        ),
        if (_method == 'pin')
          TextField(controller: _pin, obscureText: true, keyboardType: TextInputType.visiblePassword, decoration: InputDecoration(labelText: widget.identity.lockMethod == 'pin' ? 'New PIN (leave empty to keep)' : 'PIN (6+ characters)')),
        if (_method != 'none') ...[
          SwitchListTile(title: const Text('Auto-lock'), value: _auto, onChanged: (v) => setState(() => _auto = v)),
          if (_auto)
            ListTile(
              title: const Text('Lock after'),
              trailing: DropdownButton<int>(
                value: const [0, 30, 60, 300, 900].contains(_secs) ? _secs : 300,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Leaving the app')),
                  DropdownMenuItem(value: 30, child: Text('30 seconds')),
                  DropdownMenuItem(value: 60, child: Text('1 minute')),
                  DropdownMenuItem(value: 300, child: Text('5 minutes')),
                  DropdownMenuItem(value: 900, child: Text('15 minutes')),
                ],
                onChanged: (v) => setState(() => _secs = v ?? _secs),
              ),
            ),
          SwitchListTile(title: const Text('Ask again when switching to it'), value: _reauth, onChanged: (v) => setState(() => _reauth = v)),
        ],
        const SizedBox(height: 16),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
      ]),
    );
  }
}
class IdentityLockedView extends StatefulWidget {
  const IdentityLockedView({super.key, required this.controller, required this.identity});
  final IdentityController controller;
  final IdentityInfo identity;
  @override
  State<IdentityLockedView> createState() => _IdentityLockedViewState();
}
class _IdentityLockedViewState extends State<IdentityLockedView> {
  final TextEditingController _pin = TextEditingController();
  String? _error;
  bool _busy = false;
  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }
  Future<void> _unlock() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.controller.unlock(widget.identity.id, pin: widget.identity.lockMethod == 'pin' ? _pin.text : null);
      _pin.clear();
    } on NativeFailure catch (e) {
      await widget.controller.refreshIdentities();
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final i = widget.identity;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          IdentityAvatar(identity: i, size: 64),
          const SizedBox(height: 12),
          Text('${i.name} is locked', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (i.lockMethod == 'pin')
            SizedBox(
              width: 240,
              child: TextField(controller: _pin, obscureText: true, textAlign: TextAlign.center, keyboardType: TextInputType.visiblePassword, onSubmitted: (_) => _unlock(), decoration: const InputDecoration(hintText: 'PIN')),
            ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: Colors.orange))),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _busy ? null : _unlock, icon: Icon(i.lockMethod == 'pin' ? Icons.lock_open : Icons.fingerprint), label: const Text('Unlock')),
          TextButton(onPressed: () => showIdentitySwitcher(context, widget.controller), child: const Text('Use another identity')),
        ]),
      ),
    );
  }
}
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key, required this.identity});
  final IdentityInfo identity;
  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}
class _PermissionsScreenState extends State<PermissionsScreen> {
  List<Map<Object?, Object?>> _rows = const [];
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }
  Future<void> _load() async {
    try {
      final r = await GeckoApi.permissions(widget.identity.id);
      if (mounted) setState(() => _rows = r);
    } catch (e) {
      if (mounted) _say(context, _plain(e));
    }
    if (mounted) setState(() => _loading = false);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: Text('Permissions: ${widget.identity.name}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rows.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No saved decisions. Sites are denied location, notifications and similar powers by default, and a decision here applies to this identity only.',
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                  ),
                )
              : ListView(children: [
                  for (final r in _rows)
                    ListTile(
                      title: Text(Uri.tryParse((r['origin'] ?? '').toString())?.host ?? (r['origin'] ?? '').toString()),
                      subtitle: Text('${r['perm']}: ${r['value'] == 1 ? 'allowed' : 'blocked'}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          try {
                            await GeckoApi.removePermission(widget.identity.id, (r['key'] ?? '').toString(), (r['perm'] ?? '').toString());
                            await _load();
                          } catch (e) {
                            if (context.mounted) _say(context, _plain(e));
                          }
                        },
                      ),
                    ),
                ]),
    );
  }
}
class ProbeRulesScreen extends StatefulWidget {
  const ProbeRulesScreen({super.key, required this.identityId, required this.tabId, required this.host});
  final String identityId;
  final String tabId;
  final String host;
  @override
  State<ProbeRulesScreen> createState() => _ProbeRulesScreenState();
}

class _ProbeRulesScreenState extends State<ProbeRulesScreen> {
  List<Map<Object?, Object?>> _items = const <Map<Object?, Object?>>[];
  List<String> _rules = const <String>[];
  int _threshold = 3;
  bool _loading = true;
  String? _error;
  String _version = '';
  String _source = 'bundled';
  bool _updatesEnabled = false;
  bool _updating = false;
  String _updateNote = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (widget.tabId.isEmpty) {
      setState(() { _loading = false; _error = 'Open a website first. The blocker runs inside the page.'; });
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final probe = await GeckoApi.probe(widget.identityId, widget.tabId);
      final rules = await GeckoApi.rules(widget.identityId, widget.tabId);
      final items = probe['items'];
      final list = rules['rules'];
      if (!mounted) return;
      setState(() {
        _items = items is List ? <Map<Object?, Object?>>[for (final e in items) if (e is Map) Map<Object?, Object?>.from(e)] : const <Map<Object?, Object?>>[];
        _rules = list is List ? <String>[for (final e in list) e.toString()] : const <String>[];
        _threshold = (probe['threshold'] as num?)?.toInt() ?? 3;
        _applyVersion(rules);
        _loading = false;
      });
    } on NativeFailure {
      if (mounted) setState(() { _loading = false; _error = 'The blocker is not running on this page. Open a normal website and try again.'; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  void _applyVersion(Map<Object?, Object?> rules) {
    _version = rules['version']?.toString() ?? '';
    _source = rules['source']?.toString() ?? 'bundled';
    _updatesEnabled = rules['updatesEnabled'] == true;
    switch (rules['update']?.toString()) {
      case 'updated': _updateNote = 'Rules updated.'; break;
      case 'current': _updateNote = 'Rules are up to date.'; break;
      case 'rejected': _updateNote = 'An update was rejected (${rules['updateMessage'] ?? 'not trusted'}). Keeping the current rules.'; break;
      case 'failed': _updateNote = 'Could not check for updates. Keeping the current rules.'; break;
      case 'disabled': _updateNote = 'Updates are not set up in this build.'; break;
      default: break;
    }
  }

  String get _versionLabel {
    if (_version.length != 14) return 'Blocking rules: built in';
    final d = '${_version.substring(0, 4)}-${_version.substring(4, 6)}-${_version.substring(6, 8)}';
    return 'Blocking rules: $d (${_source == 'updated' ? 'updated' : 'built in'})';
  }

  Future<void> _checkUpdates() async {
    if (_updating) return;
    setState(() { _updating = true; _updateNote = 'Checking...'; });
    try {
      final r = await GeckoApi.updateRules(widget.identityId, widget.tabId);
      if (mounted) setState(() => _applyVersion(r));
    } catch (_) {
      if (mounted) setState(() => _updateNote = 'Could not reach the blocker on this page.');
    }
    if (mounted) setState(() => _updating = false);
  }

  Future<void> _forget(String site) async {
    try {
      await GeckoApi.forgetRule(widget.identityId, widget.tabId, site);
    } catch (_) {}
    await _load();
  }

  String _stateLabel(String state) {
    switch (state) {
      case 'learned': return 'Learned and blocked';
      case 'advertising': return 'Blocked: ads';
      case 'analytics': return 'Blocked: analytics';
      case 'social': return 'Blocked: social';
      case 'attribution': return 'Blocked: attribution';
      case 'custom': return 'Blocked by you';
      case 'adult': return 'Blocked: adult list';
      case 'watching': return 'Watching';
      case 'safe': return 'Protected';
      default: return 'Seen';
    }
  }

  Widget _probeTab() {
    if (_items.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No third-party requests seen on this page yet. Reload it, then pull down to refresh.', textAlign: TextAlign.center)));
    }
    final blocked = _items.where((e) => !const {'watching', 'seen', 'safe'}.contains(e['state'])).length;
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text('${widget.host.isEmpty ? 'This page' : widget.host}: ${_items.length} third parties, $blocked blocked. '
              'A third party that sets cookies on $_threshold different sites is learned and blocked from then on.',
              style: const TextStyle(fontSize: 12, color: Colors.white60)),
        ),
        for (final e in _items)
          ListTile(
            dense: true,
            title: Text(e['site']?.toString() ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text([
              (e['types'] is List ? (e['types'] as List).join(', ') : ''),
              if (e['cookie'] == true) 'sets cookies',
              if (e['state'] == 'watching') 'seen on ${e['seenOn'] ?? 0} of $_threshold sites',
            ].where((x) => x.isNotEmpty).join(' · ')),
            trailing: Text(_stateLabel(e['state']?.toString() ?? ''), style: TextStyle(fontSize: 12, color: (e['state'] == 'watching' || e['state'] == 'seen' || e['state'] == 'safe') ? Colors.white60 : kGreen)),
          ),
      ],
    );
  }

  // Only real blocking rules are shown and copied: no headers, comments or metadata.
  String _ruleText(String site) => '||$site^\$third-party';

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _versionCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_versionLabel, style: const TextStyle(fontSize: 13)),
                if (_updateNote.isNotEmpty) Text(_updateNote, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              ],
            ),
          ),
          if (_updatesEnabled)
            OutlinedButton(onPressed: _updating ? null : () => unawaited(_checkUpdates()), child: Text(_updating ? 'Checking' : 'Check for updates')),
        ],
      ),
    );
  }

  Widget _rulesTab() {
    if (_rules.isEmpty) {
      return ListView(children: [
        _versionCard(),
        const Padding(padding: EdgeInsets.all(24), child: Text('No learned rules yet. Browse normally and trackers that follow you across sites will appear here.', textAlign: TextAlign.center)),
      ]);
    }
    return ListView(
      children: [
        _versionCard(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text('${_rules.length} blocking rules. Headers, comments and metadata are not included. Remove a rule if a site stops working; it will not be learned again.',
              style: const TextStyle(fontSize: 12, color: Colors.white60)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.copy_all),
                  label: const Text('Copy All Rules'),
                  onPressed: () => unawaited(_copy(_rules.map(_ruleText).join('\n'), 'Copied ${_rules.length} rules')),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: () => unawaited(_load()), child: const Text('Refresh')),
            ],
          ),
        ),
        for (final site in _rules)
          ListTile(
            dense: true,
            title: Text(_ruleText(site), style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
            onTap: () => unawaited(_copy(_ruleText(site), 'Rule copied')),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(onPressed: () => unawaited(_copy(_ruleText(site), 'Rule copied')), child: const Text('Copy')),
                IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Remove rule', onPressed: () => unawaited(_forget(site))),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Probe and rules'),
          actions: [IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () => unawaited(_load()))],
          bottom: const TabBar(tabs: [Tab(text: 'Probe'), Tab(text: 'Rules')]),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)))
                : TabBarView(children: [_probeTab(), _rulesTab()]),
      ),
    );
  }
}

class SecurityCenterScreen extends StatefulWidget {
  const SecurityCenterScreen({super.key, required this.controller, required this.settings});
  final IdentityController controller;
  final AppSettings settings;
  @override
  State<SecurityCenterScreen> createState() => _SecurityCenterScreenState();
}
class _SecurityCenterScreenState extends State<SecurityCenterScreen> {
  List<Map<Object?, Object?>> _events = const [];
  List<Map<Object?, Object?>>? _tests;
  bool _testing = false;
  @override
  void initState() {
    super.initState();
    _load();
  }
  Future<void> _load() async {
    try {
      final r = await GeckoApi.securityEvents();
      if (mounted) setState(() => _events = r);
    } catch (_) {
    }
  }
  Future<void> _runTests() async {
    setState(() => _testing = true);
    try {
      final r = await GeckoApi.selfTest();
      if (mounted) setState(() => _tests = r);
    } catch (e) {
      if (mounted) _say(context, _plain(e));
    }
    if (mounted) {
      setState(() => _testing = false);
      unawaited(widget.controller.refreshIdentities());
      unawaited(_load());
    }
  }
  Future<void> _quickPanic() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quick Panic'),
        content: Text(widget.settings.panicWipesVault
            ? 'Destroys all temporary identities, locks every permanent identity, cancels active downloads, and permanently erases the encrypted download vault.'
            : 'Destroys all temporary identities, locks every permanent identity, and cancels active downloads. Permanent identity data and saved vault downloads are kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm panic'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final authenticated = await GeckoApi.authenticate('Confirm Quick Panic');
      if (!authenticated || !mounted) {
        _say(context, 'Quick Panic cancelled: device authentication was not completed.');
        return;
      }
      try {
        await widget.controller.downloads.cancelAll();
      } catch (_) {}
      await GeckoApi.panic('quick', wipeVault: widget.settings.panicWipesVault);
      await widget.controller.refreshIdentities();
      await widget.controller.loadTabs();
      unawaited(_load());
      if (mounted) _say(context, 'Quick Panic complete. Temporary identities removed; permanent identities are locked.');
    } catch (e) {
      if (mounted) _say(context, _plain(e));
    }
  }
  Future<void> _wipeAll() async {
    final typed = await _typeToConfirm(context, 'Erase everything?', widget.settings.panicWipesVault
        ? 'Deletes every identity and irreversibly destroys the encrypted download vault. This cannot be undone.'
        : 'Deletes every identity, including permanent ones, with all their logins, tabs, bookmarks and history. This cannot be undone.', 'WIPE EVERYTHING');
    if (typed == null) return;
    try {
      try {
        await widget.controller.downloads.cancelAll();
      } catch (_) {}
      await GeckoApi.panic('everything', confirm: typed, wipeVault: widget.settings.panicWipesVault);
      try {
        await OfflineArticles.clearAll();
      } catch (_) {
        if (mounted) _say(context, 'Saved offline pages could not be erased');
      }
      await widget.controller.start();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _say(context, _plain(e));
    }
  }
  @override
  Widget build(BuildContext context) {
    String when(Object? ts) {
      final d = DateTime.fromMillisecondsSinceEpoch((ts as num?)?.toInt() ?? 0);
      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
    }
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: const Text('Security centre')),
      body: ListView(children: [
        ListTile(leading: const Icon(Icons.bolt, color: Colors.orange), title: const Text('Quick panic'), subtitle: const Text('Temporary identities removed; storage cleanup is queued for retry. Permanent data is kept.'), onTap: _quickPanic),
        ListTile(leading: const Icon(Icons.delete_forever, color: Colors.redAccent), title: const Text('Erase everything'), subtitle: const Text('Requires typing a confirmation phrase'), onTap: _wipeAll),
        const Divider(),
        ListTile(
          leading: Icon(Icons.verified_user, color: kGreen),
          title: const Text('Run isolation tests'),
          subtitle: const Text('Creates throwaway identities and checks that they cannot reach each other'),
          trailing: _testing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
          onTap: _testing ? null : _runTests,
        ),
        if (_tests != null)
          for (final t in _tests!)
            ListTile(
              dense: true,
              leading: Icon(t['pass'] == true ? Icons.check_circle : Icons.error, color: t['pass'] == true ? kGreen : Colors.redAccent, size: 20),
              title: Text((t['name'] ?? '').toString()),
              subtitle: (t['detail'] ?? '').toString().isEmpty ? null : Text((t['detail'] ?? '').toString()),
            ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(children: [
            Expanded(child: Text('SECURITY LOG', style: TextStyle(fontSize: 12, color: kGreen, letterSpacing: 1))),
            TextButton(
              onPressed: () async {
                try {
                  await GeckoApi.clearSecurityEvents();
                } catch (_) {}
                await _load();
              },
              child: const Text('Clear'),
            ),
          ]),
        ),
        if (_events.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Nothing recorded.', style: TextStyle(color: Colors.white54))),
        for (final e in _events)
          ListTile(
            dense: true,
            title: Text((e['kind'] ?? '').toString().replaceAll('_', ' ')),
            subtitle: Text([
              widget.controller.identities.where((i) => i.id == e['identity']).map((i) => i.name).join(),
              (e['detail'] ?? '').toString(),
            ].where((s) => s.isNotEmpty).join(' · ')),
            trailing: Text(when(e['ts']), style: const TextStyle(fontSize: 11, color: Colors.white38)),
          ),
        const SizedBox(height: 24),
      ]),
    );
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/ui/screens.dart)"
cat > lib/ui/screens.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../security/security_shield.dart';
import '../services/download_manager.dart';
import '../services/download_utils.dart';
import '../services/gecko_api.dart';
import '../services/native_bridge.dart';
import '../services/settings_store.dart';
import 'vault_screens.dart';
Color kBar = const Color(0xFF111827);
Color kGreen = const Color(0xFF10B981);
Color kCard = const Color(0xFF1F2937);
class IntegrityBlockedScreen extends StatelessWidget {
  const IntegrityBlockedScreen({super.key, required this.report, required this.onExit});
  final IntegrityReport report;
  final VoidCallback onExit;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.gpp_bad, size: 56, color: Color(0xFFEF4444)),
            const SizedBox(height: 12),
            const Text('Integrity check failed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Strict integrity mode is on, so GhostLeaf will not run in this state:',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            for (final f in report.findings) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $f')),
            const Spacer(),
            FilledButton(onPressed: onExit, child: const Text('Exit')),
          ]),
        ),
      ),
    );
  }
}
class ReaderBlock {
  final String tag;
  final String text;
  const ReaderBlock(this.tag, this.text);
}
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.title, required this.blocks});
  final String title;
  final List<ReaderBlock> blocks;
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}
class _ReaderScreenState extends State<ReaderScreen> {
  double _scale = 1.0;
  TextStyle _style(String tag) {
    switch (tag) {
      case 'H1':
        return const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, height: 1.3);
      case 'H2':
        return const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.3);
      case 'H3':
      case 'H4':
        return const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.3);
      case 'PRE':
        return const TextStyle(fontSize: 13, fontFamily: 'monospace', height: 1.4);
      case 'BLOCKQUOTE':
        return const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.white70, height: 1.6);
      default:
        return const TextStyle(fontSize: 16, height: 1.6);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBar,
        title: const Text('Reader'),
        actions: [
          IconButton(
              icon: const Icon(Icons.text_decrease),
              onPressed: () => setState(() => _scale = (_scale - 0.1).clamp(0.7, 2.0))),
          IconButton(
              icon: const Icon(Icons.text_increase),
              onPressed: () => setState(() => _scale = (_scale + 0.1).clamp(0.7, 2.0))),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text(widget.title, style: const TextStyle(fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 12),
          for (final b in widget.blocks)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SelectableText(
                b.tag == 'LI' ? '•  ${b.text}' : b.text,
                textScaler: TextScaler.linear(_scale),
                style: _style(b.tag),
              ),
            ),
          const SizedBox(height: 12),
          const Text('Text-only view: no images, scripts or network requests.',
              style: TextStyle(fontSize: 11, color: Colors.white38)),
        ],
      ),
    );
  }
}
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key, required this.manager});
  final DownloadManager manager;
  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}
class _DownloadsScreenState extends State<DownloadsScreen> {
  List<VaultEntry> _entries = const [];
  bool _loading = true;
  int _doneSeen = 0;
  String _query = '';
  @override
  void initState() {
    super.initState();
    widget.manager.addListener(_onManager);
    _reload();
  }
  @override
  void dispose() {
    widget.manager.removeListener(_onManager);
    super.dispose();
  }
  void _onManager() {
    final done = widget.manager.tasks.where((t) => t.state == DownloadState.done).length;
    if (done != _doneSeen) {
      _doneSeen = done;
      _reload();
    }
  }
  Future<void> _reload() async {
    try {
      final list = await NativeBridge.vaultList();
      list.sort((a, b) => b.addedMs.compareTo(a.addedMs));
      if (!mounted) return;
      setState(() {
        _entries = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }
  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }
  Future<bool> _confirm(String title, String body, String ok) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
        ],
      ),
    );
    return r ?? false;
  }
  Future<void> _export(VaultEntry e) async {
    final risk = RiskAnalyzer.assess(e.name, e.mime);
    if (risk.level == RiskLevel.high) {
      final ok = await _confirm('Export risky file?', '${e.name}\n\n${risk.note}\n\nOnly export files you trust.', 'Export');
      if (!ok) return;
    }
    try {
      final where = await NativeBridge.vaultSaveToDevice(e.id);
      if (where.isNotEmpty) {
        final parts = where.split('\n');
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text('Saved to ${parts[0]} on your phone.'),
            action: parts.length >= 3
                ? SnackBarAction(
                    label: 'Open with',
                    onPressed: () async {
                      try {
                        await NativeBridge.openWith(parts[1], parts[2]);
                      } catch (_) {
                        _toast('No app could open this file.');
                      }
                    },
                  )
                : null,
          ));
        return;
      }
      final saved = await NativeBridge.vaultExport(e.id);
      _toast(saved ? 'Decrypted copy saved.' : 'Export cancelled.');
    } catch (_) {
      _toast('Export failed.');
    }
  }
  Future<void> _delete(VaultEntry e) async {
    if (!await _confirm('Delete from vault?', e.name, 'Delete')) return;
    await NativeBridge.vaultDelete(e.id);
    await _reload();
  }
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kBar,
          title: const Text('Downloads & Vault'),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'pause') widget.manager.pauseAll();
                if (v == 'resume') widget.manager.resumeAll();
                if (v == 'clear') unawaited(widget.manager.clearFinished());
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'pause', child: Text('Pause all')),
                PopupMenuItem(value: 'resume', child: Text('Resume all')),
                PopupMenuItem(value: 'clear', child: Text('Clear finished')),
              ],
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Transfers'), Tab(text: 'Encrypted vault')]),
        ),
        body: TabBarView(children: [_transfers(), _vault()]),
      ),
    );
  }
  Widget _transfers() {
    return ListenableBuilder(
      listenable: widget.manager,
      builder: (context, _) {
        final tasks = widget.manager.tasks;
        if (tasks.isEmpty) {
          return const Center(child: Text('No transfers yet.', style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: tasks.length,
          itemBuilder: (_, i) => _taskCard(tasks[i]),
        );
      },
    );
  }
  Widget _taskCard(DownloadTask t) {
    final m = widget.manager;
    String status;
    switch (t.state) {
      case DownloadState.queued:
        status = 'Queued';
        break;
      case DownloadState.running:
        status = '${formatBytes(t.received)} / ${t.total > 0 ? formatBytes(t.total) : '?'}'
            '  •  ${formatBytes(t.bytesPerSec)}/s  •  ETA ${formatEta(t.etaSeconds)}'
            '${t.connections > 1 ? '  •  ${t.connections} connections' : ''}';
        break;
      case DownloadState.paused:
        status = 'Paused at ${formatBytes(t.received)}';
        break;
      case DownloadState.finishing:
        status = 'Encrypting into vault…';
        break;
      case DownloadState.done:
        status = 'Sealed in vault  •  ${formatBytes(t.total)}';
        break;
      case DownloadState.failed:
        status = t.error ?? 'Failed';
        break;
      case DownloadState.canceled:
        status = 'Cancelled';
        break;
    }
    final risky = t.risk.level != RiskLevel.low && t.risk.note.isNotEmpty;
    return Card(
      color: kCard,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.fileName, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(t.url.host, style: const TextStyle(fontSize: 11, color: Colors.white54)),
          const SizedBox(height: 8),
          if (t.state == DownloadState.running || t.state == DownloadState.paused)
            LinearProgressIndicator(value: t.total > 0 ? t.progress : null, color: kGreen),
          const SizedBox(height: 6),
          Text(status,
              style: TextStyle(fontSize: 12, color: t.state == DownloadState.failed ? const Color(0xFFF87171) : Colors.white70)),
          if (t.sha256 != null)
            SelectableText('SHA-256 ${t.sha256}', style: const TextStyle(fontSize: 10, color: Colors.white54)),
          if (risky)
            Text('⚠ ${t.risk.note}',
                style: TextStyle(fontSize: 12, color: t.risk.level == RiskLevel.high ? const Color(0xFFF87171) : Colors.orange)),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (t.state == DownloadState.running || t.state == DownloadState.queued)
              IconButton(tooltip: 'Pause', icon: const Icon(Icons.pause), onPressed: () => m.pause(t)),
            if (t.sessionToken == null && (t.state == DownloadState.paused || t.state == DownloadState.failed))
              IconButton(tooltip: 'Resume / retry', icon: const Icon(Icons.play_arrow), onPressed: () => m.resume(t)),
            if (t.state != DownloadState.done && t.state != DownloadState.canceled && t.state != DownloadState.finishing)
              IconButton(tooltip: 'Cancel', icon: const Icon(Icons.close), onPressed: () => m.cancel(t)),
            if (t.state == DownloadState.done || t.state == DownloadState.canceled || t.state == DownloadState.failed)
              IconButton(tooltip: 'Clear', icon: const Icon(Icons.delete_outline), onPressed: () => m.remove(t)),
          ]),
        ]),
      ),
    );
  }
  Widget _vault() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Downloads are sealed here with AES-256-GCM. The key never leaves the Android Keystore.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
        ),
      );
    }
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty ? _entries : _entries.where((e) => e.name.toLowerCase().contains(q)).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search vault', isDense: true),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      Expanded(child: _vaultList(shown)),
    ]);
  }
  Widget _vaultList(List<VaultEntry> shown) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: shown.length,
      itemBuilder: (_, i) {
        final e = shown[i];
        final kind = previewKindFor(e.name);
        return Card(
          color: kCard,
          child: ListTile(
            title: Text(e.name, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('${formatBytes(e.size)}  •  ${e.sha256.length >= 12 ? e.sha256.substring(0, 12) : e.sha256}…'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (kind != null)
                IconButton(
                  tooltip: 'Preview',
                  icon: const Icon(Icons.visibility_outlined),
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => VaultPreviewScreen(entry: e, kind: kind))),
                ),
              IconButton(tooltip: 'Export decrypted copy', icon: const Icon(Icons.save_alt), onPressed: () => _export(e)),
              IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: () => _delete(e)),
            ]),
          ),
        );
      },
    );
  }
}
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.settings, required this.identityId});
  final AppSettings settings;
  final String identityId;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _searx = TextEditingController(text: widget.settings.searxBase);
  late final TextEditingController _doh = TextEditingController(text: widget.settings.dohCustom);
  @override
  void dispose() {
    _searx.dispose();
    _doh.dispose();
    super.dispose();
  }
  Widget _dropdown<T>(String title, T value, Map<T, String> options, ValueChanged<T> onChanged, {String? subtitle}) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: DropdownButton<T>(
        value: value,
        underline: const SizedBox.shrink(),
        items: [for (final e in options.entries) DropdownMenuItem<T>(value: e.key, child: Text(e.value))],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
  Widget _header(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(t.toUpperCase(), style: TextStyle(fontSize: 12, color: kGreen, letterSpacing: 1)),
      );
  Future<void> _addFilterException() async {
    final controller = TextEditingController();
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Website exception'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(labelText: 'Domain', hintText: 'example.com', helperText: 'Applies to this domain and its subdomains.'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'allow'), child: const Text('Allow trackers')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'block'), child: const Text('Block trackers')),
        ],
      ),
    );
    final host = controller.text;
    controller.dispose();
    if (choice == null || !mounted) return;
    try {
      await widget.settings.addFilterException(widget.identityId, choice, host);
      await GeckoApi.refreshFilterConfig(widget.identityId);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
  Future<void> _removeFilterException(String action, String host) async {
    await widget.settings.removeFilterException(widget.identityId, action, host);
    await GeckoApi.refreshFilterConfig(widget.identityId);
  }
  Future<void> _setFilterCategory(String category, bool enabled) async {
    await widget.settings.setFilterCategory(widget.identityId, category, enabled);
    await GeckoApi.refreshFilterConfig(widget.identityId);
  }
  Future<void> _shareDiagnostics() async {
    try {
      await NativeBridge.shareText(await NativeBridge.readDiagnostics());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not share the diagnostic log: $e')));
    }
  }
  Future<void> _copyDiagnostics() async {
    try {
      final log = await NativeBridge.readDiagnostics();
      await Clipboard.setData(ClipboardData(text: log));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diagnostic log copied. Paste it into this chat.')),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not read diagnostic log: $e')),
      );
    }
  }
  Future<void> _setScreenshotProtection(bool enabled) async {
    final s = widget.settings;
    if (!enabled) {
      final authenticated = await GeckoApi.authenticate('Turn off screenshot protection');
      if (!authenticated || !mounted) return;
    }
    final previous = s.screenshotProtection;
    try {
      await NativeBridge.setScreenshotProtection(enabled);
      await s.setScreenshotProtection(enabled);
    } catch (e) {
      if (s.screenshotProtection != previous) await s.setScreenshotProtection(previous);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change screenshot protection: $e')),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => ListView(children: [
          _header('Identities'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Every identity has a separate Gecko storage context and cookie jar. Use a dedicated locked identity for banking. Lock, auto-lock, temporary lifetime and permissions are configured from the identity switcher.',
                style: TextStyle(fontSize: 12, color: Colors.white60)),
          ),
          _header('Secure DNS (applies after restarting the app)'),
          _dropdown<int>('DNS-over-HTTPS', s.dohMode, const {0: 'Off (system DNS)', 1: 'On, fall back to system', 2: 'On, never fall back'}, s.setDohMode),
          _dropdown<int>('Provider', s.dohProvider, const {0: 'Cloudflare', 1: 'Quad9', 2: 'Mullvad', 3: 'Custom'}, s.setDohProvider),
          if (s.dohProvider == 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _doh,
                decoration: const InputDecoration(labelText: 'DoH URL (https://…/dns-query)'),
                keyboardType: TextInputType.url,
                onSubmitted: s.setDohCustom,
                onEditingComplete: () => s.setDohCustom(_doh.text),
              ),
            ),
          _header('Search'),
          _dropdown<SearchEngine>('Search engine', s.searchEngine,
              {for (final e in SearchEngine.values) e: e.label}, s.setSearchEngine),
          SwitchListTile(
            title: const Text('Clear history and site data on exit'),
            subtitle: const Text('When you exit GhostLeaf from its menu, the current identity\'s history, cookies and cache are erased.'),
            value: s.clearOnExit,
            onChanged: s.setClearOnExit,
          ),
          SwitchListTile(
            title: const Text('Search suggestions'),
            subtitle: const Text('OFF by default. When on, what you type in the address bar is sent to your search engine to get suggestions. Not used with Tor. Matches from your own history always show.'),
            value: s.searchSuggestions,
            onChanged: s.setSearchSuggestions,
          ),
          ListTile(
            title: const Text('Homepage'),
            subtitle: Text(s.homepage.isEmpty ? 'GhostLeaf Home screen (default)' : s.homepage),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final ctl = TextEditingController(text: s.homepage);
              final res = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Homepage'),
                  content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TextField(controller: ctl, autofocus: true, keyboardType: TextInputType.url, decoration: const InputDecoration(hintText: 'https://example.com')),
                    const SizedBox(height: 8),
                    const Text('Opened when the app starts and when you tap Home. Leave empty for the GhostLeaf Home screen.', style: TextStyle(fontSize: 11, color: Colors.white54)),
                  ]),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, ''), child: const Text('Use default')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Save')),
                  ],
                ),
              );
              ctl.dispose();
              if (res == null) return;
              if (res.trim().isEmpty) {
                await s.setHomepage('');
              } else {
                final url = SecurityShield.normalizeUserInput(res, engine: s.searchEngine, searxBase: s.searxBase);
                if (url.startsWith('https://') && Uri.tryParse(url)?.host.isNotEmpty == true && !res.trim().contains(' ')) {
                  await s.setHomepage(url);
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a web address such as example.com')));
                }
              }
              if (mounted) setState(() {});
            },
          ),
          ListTile(
            title: const Text('Make GhostLeaf your default browser'),
            subtitle: const Text('Links from other apps will open here.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final r = await NativeBridge.defaultBrowser();
              if (!context.mounted) return;
              final msg = r == 'already' ? 'GhostLeaf is already your default browser' : r == 'failed' ? 'Could not open the default browser settings' : null;
              if (msg != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
            },
          ),
          _header('Home screen'),
          SwitchListTile(title: const Text('Show Library on Home'), subtitle: const Text('Shows Bookmarks, Downloads and History shortcuts.'), value: s.showLibrary, onChanged: s.setShowLibrary),
          SwitchListTile(title: const Text('Show Recently Visited on Home'), subtitle: const Text('Shows recent browsing history on the start page.'), value: s.showRecentlyVisited, onChanged: s.setShowRecentlyVisited),
          _header('Appearance'),
          _dropdown<String>('Theme', s.themeMode, const {'dark': 'Dark', 'light': 'Light', 'system': 'Follow system'}, s.setThemeMode),
          _dropdown<int>('Accent colour', s.accentColor, const {
            0: 'Mint', 1: 'Ocean blue', 2: 'Violet', 3: 'Rose',
            4: 'Amber', 5: 'Emerald', 6: 'Coral', 7: 'Indigo', 8: 'Teal',
          }, s.setAccentColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(spacing: 10, runSpacing: 8, children: [
              for (final entry in const <(int, Color)>[
                (0, Color(0xFF10B981)), (1, Color(0xFF3B82F6)), (2, Color(0xFF8B5CF6)),
                (3, Color(0xFFEC4899)), (4, Color(0xFFF59E0B)), (5, Color(0xFF34D399)),
                (6, Color(0xFFFB7185)), (7, Color(0xFF6366F1)), (8, Color(0xFF14B8A6)),
              ])
                InkWell(
                  onTap: () => s.setAccentColor(entry.$1),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: entry.$2, shape: BoxShape.circle,
                      border: Border.all(color: s.accentColor == entry.$1 ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 3),
                    ),
                    child: s.accentColor == entry.$1 ? const Icon(Icons.check, size: 17, color: Colors.white) : null,
                  ),
                ),
            ]),
          ),
          SwitchListTile(title: const Text('Hide bars while scrolling'), subtitle: const Text('Gives pages more room. The bars return when you scroll up.'), value: s.hideBarsOnScroll, onChanged: s.setHideBarsOnScroll),
          SwitchListTile(title: const Text('Address bar at the bottom'), subtitle: const Text('Easier to reach with one hand.'), value: s.addressAtBottom, onChanged: s.setAddressAtBottom),
          SwitchListTile(title: const Text('Compact layout'), subtitle: const Text('Reduces spacing on the Home screen.'), value: s.compactMode, onChanged: s.setCompactMode),
          _header('Accessibility — app'),
          _dropdown<int>('App text size', s.appFontScale, const {100: 'Normal', 115: 'Large', 130: 'Extra large', 150: 'Maximum'}, s.setAppFontScale,
            subtitle: 'Changes GhostLeaf menus, settings, labels and buttons.'),
          _dropdown<int>('App text colour', s.appTextColor, const {0: 'Theme default', 1: 'White', 2: 'Black', 3: 'Yellow'}, s.setAppTextColor),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).dividerColor)),
              child: Text('Accessibility preview — GhostLeaf menus and settings', style: TextStyle(fontSize: 16 * s.appFontScale / 100, fontWeight: FontWeight.w600,
                color: const [null, Colors.white, Colors.black, Colors.yellow][s.appTextColor])),
            ),
          ),
          _header('Accessibility — webpages'),
          _dropdown<int>('Webpage text size', s.webTextScale, const {100: 'Normal', 125: 'Large', 150: 'Extra large', 175: 'Very large', 200: 'Maximum'}, s.setWebTextScale,
            subtitle: 'Applies to text in supported webpage content.'),
          _dropdown<int>('Webpage text colour', s.webTextColor, const {0: 'Website default', 1: 'White', 2: 'Black', 3: 'Yellow', 4: 'Light blue'}, s.setWebTextColor),
          _dropdown<int>('Webpage background', s.webBackgroundColor, const {0: 'Website default', 1: 'Black', 2: 'White', 3: 'Dark grey', 4: 'Cream'}, s.setWebBackgroundColor),
          SwitchListTile(title: const Text('Dark mode for webpages'), subtitle: const Text('Darkens websites that have no dark theme. Photos and videos keep their colours. Applies when a page loads.'), value: s.webForceDark, onChanged: s.setWebForceDark),
          SwitchListTile(title: const Text('High contrast webpages'), subtitle: const Text('Improves text contrast and link visibility.'), value: s.webHighContrast, onChanged: s.setWebHighContrast),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset accessibility settings'),
              onPressed: () async {
                await s.resetAccessibility();
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Accessibility settings reset')));
              },
            ),
          ),
          _header('Startup'),
          SwitchListTile(
            title: const Text('Restore previous browsing session'),
            subtitle: const Text('OFF by default: GhostLeaf opens Home. Saved tabs remain in the Tabs screen and can be reopened manually.'),
            value: s.restoreSession,
            onChanged: s.setRestoreSession,
          ),
          if (s.searchEngine == SearchEngine.searxng)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searx,
                decoration: const InputDecoration(labelText: 'SearXNG instance (https://…)'),
                keyboardType: TextInputType.url,
                onSubmitted: s.setSearxBase,
                onEditingComplete: () => s.setSearxBase(_searx.text),
              ),
            ),
          _header('Network protection'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'GhostLeaf-owned rules are configured separately for each identity. Changes apply to its open tabs immediately. Local and private-network destinations remain blocked.',
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
          ),
          for (final entry in const <(String, String)>[
            ('advertising', 'Advertising'),
            ('analytics', 'Analytics'),
            ('social', 'Social widgets'),
            ('attribution', 'Attribution'),
            ('learned', 'Learn trackers as I browse'),
            ('adult', 'Adult and piracy-ad sites'),
          ])
            SwitchListTile(
              title: Text(entry.$2),
              subtitle: Text(switch (entry.$1) {
                'learned' => 'Blocks a third party once it has set cookies on 3 different sites. Only tracker names are saved, never the sites you visit. See them under Probe and rules in the menu.',
                'adult' => 'Refuse to open sites on GhostLeaf’s adult-site list. Off by default; the list is a starter list and not complete.',
                _ => 'Block this category of tracker hosts',
              }),
              value: s.filterCategories(widget.identityId)[entry.$1] ?? (entry.$1 != 'adult'),
              onChanged: (v) => _setFilterCategory(entry.$1, v),
            ),
          ListTile(
            title: const Text('Website exceptions'),
            subtitle: const Text('Allow exceptions override tracker categories. Block exceptions force tracker blocking for a domain and its subdomains.'),
            trailing: IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: _addFilterException),
          ),
          for (final action in const ['allow', 'block'])
            for (final host in s.filterExceptions(widget.identityId, action))
              ListTile(
                dense: true,
                leading: Icon(action == 'allow' ? Icons.check_circle_outline : Icons.block,
                    color: action == 'allow' ? kGreen : Colors.orange),
                title: Text(host),
                subtitle: Text(action == 'allow' ? 'Trackers allowed' : 'Trackers blocked'),
                trailing: IconButton(
                  tooltip: 'Remove exception',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeFilterException(action, host),
                ),
              ),
          _header('Diagnostics'),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('Copy diagnostic log'),
            subtitle: const Text('Copies recent browser lifecycle and crash events. Does not include webpage URLs or page content.'),
            trailing: const Icon(Icons.copy),
            onTap: _copyDiagnostics,
          ),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Share diagnostic log'),
            subtitle: const Text('Sends the same log through any app you choose. It includes where in the code an error happened, never addresses or page content.'),
            onTap: _shareDiagnostics,
          ),
          _header('Engine hardening (applies after restarting the app)'),
          ListTile(
            leading: Icon(Icons.layers_outlined, color: kGreen),
            title: Text('Site isolation (Gecko Fission)'),
            subtitle: Text('Enabled in the Gecko runtime configuration.'),
          ),
          ListTile(
            leading: Icon(Icons.block, color: kGreen),
            title: Text('GhostLeaf ad blocker'),
            subtitle: Text('GhostLeaf’s own rules: built-in host lists, third-party path rules and hand-written network and page-hiding rules for popular sites, including ads served from a site’s own domain. Categories and website exceptions are configured per identity above.'),
          ),
          ListTile(
            leading: Icon(Icons.article_outlined, color: kGreen),
            title: Text('Filter rules'),
            subtitle: Text('All blocking rules are GhostLeaf’s own. No third-party filter lists are used. When updates are set up, the app checks about twice a day for newer rules signed by the GhostLeaf project; anything that fails the signature check is ignored. You can check by hand under Probe and rules.'),
          ),
          ListTile(
            leading: Icon(Icons.extension, color: kGreen),
            title: Text('Third-party extensions'),
            subtitle: Text('Not supported. Only GhostLeaf’s own page-tools and ad-blocker extension is installed.'),
          ),
          ListTile(
            leading: Icon(Icons.gavel, color: kGreen),
            title: Text('Licences'),
            subtitle: Text('GhostLeaf terms and open-source notices (GeckoView, Flutter and packages).'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'GhostLeaf',
              applicationLegalese: 'Copyright (c) 2026 Vijay Kumar. All rights reserved. '
                  'GhostLeaf uses GeckoView, which is licensed under the Mozilla Public License 2.0 (source: https://github.com/mozilla-firefox/firefox). '
                  'Other open-source components are listed below with their own licences.',
            ),
          ),
          ListTile(
            leading: Icon(Icons.warning_amber_rounded, color: kGreen),
            title: Text('Local phishing heuristics'),
            subtitle: Text('Checks look-alike domains and suspicious URL patterns locally. This is not a cloud AI model.'),
          ),
          SwitchListTile(
            title: const Text('Maximum security'),
            subtitle: const Text('Strongest hardening: no JavaScript JIT, WebAssembly, WebGL, web fonts or DRM. Many sites slow down or break. Off by default. Applies after restarting the app.'),
            value: s.maximumSecurity,
            onChanged: s.setMaximumSecurity,
          ),
          SwitchListTile(
            title: const Text('Block WebRTC'),
            subtitle: const Text('Off by default: calls only share your public address, never your local network address. Turn on to disable calls and video chat completely.'),
            value: s.blockWebRtc,
            onChanged: s.setBlockWebRtc,
          ),
          SwitchListTile(
            title: const Text('Allow password managers (Android Autofill)'),
            subtitle: const Text('Lets your chosen autofill service, such as Bitwarden, fill sign-in forms. Applies after restarting the app.'),
            value: s.androidAutofill,
            onChanged: s.setAndroidAutofill,
          ),
          SwitchListTile(
            title: const Text('Allow video autoplay'),
            subtitle: const Text('Lets a video start by itself after you open it, as in Chrome. Turn off to require a tap on every video. Applies after restarting the app.'),
            value: s.allowAutoplay,
            onChanged: s.setAllowAutoplay,
          ),
          SwitchListTile(
            title: const Text('Strong fingerprint resistance'),
            subtitle: const Text('Uniform screen size, UTC timezone, fonts and timing. May break some sites. Standard anti-fingerprinting is always on.'),
            value: s.fingerprintProtection,
            onChanged: s.setFingerprintProtection,
          ),
          SwitchListTile(
            title: const Text('Hide cookie banners and ad slots'),
            subtitle: const Text('Page style rules for well-known consent pop-ups and ad containers'),
            value: s.cosmeticCleanup,
            onChanged: s.setCosmeticCleanup,
          ),
          SwitchListTile(
            title: const Text('Google Safe Browsing'),
            subtitle: const Text('Malware warnings, but sends hashed URL prefixes to Google'),
            value: s.safeBrowsing,
            onChanged: s.setSafeBrowsing,
          ),
          SwitchListTile(
            title: const Text('Domain Lock'),
            subtitle: const Text('Blocks scripted jumps to a different site. Normal sign-in and payment redirects after you tap a link still work, and you can approve a single destination.'),
            value: s.domainLockEnabled,
            onChanged: s.setDomainLockEnabled,
          ),
          SwitchListTile(
            title: const Text('Banking-only mode'),
            subtitle: const Text('Restricts navigation to a built-in allowlist of banks and payment providers. This applies to the whole browser until switched off.'),
            value: s.bankingOnlyMode,
            onChanged: s.setBankingOnlyMode,
          ),
          _header('Downloads'),
          ListTile(
            leading: Icon(Icons.all_inclusive, color: kGreen),
            title: Text('No fixed per-file size limit'),
            subtitle: Text('Downloads stop automatically before critically low device storage (256 MB reserve).'),
          ),
          _dropdown<int>('Parallel connections per file', s.segments,
              const {1: '1', 2: '2', 4: '4', 6: '6'}, s.setSegments),
          _header('Panic & integrity'),
          SwitchListTile(
            title: const Text('Panic also erases the vault'),
            subtitle: const Text('Irreversible: every encrypted download is destroyed'),
            value: s.panicWipesVault,
            onChanged: s.setPanicWipesVault,
          ),
          SwitchListTile(
            title: const Text('Route through Tor (needs Orbot)'),
            subtitle: const Text('Start Orbot first. Pages will not load without it. Restart GhostLeaf after changing. Not as anonymous as Tor Browser.'),
            value: s.useTor,
            onChanged: s.setUseTor,
          ),
          SwitchListTile(
            title: const Text('Block risky downloads'),
            subtitle: const Text('Refuses apps, programs and other files rated high risk'),
            value: s.blockRiskyDownloads,
            onChanged: s.setBlockRiskyDownloads,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.screenshot_monitor),
            title: const Text('Screenshot protection'),
            subtitle: const Text('Blocks screenshots, screen recording and app previews. Turning it off requires biometric or device authentication.'),
            value: s.screenshotProtection,
            onChanged: _setScreenshotProtection,
          ),
          SwitchListTile(
            title: const Text('App lock'),
            subtitle: const Text('Ask for biometrics or your screen lock when GhostLeaf opens'),
            value: s.appLock,
            onChanged: s.setAppLock,
          ),
          SwitchListTile(
            title: const Text('Strict integrity mode'),
            subtitle: const Text('Refuse to run if hooking, debugging or a re-signed APK is detected'),
            value: s.strictIntegrity,
            onChanged: s.setStrictIntegrity,
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({
    super.key,
    required this.stats,
    required this.settings,
    required this.integrity,
    required this.identity,
    required this.biometric,
  });
  final PrivacyStats stats;
  final AppSettings settings;
  final IntegrityReport integrity;
  final IdentityInfo? identity;
  final bool biometric;
  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}
class _PrivacyScreenState extends State<PrivacyScreen> {
  String _dns = '…';
  @override
  void initState() {
    super.initState();
    NativeBridge.privateDnsMode().then((m) {
      if (mounted) setState(() => _dns = m);
    });
  }
  Widget _stat(String label, int v) => ListTile(
        dense: true,
        title: Text(label),
        trailing: Text('$v', style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.bold, fontSize: 16)),
      );
  Widget _row(String label, String value, {bool good = true}) => ListTile(
        dense: true,
        title: Text(label),
        trailing: Text(value, style: TextStyle(color: good ? const Color(0xFF34D399) : Colors.orange)),
      );
  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final i = widget.integrity;
    final dnsGood = _dns == 'hostname' || _dns == 'opportunistic';
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: const Text('Privacy centre')),
      body: ListenableBuilder(
        listenable: widget.stats,
        builder: (context, _) => ListView(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('${widget.identity?.name ?? 'No identity'} — counters for this session only. Nothing here is saved or sent anywhere.',
                style: const TextStyle(color: Colors.white70)),
          ),
          _stat('Trackers and unsafe navigations blocked', widget.stats.blockedNavigations),
          _stat('Tracking links cleaned', widget.stats.linksCleaned),
          _stat('Downloads sealed in vault', widget.stats.downloadsSecured),
          _stat('Identities destroyed', widget.stats.wipes),
          const Divider(),
          _row('HTTPS-only', 'On'),
          _row('Third-party cookies', 'Blocked'),
          _row('Telemetry sent to GhostLeaf', '0 bytes'),
          _row('WebRTC', s.blockWebRtc ? 'Blocked' : 'Allowed', good: s.blockWebRtc),
          _row('Fingerprint protection', s.fingerprintProtection ? 'On' : 'Off', good: s.fingerprintProtection),
          _row('Identity isolation', 'Separate cookie jar per identity'),
          _row('Lock on this identity', (widget.identity?.hasLock ?? false) ? (widget.identity?.lockMethod ?? '') : 'None', good: widget.identity?.hasLock ?? false),
          _row('Secure DNS (DoH)', s.dohMode == 0 ? 'Off' : 'On', good: s.dohMode != 0),
          _row('Android Private DNS (DNS-over-TLS)', _dns, good: dnsGood),
          if (!dnsGood)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: NativeBridge.openNetworkSettings, child: const Text('Open network settings to enable Private DNS')),
              ),
            ),
          const Divider(),
          _row('App integrity', i.clean ? 'Clean' : 'Issues found', good: i.clean),
          if (i.certOk == null) _row('Release signature check', 'Not configured', good: false),
          for (final f in i.findings)
            Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 6), child: Text('• $f', style: const TextStyle(color: Colors.orange, fontSize: 12))),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
class SiteReport {
  final String host;
  final int score;
  final String grade;
  final int thirdParties;
  final int trackerHits;
  final int blockedByEngine;
  final int cookies;
  final List<String> notes;
  const SiteReport({
    required this.host,
    required this.score,
    required this.grade,
    required this.thirdParties,
    required this.trackerHits,
    required this.blockedByEngine,
    required this.cookies,
    required this.notes,
  });
  static String gradeFor(int score) {
    if (score >= 90) return 'A+';
    if (score >= 80) return 'A';
    if (score >= 65) return 'B';
    if (score >= 50) return 'C';
    return 'D';
  }
}
class SiteReportSheet extends StatelessWidget {
  const SiteReportSheet({super.key, required this.report});
  final SiteReport report;
  @override
  Widget build(BuildContext context) {
    final r = report;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12)),
            child: Text(r.grade, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF34D399))),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(r.host, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 16),
        Text('Score ${r.score}/100'),
        Text('Third-party hosts contacted: ${r.thirdParties}'),
        Text('Known tracker hosts that got through: ${r.trackerHits}'),
        Text('Cookies stored: ${r.cookies}'),
        Text('Blocked by the engine on this page: ${r.blockedByEngine}'),
        const Text('HTTPS: enforced'),
        for (final n in r.notes) Padding(padding: const EdgeInsets.only(top: 6), child: Text('⚠ $n', style: const TextStyle(color: Colors.orange))),
        const SizedBox(height: 8),
        const Text('Computed on-device from what this page loaded.', style: TextStyle(fontSize: 11, color: Colors.white38)),
      ]),
    );
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname lib/ui/vault_screens.dart)"
cat > lib/ui/vault_screens.dart <<'GHOSTLEAF_EOF'
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/download_utils.dart';
import '../services/gecko_api.dart';
import '../services/native_bridge.dart';
import '../services/secure_stores.dart';
import 'screens.dart';
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key, required this.identityId, required this.title});
  final String identityId;
  final String title;
  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}
class _BookmarksScreenState extends State<BookmarksScreen> {
  List<Map<Object?, Object?>>? _rows;
  String? _error;
  String _q = '';
  bool _searching = false;
  bool _hit(Map<Object?, Object?> b) {
    if (_q.isEmpty) return true;
    final q = _q.toLowerCase();
    return (b['title'] ?? '').toString().toLowerCase().contains(q) || (b['url'] ?? '').toString().toLowerCase().contains(q) || (b['folder'] ?? '').toString().toLowerCase().contains(q);
  }
  void _say(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }
  String _esc(String v) => v.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
  String _unesc(String v) => v.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&#39;', "'").replaceAll('&amp;', '&');
  Future<void> _exportBookmarks() async {
    final rows = _rows ?? const <Map<Object?, Object?>>[];
    if (rows.isEmpty) return _say('There are no bookmarks to export');
    final b = StringBuffer()
      ..writeln('<!DOCTYPE NETSCAPE-Bookmark-file-1>')
      ..writeln('<META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=UTF-8">')
      ..writeln('<TITLE>Bookmarks</TITLE>')
      ..writeln('<H1>Bookmarks</H1>')
      ..writeln('<DL><p>');
    void line(Map<Object?, Object?> r, String pad) {
      final url = (r['url'] ?? '').toString();
      final title = (r['title'] ?? '').toString();
      final secs = (((r['created'] as num?) ?? 0).toInt() ~/ 1000);
      b.writeln('$pad<DT><A HREF="${_esc(url)}" ADD_DATE="$secs">${_esc(title.isEmpty ? url : title)}</A>');
    }
    final folders = <String, List<Map<Object?, Object?>>>{};
    for (final r in rows) {
      final f = (r['folder'] ?? '').toString();
      if (f.isEmpty) {
        line(r, '    ');
      } else {
        folders.putIfAbsent(f, () => <Map<Object?, Object?>>[]).add(r);
      }
    }
    for (final e in folders.entries) {
      b.writeln('    <DT><H3>${_esc(e.key)}</H3>');
      b.writeln('    <DL><p>');
      for (final r in e.value) {
        line(r, '        ');
      }
      b.writeln('    </DL><p>');
    }
    b.writeln('</DL><p>');
    final ok = await NativeBridge.saveTextFile('ghostleaf-bookmarks.html', 'text/html', b.toString());
    _say(ok ? 'Bookmarks exported' : 'Export cancelled');
  }
  Future<void> _importBookmarks() async {
    final text = await NativeBridge.pickTextFile();
    if (text.isEmpty) return _say('No bookmarks were imported');
    final existing = <String>{for (final r in _rows ?? const <Map<Object?, Object?>>[]) (r['url'] ?? '').toString()};
    final re = RegExp(r'<H3[^>]*>(.*?)</H3>|<A\s[^>]*?HREF="([^"]+)"[^>]*>(.*?)</A>|</DL>', caseSensitive: false, dotAll: true);
    var added = 0;
    var folder = '';
    for (final m in re.allMatches(text)) {
      if (added >= 2000) break;
      final whole = (m.group(0) ?? '').toUpperCase();
      if (whole.startsWith('</DL')) {
        folder = '';
        continue;
      }
      if (whole.startsWith('<H3')) {
        folder = _unesc((m.group(1) ?? '').replaceAll(RegExp(r'<[^>]*>'), '')).trim();
        continue;
      }
      final url = _unesc(m.group(2) ?? '').trim();
      final u = Uri.tryParse(url);
      if (u == null || !(u.scheme == 'https' || u.scheme == 'http') || u.host.isEmpty || existing.contains(url)) continue;
      final title = _unesc((m.group(3) ?? '').replaceAll(RegExp(r'<[^>]*>'), '')).trim();
      try {
        await GeckoApi.addBookmark(widget.identityId, url, title, folder: folder);
        existing.add(url);
        added++;
      } catch (e) {
        _say(e.toString());
        break;
      }
    }
    await _load();
    _say(added == 0 ? 'No new bookmarks were found in that file' : 'Imported $added bookmarks');
  }
  Future<void> _moveBookmark(Map<Object?, Object?> b) async {
    final names = <String>{for (final r in _rows ?? const <Map<Object?, Object?>>[]) if ((r['folder'] ?? '').toString().isNotEmpty) (r['folder'] ?? '').toString()}.toList()..sort();
    final ctl = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Move to folder'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.bookmark_outline), title: const Text('No folder'), onTap: () => Navigator.pop(ctx, '\u0000')),
            for (final n in names) ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.folder_outlined, color: kGreen), title: Text(n), onTap: () => Navigator.pop(ctx, n)),
            TextField(controller: ctl, decoration: const InputDecoration(hintText: 'New folder name'), maxLength: 40),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Move')),
        ],
      ),
    );
    ctl.dispose();
    if (res == null) return;
    final folder = res == '\u0000' ? '' : res.trim();
    if (res != '\u0000' && folder.isEmpty) return;
    try {
      await GeckoApi.setBookmarkFolder(widget.identityId, ((b['id'] as num?) ?? 0).toInt(), folder);
    } catch (e) {
      _say(e.toString());
    }
    await _load();
  }
  @override
  void initState() {
    super.initState();
    _load();
  }
  Future<void> _load() async {
    try {
      final r = await GeckoApi.bookmarks(widget.identityId);
      if (mounted) setState(() => _rows = r);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }
  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: _searching
          ? TextField(autofocus: true, decoration: const InputDecoration(hintText: 'Search bookmarks', border: InputBorder.none), onChanged: (v) => setState(() => _q = v.trim()))
          : Text(widget.title), actions: [
        IconButton(
          tooltip: _searching ? 'Close search' : 'Search',
          icon: Icon(_searching ? Icons.close : Icons.search),
          onPressed: () => setState(() { _searching = !_searching; _q = ''; }),
        ),
        PopupMenuButton<String>(
          onSelected: (v) => unawaited(v == 'export' ? _exportBookmarks() : _importBookmarks()),
          itemBuilder: (_) => const [
            PopupMenuItem<String>(value: 'import', child: Text('Import from HTML file')),
            PopupMenuItem<String>(value: 'export', child: Text('Export to HTML file')),
          ],
        ),
      ]),
      body: _error != null
          ? Center(child: Text(_error!))
          : rows == null
              ? const Center(child: CircularProgressIndicator())
              : rows.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No bookmarks in this identity. Bookmarks are encrypted and never shared between identities.',
                            textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                      ),
                    )
                  : ListView(children: _sections(rows.where(_hit).toList())),
    );
  }
  List<Widget> _sections(List<Map<Object?, Object?>> rows) {
    Widget tile(Map<Object?, Object?> b) => ListTile(
          title: Text((b['title'] ?? '').toString().isEmpty ? (b['url'] ?? '').toString() : (b['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text((b['url'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => Navigator.pop(context, (b['url'] ?? '').toString()),
          trailing: PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'move') {
                await _moveBookmark(b);
              } else {
                try {
                  await GeckoApi.removeBookmark(widget.identityId, (b['id'] as num?)?.toInt() ?? 0);
                } catch (_) {}
                await _load();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(value: 'move', child: Text('Move to folder')),
              PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
            ],
          ),
        );
    final plain = <Map<Object?, Object?>>[];
    final folders = <String, List<Map<Object?, Object?>>>{};
    for (final b in rows) {
      final f = (b['folder'] ?? '').toString();
      if (f.isEmpty) {
        plain.add(b);
      } else {
        folders.putIfAbsent(f, () => <Map<Object?, Object?>>[]).add(b);
      }
    }
    final names = folders.keys.toList()..sort();
    return [
      for (final n in names)
        ExpansionTile(
          leading: Icon(Icons.folder_outlined, color: kGreen),
          title: Text('$n · ${folders[n]!.length}'),
          children: [for (final b in folders[n]!) tile(b)],
        ),
      for (final b in plain) tile(b),
    ];
  }
}
class ReadingListScreen extends StatefulWidget {
  const ReadingListScreen({super.key, required this.identityId, required this.title});
  final String identityId;
  final String title;
  @override
  State<ReadingListScreen> createState() => _ReadingListScreenState();
}
class _ReadingListScreenState extends State<ReadingListScreen> {
  List<Map<Object?, Object?>>? _rows;
  String? _error;
  Set<String> _offline = <String>{};
  Future<void> _open(String url, String title) async {
    final saved = _offline.contains(url) ? await OfflineArticles.load(widget.identityId, url) : null;
    if (saved == null || !mounted) {
      if (mounted) Navigator.pop(context, url);
      return;
    }
    final blocks = <ReaderBlock>[
      for (final b in (saved['b'] as List? ?? const []))
        if (b is List && b.length >= 2) ReaderBlock(b[0].toString(), b[1].toString()),
    ];
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReaderScreen(title: (saved['t'] ?? title).toString(), blocks: blocks)));
  }
  @override
  void initState() {
    super.initState();
    _load();
  }
  Future<void> _load() async {
    try {
      final rows = await GeckoApi.readingList(widget.identityId);
      final off = await OfflineArticles.urls(widget.identityId);
      if (mounted) setState(() { _rows = rows; _offline = off; _error = null; });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }
  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: Text(widget.title)),
      body: _error != null
          ? Center(child: Text(_error!))
          : rows == null
              ? const Center(child: CircularProgressIndicator())
              : rows.isEmpty
                  ? const Center(child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Your Reading List is empty. Save a webpage from More to read it later.',
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                    ))
                  : ListView(children: [
                      for (final item in rows)
                        ListTile(
                          leading: const Icon(Icons.article_outlined),
                          title: Text((item['title'] ?? '').toString().isEmpty
                            ? (item['url'] ?? '').toString()
                            : (item['title'] ?? '').toString(),
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text((_offline.contains((item['url'] ?? '').toString()) ? 'Readable offline · ' : '') + (item['url'] ?? '').toString(),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => unawaited(_open((item['url'] ?? '').toString(), (item['title'] ?? '').toString())),
                          onLongPress: () => Navigator.pop(context, (item['url'] ?? '').toString()),
                          trailing: IconButton(
                            tooltip: 'Remove from Reading List',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await OfflineArticles.remove(widget.identityId, (item['url'] ?? '').toString());
                              await GeckoApi.removeReadingItem(widget.identityId, (item['id'] as num?)?.toInt() ?? 0);
                              await _load();
                            },
                          ),
                        ),
                    ]),
    );
  }
}
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.identityId, required this.title});
  final String identityId;
  final String title;
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}
class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<Object?, Object?>>? _rows;
  String? _error;
  String _q = '';
  bool _searching = false;
  @override
  void initState() {
    super.initState();
    _load();
  }
  Future<void> _load() async {
    try {
      final r = await GeckoApi.history(widget.identityId);
      if (mounted) setState(() => _rows = r);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }
  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBar,
        title: _searching
            ? TextField(autofocus: true, decoration: const InputDecoration(hintText: 'Search history', border: InputBorder.none), onChanged: (v) => setState(() => _q = v.trim().toLowerCase()))
            : Text(widget.title),
        actions: [
          IconButton(
            tooltip: _searching ? 'Close search' : 'Search',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() { _searching = !_searching; _q = ''; }),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear history',
            onPressed: () async {
              try {
                await GeckoApi.clearHistory(widget.identityId);
              } catch (_) {}
              await _load();
            },
          ),
        ],
      ),
      body: _error != null
          ? Center(child: Text(_error!))
          : rows == null
              ? const Center(child: CircularProgressIndicator())
              : rows.isEmpty
                  ? const Center(child: Text('No history.', style: TextStyle(color: Colors.white54)))
                  : ListView(children: [
                      for (final h in rows.where((x) => _q.isEmpty || (x['title'] ?? '').toString().toLowerCase().contains(_q) || (x['url'] ?? '').toString().toLowerCase().contains(_q)))
                        ListTile(
                          dense: true,
                          title: Text((h['title'] ?? '').toString().isEmpty ? (h['url'] ?? '').toString() : (h['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text((h['url'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => Navigator.pop(context, (h['url'] ?? '').toString()),
                        ),
                    ]),
    );
  }
}
class PasswordsScreen extends StatefulWidget {
  const PasswordsScreen({super.key, required this.store, required this.currentHost});
  final PasswordStore store;
  final String currentHost;
  @override
  State<PasswordsScreen> createState() => _PasswordsScreenState();
}
class _PasswordsScreenState extends State<PasswordsScreen> {
  Timer? _clipTimer;
  @override
  void initState() {
    super.initState();
    unawaited(widget.store.ensureLoaded().catchError((Object _) {
      if (mounted) _toast('Saved passwords could not be read. Nothing was changed.');
    }));
  }
  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }
  Future<void> _copy(String value, String what) async {
    try {
      await NativeBridge.copySensitive(value, seconds: 30);
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: value));
      _clipTimer?.cancel();
      _clipTimer = Timer(const Duration(seconds: 30), () {
        unawaited(Clipboard.setData(const ClipboardData(text: '')));
      });
    }
    _toast('$what copied. Clipboard clears in 30 seconds.');
  }
  Future<void> _edit(PasswordEntry? existing) async {
    final site = TextEditingController(text: existing?.site ?? widget.currentHost);
    final user = TextEditingController(text: existing?.user ?? '');
    final pass = TextEditingController(text: existing?.password ?? '');
    final note = TextEditingController(text: existing?.note ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(existing == null ? 'Add login' : 'Edit login'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: site, decoration: const InputDecoration(labelText: 'Website')),
            TextField(controller: user, decoration: const InputDecoration(labelText: 'Username / email')),
            TextField(
              controller: pass,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  tooltip: 'Generate',
                  icon: const Icon(Icons.casino_outlined),
                  onPressed: () => pass.text = generatePassword(),
                ),
              ),
            ),
            TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
        ],
      ),
    );
    final entry = PasswordEntry(
      id: existing?.id ?? PasswordStore.newId(),
      site: site.text.trim(),
      user: user.text.trim(),
      password: pass.text,
      note: note.text.trim(),
    );
    site.dispose();
    user.dispose();
    pass.dispose();
    note.dispose();
    if (ok == true && entry.site.isNotEmpty && entry.password.isNotEmpty) {
      await widget.store.upsert(entry);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: const Text('Passwords')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kGreen,
        onPressed: () => _edit(null),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final items = widget.store.items;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                    'Logins are sealed with AES-256-GCM (key in the Android Keystore). '
                    'There is no autofill: copy a value, paste it, and the clipboard is cleared after 30 seconds.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54)),
              ),
            );
          }
          return ListView(padding: const EdgeInsets.only(bottom: 88), children: [
            for (final e in items)
              ListTile(
                title: Text(e.site),
                subtitle: Text(e.user.isEmpty ? '(no username)' : e.user),
                onTap: () => _edit(e),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: 'Copy username', icon: const Icon(Icons.person_outline), onPressed: () => _copy(e.user, 'Username')),
                  IconButton(tooltip: 'Copy password', icon: const Icon(Icons.key), onPressed: () => _copy(e.password, 'Password')),
                  IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: () => widget.store.remove(e)),
                ]),
              ),
          ]);
        },
      ),
    );
  }
}
enum PreviewKind { image, text }
PreviewKind? previewKindFor(String name) {
  switch (RiskAnalyzer.extensionOf(name)) {
    case 'png':
    case 'jpg':
    case 'jpeg':
    case 'gif':
    case 'webp':
    case 'bmp':
      return PreviewKind.image;
    case 'txt':
    case 'md':
    case 'csv':
    case 'json':
    case 'log':
      return PreviewKind.text;
    default:
      return null;
  }
}
class VaultPreviewScreen extends StatefulWidget {
  const VaultPreviewScreen({super.key, required this.entry, required this.kind});
  final VaultEntry entry;
  final PreviewKind kind;
  @override
  State<VaultPreviewScreen> createState() => _VaultPreviewScreenState();
}
class _VaultPreviewScreenState extends State<VaultPreviewScreen> {
  Uint8List? _bytes;
  String? _error;
  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }
  Future<void> _load() async {
    final limit = widget.kind == PreviewKind.image ? 12 * 1024 * 1024 : 512 * 1024;
    try {
      final b = await NativeBridge.vaultRead(widget.entry.id, limit);
      if (mounted) setState(() => _bytes = b);
    } catch (_) {
      if (mounted) setState(() => _error = 'Too large to preview here. Use Export instead.');
    }
  }
  @override
  void dispose() {
    _bytes = null;
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final b = _bytes;
    Widget body;
    if (_error != null) {
      body = Center(child: Text(_error!, style: const TextStyle(color: Colors.white70)));
    } else if (b == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (widget.kind == PreviewKind.image) {
      body = InteractiveViewer(
        child: Center(
          child: Image.memory(b, errorBuilder: (_, __, ___) => const Text('This image could not be decoded.')),
        ),
      );
    } else {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SelectableText(utf8.decode(b, allowMalformed: true), style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
      );
    }
    return Scaffold(
      appBar: AppBar(backgroundColor: kBar, title: Text(widget.entry.name, overflow: TextOverflow.ellipsis)),
      body: body,
    );
  }
}
GHOSTLEAF_EOF
mkdir -p "$(dirname pubspec.yaml)"
cat > pubspec.yaml <<'GHOSTLEAF_EOF'
name: ghostleaf
description: Hardened, privacy-first Android browser with isolated identities (Gecko engine), tracker blocking, encrypted download vault and panic wipe.
publish_to: 'none'
version: 2.1.0+2
environment:
  sdk: '>=3.4.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.3.2
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
flutter:
  uses-material-design: true
GHOSTLEAF_EOF
mkdir -p "$(dirname test/identity_test.dart)"
cat > test/identity_test.dart <<'GHOSTLEAF_EOF'
import 'package:flutter_test/flutter_test.dart';
import 'package:ghostleaf/services/gecko_api.dart';
void main() {
  group('IdentityInfo', () {
    test('parses a native identity map and applies safe defaults', () {
      final i = IdentityInfo.fromMap(<Object?, Object?>{'id': 'a1', 'name': 'Work', 'temporary': false, 'color': 0x3B82F6, 'isLocked': true, 'lockMethod': 'pin'});
      expect(i.name, 'Work');
      expect(i.hasLock, isTrue);
      expect(i.isLocked, isTrue);
      expect(i.keepHistory, isTrue);
      expect(i.tint.toARGB32(), 0xFF3B82F6);
    });
    test('no lock method means no lock', () {
      final i = IdentityInfo.fromMap(<Object?, Object?>{'id': 'b', 'name': 'x'});
      expect(i.hasLock, isFalse);
      expect(i.closePolicy, 'manual');
    });
  });
  group('TabInfo', () {
    test('label falls back to the host, then to a placeholder', () {
      expect(TabInfo.fromMap(<Object?, Object?>{'id': '1', 'url': 'https://example.com/a'}).label, 'example.com');
      expect(TabInfo.fromMap(<Object?, Object?>{'id': '2', 'title': 'Hello'}).label, 'Hello');
      expect(TabInfo.fromMap(<Object?, Object?>{'id': '3'}).label, 'New tab');
    });
  });
  test('NativeFailure prints its message, or the code when there is none', () {
    expect(const NativeFailure('LOCKED', 'This identity is locked').toString(), 'This identity is locked');
    expect(const NativeFailure('LOCKED', '').toString(), 'LOCKED');
  });
}
GHOSTLEAF_EOF
mkdir -p "$(dirname test/home_navigation_test.dart)"
cat > test/home_navigation_test.dart <<'GHOSTLEAF_EOF'
import 'package:flutter_test/flutter_test.dart';
import 'package:ghostleaf/services/identity_controller.dart';
void main() {
  test('keeps the currently selected tab when one is active', () {
    expect(homeNavigationTabId(selectedTabId: 'tab-2', startupTabId: 'tab-1', tabIds: ['tab-1', 'tab-2']), 'tab-2');
  });
  test('reuses the startup tab when Home is shown with session restore disabled', () {
    expect(homeNavigationTabId(selectedTabId: null, startupTabId: 'tab-1', tabIds: ['tab-1']), 'tab-1');
  });
  test('does not reuse a stale startup tab that no longer exists', () {
    expect(homeNavigationTabId(selectedTabId: null, startupTabId: 'old-tab', tabIds: ['new-tab']), isNull);
  });
  test('returns no tab when there are no existing tabs', () {
    expect(homeNavigationTabId(selectedTabId: null, startupTabId: null, tabIds: const []), isNull);
  });
}
GHOSTLEAF_EOF
mkdir -p "$(dirname test/security_shield_test.dart)"
cat > test/security_shield_test.dart <<'GHOSTLEAF_EOF'
import 'package:flutter_test/flutter_test.dart';
import 'package:ghostleaf/security/security_shield.dart';
void main() {
  group('isPrivateOrLocalHost', () {
    for (final h in [
      '127.0.0.1', '127.1', '2130706433', '0x7f.0.0.1', '0177.0.0.1', '10.1.2.3', '172.20.0.1',
      '192.168.1.1', '169.254.169.254', '100.64.0.1', '0.0.0.0', 'localhost', 'localhost.', 'a.localhost',
      'printer.local', 'router', '::1', '::ffff:127.0.0.1', 'fc00::1', 'fe80::1', '',
    ]) {
      test('blocks $h', () => expect(SecurityShield.isPrivateOrLocalHost(h), isTrue));
    }
    for (final h in ['duckduckgo.com', '8.8.8.8', '172.32.0.1', 'example.co.uk', '2606:4700::1111']) {
      test('allows $h', () => expect(SecurityShield.isPrivateOrLocalHost(h), isFalse));
    }
  });
  test('tracker matching is suffix-aware, not substring', () {
    expect(SecurityShield.isTrackerOrAdHost('stats.doubleclick.net'), isTrue);
    expect(SecurityShield.isTrackerOrAdHost('notdoubleclick.net'), isFalse);
    expect(SecurityShield.isTrackerOrAdHost('adjust.com'), isFalse);
    expect(SecurityShield.isTrackerOrAdHost('connect.facebook.net'), isTrue);
  });
  test('rule registry has stable, disjoint categories', () {
    expect(kTrackerRuleCategories.keys.toSet(),
        {'advertising', 'analytics', 'social', 'attribution'});
    final all = kTrackerRuleCategories.values.expand((v) => v).toList();
    expect(all.length, all.toSet().length);
    expect(all.toSet(), kTrackerDomains.toSet());
    expect(kTrackerRuleCategories['advertising'], contains('doubleclick.net'));
    expect(kTrackerRuleCategories['analytics'], contains('google-analytics.com'));
    expect(kTrackerRuleCategories['social'], contains('facebook.net'));
    expect(kTrackerRuleCategories['attribution'], contains('appsflyer.com'));
  });
  test('baseDomain handles multi-label suffixes', () {
    expect(SecurityShield.baseDomain('www.bbc.co.uk'), 'bbc.co.uk');
    expect(SecurityShield.baseDomain('a.b.example.com'), 'example.com');
    expect(SecurityShield.baseDomain('evil.co.uk'), isNot(SecurityShield.baseDomain('bbc.co.uk')));
  });
  group('evaluateNavigation', () {
    NavigationDecision eval(String u, {String? lock = 'example.com', bool gesture = false}) =>
        SecurityShield.evaluateNavigation(
            targetUri: Uri.parse(u), lockedBaseDomain: lock, domainLockEnabled: true, hasUserGesture: gesture);
    test('blocks http, javascript, file, intent', () {
      for (final u in ['http://example.com', 'javascript:alert(1)', 'file:///etc/passwd', 'intent://x#Intent;end']) {
        expect(eval(u).allow, isFalse, reason: u);
      }
    });
    test('blocks credentials in URL', () => expect(eval('https://example.com@evil.com/').allow, isFalse));
    test('lock blocks automatic cross-site redirect only', () {
      expect(eval('https://other.org/').allow, isFalse);
      expect(eval('https://other.org/', gesture: true).allow, isTrue);
      expect(eval('https://sub.example.com/').allow, isTrue);
    });
    test('QR redirect from qrfy.io to youtu.be requires explicit approval', () {
      expect(eval('https://youtu.be/P_58qzW25Ww', lock: 'qrfy.io').allow, isFalse);
      expect(eval('https://youtu.be/P_58qzW25Ww', lock: 'qrfy.io', gesture: true).allow, isTrue);
    });
  });
  group('normalizeUserInput', () {
    test('upgrades http, case-insensitively', () {
      expect(SecurityShield.normalizeUserInput('http://example.com'), 'https://example.com');
      expect(SecurityShield.normalizeUserInput('HTTP://Example.com/a'), 'https://Example.com/a');
    });
    test('domains vs searches', () {
      expect(SecurityShield.normalizeUserInput('example.com/x?y=1'), 'https://example.com/x?y=1');
      expect(SecurityShield.normalizeUserInput('node.js tutorial'), startsWith('https://duckduckgo.com/?q='));
      expect(SecurityShield.normalizeUserInput('e.g.'), startsWith('https://duckduckgo.com/?q='));
      expect(SecurityShield.normalizeUserInput('javascript:alert(document.domain)'), startsWith('https://duckduckgo.com/?q='));
    });
    test('empty goes home', () => expect(SecurityShield.normalizeUserInput('  '), SecurityShield.homeUrl));
    test('other engines', () {
      expect(SecurityShield.normalizeUserInput('hello world', engine: SearchEngine.brave),
          startsWith('https://search.brave.com/search?q='));
      expect(SecurityShield.normalizeUserInput('hi', engine: SearchEngine.startpage),
          startsWith('https://www.startpage.com/sp/search?query='));
      expect(SecurityShield.normalizeUserInput('hi', engine: SearchEngine.searxng, searxBase: 'searx.example.org'),
          'https://searx.example.org/search?q=hi');
      expect(SecurityShield.normalizeUserInput('hi', engine: SearchEngine.searxng), startsWith('https://duckduckgo.com/'));
    });
    test('searx base must be public https', () {
      expect(SecurityShield.parseSearxBase('http://x.example.org'), isNull);
      expect(SecurityShield.parseSearxBase('192.168.1.5'), isNull);
      expect(SecurityShield.parseSearxBase(''), isNull);
    });
  });
  group('stripTrackingParams', () {
    String clean(String u) => SecurityShield.stripTrackingParams(Uri.parse(u)).toString();
    test('removes only tracking parameters', () {
      expect(clean('https://amazon.com/item?utm_source=facebook'), 'https://amazon.com/item');
      expect(clean('https://a.com/x?id=3&utm_medium=x&fbclid=1#f'), 'https://a.com/x?id=3#f');
      expect(clean('https://a.com/?GCLID=1&q=a%20b'), 'https://a.com/?q=a%20b');
    });
    test('leaves clean URLs untouched', () {
      final u = Uri.parse('https://a.com/?q=1&page=2');
      expect(identical(SecurityShield.stripTrackingParams(u), u), isTrue);
    });
  });
}
GHOSTLEAF_EOF
mkdir -p "$(dirname test/services_test.dart)"
cat > test/services_test.dart <<'GHOSTLEAF_EOF'
import 'package:flutter_test/flutter_test.dart';
import 'package:ghostleaf/security/threat_heuristics.dart';
import 'package:ghostleaf/services/download_utils.dart';
void main() {
  group('FileNamer', () {
    test('RFC 5987 filename*', () {
      final n = FileNamer.fromHeaders(
          url: Uri.parse('https://x.com/d'), contentDisposition: "attachment; filename*=UTF-8''na%C3%AFve%20file.txt");
      expect(n, 'naïve file.txt');
    });
    test('quoted filename', () {
      expect(FileNamer.fromHeaders(url: Uri.parse('https://x.com/d'), contentDisposition: 'attachment; filename="a b.pdf"'),
          'a b.pdf');
    });
    test('falls back to URL path and MIME', () {
      expect(FileNamer.fromHeaders(url: Uri.parse('https://x.com/files/report%20final.pdf?x=1')), 'report final.pdf');
      expect(FileNamer.fromHeaders(url: Uri.parse('https://x.com/download'), mime: 'application/pdf; charset=binary'),
          'download.pdf');
    });
    test('sanitize blocks path tricks and bidi overrides', () {
      final s = FileNamer.sanitize('../../etc/passwd');
      expect(s.contains('/'), isFalse);
      expect(s.startsWith('.'), isFalse);
      expect(FileNamer.sanitize('photo${String.fromCharCode(0x202E)}gpj.exe'), 'photogpj.exe');
      expect(FileNamer.sanitize('   '), 'download');
    });
    test('long names keep their extension', () {
      final s = FileNamer.sanitize('${'a' * 300}.pdf');
      expect(s.length, 120);
      expect(s.endsWith('.pdf'), isTrue);
    });
  });
  group('RiskAnalyzer', () {
    test('by extension', () {
      expect(RiskAnalyzer.assess('setup.apk', null).level, RiskLevel.high);
      expect(RiskAnalyzer.assess('photo.jpg', null).level, RiskLevel.low);
      expect(RiskAnalyzer.assess('a.zip', null).level, RiskLevel.medium);
      expect(RiskAnalyzer.assess('invoice.pdf.exe', null).level, RiskLevel.high);
    });
    test('by content', () {
      expect(RiskAnalyzer.assess('photo.jpg', null, head: [0x4D, 0x5A, 0, 0]).level, RiskLevel.high);
      expect(RiskAnalyzer.assess('notes.txt', null, head: [0x68, 0x65, 0x6C, 0x6C]).level, RiskLevel.low);
    });
  });
  test('formatBytes', () {
    expect(formatBytes(0), '0 B');
    expect(formatBytes(1536), '1.5 KB');
    expect(formatBytes(5 * 1024 * 1024), '5.0 MB');
  });
  group('ThreatHeuristics', () {
    for (final h in ['paypa1.com', 'secure-paypal-login.xyz', 'paypal.com.evil.xyz', 'xn--pypal-4ve.com', 'amazon.zip']) {
      test('flags $h', () => expect(ThreatHeuristics.assess(h).suspicious, isTrue));
    }
    for (final h in [
      'duckduckgo.com', 'github.com', 'accounts.google.com', 'bbc.co.uk', 'en.wikipedia.org', 'amazon.in',
      'mail.yahoo.com', 'example.com', '8.8.8.8',
    ]) {
      test('allows $h', () => expect(ThreatHeuristics.assess(h).suspicious, isFalse));
    }
    test('banking hosts', () {
      expect(ThreatHeuristics.isBankingHost('netbanking.hdfcbank.com'), isTrue);
      expect(ThreatHeuristics.isBankingHost('example.com'), isFalse);
    });
  });
}
GHOSTLEAF_EOF
cat > android/app/proguard-rules.pro <<'GHOSTLEAF_EOF'
# GhostLeaf release keep rules
-keep class org.mozilla.geckoview.** { *; }
-keep class org.mozilla.gecko.** { *; }
-keep class org.mozilla.thirdparty.** { *; }
-keepclassmembers class * { @org.mozilla.gecko.annotation.WrapForJNI *; }
-keep class io.flutter.** { *; }
-keep class com.ghostleaf.ghostleaf.MainActivity { *; }
-keep class com.google.zxing.** { *; }
-keep class androidx.camera.** { *; }
-dontwarn org.mozilla.**
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
GHOSTLEAF_EOF
cat >> android/build.gradle.kts <<'GHOSTLEAF_EOF'
allprojects {
    repositories {
        maven { url = uri("https://maven.mozilla.org/maven2/") }
    }
}
GHOSTLEAF_EOF
cat >> android/app/build.gradle.kts <<'GHOSTLEAF_EOF'
android {
    compileSdk {
        version = release(37) { minorApiLevel = 2 }
    }
    defaultConfig {
        minSdk = 26
    }
    packaging {
        jniLibs { useLegacyPackaging = true }
    }
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}
dependencies {
    implementation("org.mozilla.geckoview:geckoview-omni:162.+")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("androidx.biometric:biometric:1.1.0")
    implementation("androidx.fragment:fragment:1.8.5")
    implementation("androidx.camera:camera-camera2:1.3.4")
    implementation("androidx.camera:camera-lifecycle:1.3.4")
    implementation("androidx.camera:camera-view:1.3.4")
    implementation("com.google.zxing:core:3.5.3")
    testImplementation("junit:junit:4.13.2")
}
GHOSTLEAF_EOF
mkdir -p android/app/src/test/java/com/ghostleaf/ghostleaf
cat > android/app/src/test/java/com/ghostleaf/ghostleaf/NetworkAddressPolicyTest.kt <<'GHOSTLEAF_EOF'
package com.ghostleaf.ghostleaf
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
class NetworkAddressPolicyTest {
    @Test fun blocksPrivateAndLoopbackIpv4() {
        listOf("127.0.0.1", "10.1.2.3", "192.168.1.1", "172.16.0.1", "169.254.1.2",
            "100.64.0.1", "0.0.0.0", "224.0.0.1").forEach {
            assertTrue("$it must be blocked", GhostleafNetworkPolicy.isPrivateHost(it))
        }
    }
    @Test fun blocksLegacyIpv4Representations() {
        listOf("127.1", "2130706433", "0x7f000001", "0177.0.0.1").forEach {
            assertTrue("$it must be blocked", GhostleafNetworkPolicy.isPrivateHost(it))
        }
    }
    @Test fun blocksLocalNamesAndPrivateIpv6() {
        listOf("localhost", "printer.local", "router.lan", "::1", "fc00::1", "fe80::1").forEach {
            assertTrue("$it must be blocked", GhostleafNetworkPolicy.isPrivateHost(it))
        }
    }
    @Test fun permitsOrdinaryPublicHostsAndAddresses() {
        listOf("example.com", "8.8.8.8", "1.1.1.1", "2606:4700:4700::1111").forEach {
            assertFalse("$it should be allowed by the private-host check", GhostleafNetworkPolicy.isPrivateHost(it))
        }
    }
    @Test fun detectsHighConfidenceBrandLookalikes() {
        assertTrue(GhostleafNetworkPolicy.phishingReasons("paypa1-login.xyz").isNotEmpty())
        assertTrue(GhostleafNetworkPolicy.phishingReasons("amazon.zip").isNotEmpty())
        assertTrue(GhostleafNetworkPolicy.phishingReasons("xn--pypal-4ve.com").isNotEmpty())
        assertTrue(GhostleafNetworkPolicy.phishingReasons("example.com").isEmpty())
    }
}
GHOSTLEAF_EOF

# end of generate-source.sh

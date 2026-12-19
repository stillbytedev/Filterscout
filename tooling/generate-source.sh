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
    <application
        android:label="GhostLeaf"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:allowBackup="false"
        android:dataExtractionRules="@xml/data_extraction_rules"
        android:networkSecurityConfig="@xml/network_security_config"
        android:usesCleartextTraffic="false"
        android:enableOnBackInvokedCallback="true">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTask"
            android:taskAffinity=""
            android:excludeFromRecents="false"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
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
    '[id^="taboola-"]', '.OUTBRAIN', '[id^="outbrain"]'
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
      if (player.classList.contains('ad-showing')) {
        if (!mutedByUs) { prevMuted = video.muted; video.muted = true; mutedByUs = true; }
        if (isFinite(video.duration) && video.duration > 0 && video.currentTime < video.duration - 0.1) video.currentTime = video.duration;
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
      if (scale === 100 && !color && !bg && !high) return;
      var factor = scale / 100;
      var textTargets = 'body :is(p,li,td,th,blockquote,figcaption,h1,h2,h3,h4,h5,h6,dd,dt)';
      var css = 'html{font-size:' + scale + '% !important;}';
      css += textTargets + '{font-size:calc(1em * ' + factor + ') !important;';
      css += '}';
      if (color) css += 'body,body *{color:' + color + ' !important;}';
      if (bg) css += 'html,body{background-color:' + bg + ' !important;}';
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
cat > tooling/compile_filters.py <<'GHOSTLEAF_EOF'
#!/usr/bin/env python3
"""Compiles Adblock Plus style filter lists (EasyList, EasyPrivacy) into GhostLeaf's compact filters.json.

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
||youtube.com/api/stats/atr$image,xmlhttprequest,ping
||youtube.com/ptracking$image,xmlhttprequest,ping
||youtube.com/get_midroll_info$xmlhttprequest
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
mkdir -p "$(dirname android/app/src/main/assets/ghostleaf/manifest.json)"
cat > android/app/src/main/assets/ghostleaf/manifest.json <<'GHOSTLEAF_EOF'
{
  "manifest_version": 2,
  "name": "GhostLeaf page tools",
  "version": "2.0",
  "description": "Built-in privacy and page tools. No third-party add-ons or remote code.",
  "browser_specific_settings": { "gecko": { "id": "ghostleaf@ghostleaf.app" } },
  "permissions": ["nativeMessaging", "nativeMessagingFromContent", "geckoViewAddons", "webRequest", "webRequestBlocking", "<all_urls>"],
  "background": {"scripts": ["blocked_hosts.js", "filters_data.js", "background.js"]},
  "content_scripts": [
    {
      "matches": ["https://*/*"],
      "js": ["content.js"],
      "run_at": "document_start",
      "all_frames": false
    }
  ]
}
GHOSTLEAF_EOF
cat > android/app/src/main/assets/ghostleaf/background.js <<'GHOSTLEAF_EOF'
'use strict';
const ruleCategories = GHOSTLEAF_RULES_BY_CATEGORY || {};
const categoryNames = ['advertising', 'analytics', 'social', 'attribution'];
const tabConfigs = new Map();
function normalizeHost(value) {
  const host = String(value || '').trim().toLowerCase().replace(/\.$/, '');
  if (host.length > 253 || !/^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)(?:\.(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?))+$/.test(host)) return '';
  return host;
}
function normalizeTabConfig(input) {
  const cfg = input && typeof input === 'object' ? input : {};
  const categories = cfg.categories && typeof cfg.categories === 'object' ? cfg.categories : {};
  return {
    categories: Object.assign(Object.fromEntries(categoryNames.map((key) => [key, categories[key] !== false])), { adult: categories.adult === true }),
    allow: Array.isArray(cfg.allow) ? cfg.allow.map(normalizeHost).filter(Boolean) : [],
    block: Array.isArray(cfg.block) ? cfg.block.map(normalizeHost).filter(Boolean) : []
  };
}
browser.runtime.onMessage.addListener((message, sender) => {
  if (!message || !sender || !sender.tab || !Number.isInteger(sender.tab.id)) return undefined;
  if (message.cmd === 'ghostleaf-tab-config') {
    tabConfigs.set(sender.tab.id, normalizeTabConfig(message.config));
    return Promise.resolve({ ok: true });
  }
  if (message.cmd === 'ghostleaf-stats') return Promise.resolve(statsFor(sender.tab.id));
  if (message.cmd === 'ghostleaf-cosmetic') {
    let pageHost = '';
    try { pageHost = new URL(sender.url || (sender.tab && sender.tab.url) || '').hostname.toLowerCase().replace(/\.$/, ''); } catch (_) { pageHost = ''; }
    return Promise.resolve({ css: pageHost ? cosmeticCss(pageHost) : '' });
  }
  return undefined;
});
if (browser.tabs && browser.tabs.onRemoved) {
  browser.tabs.onRemoved.addListener((tabId) => { tabConfigs.delete(tabId); blockCounts.delete(tabId); });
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
function blockCategoryFor(details) {
  try {
    const parsed = new URL(details.url);
    const host = parsed.hostname.toLowerCase().replace(/\.$/, '');
    const cfg = tabConfigs.get(details.tabId) || normalizeTabConfig(null);
    if (cfg.block.some((domain) => hostMatches(host, domain))) return 'custom';
    if (cfg.allow.some((domain) => hostMatches(host, domain))) return '';
    const labels = host.split('.');
    if (cfg.categories.adult && ADULT_HOSTS.size > 0) {
      for (let k = 0; k < labels.length - 1; k++) if (ADULT_HOSTS.has(labels.slice(k).join('.'))) return 'adult';
    }
    for (let k = 0; k < labels.length - 1; k++) {
      const category = hostIndex.get(labels.slice(k).join('.'));
      if (category && cfg.categories[category]) return category;
    }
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
browser.webRequest.onBeforeRequest.addListener(
  (details) => {
    if (details.type === 'main_frame') blockCounts.delete(details.tabId);
    const category = isLocalRequest(details.url) ? 'local' : blockCategoryFor(details);
    if (!category) return {};
    if (details.type !== 'main_frame') bump(details.tabId, category);
    return { cancel: true };
  },
  { urls: ['<all_urls>'] },
  ['blocking']
);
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
    @Synchronized fun record(event: String, error: Throwable? = null) {
        val ctx = appContext ?: return
        val suffix = if (error == null) "" else " exception=" + error.javaClass.simpleName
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
                                } else if (dy > touchSlop * 2f && dy > kotlin.math.abs(dx) && tabs.isAtTop(identityId, tabId)) {
                                    pulling = true
                                    startY = event.y
                                    v.parent?.requestDisallowInterceptTouchEvent(true)
                                }
                            }
                            if (pulling) {
                                if (!tabs.isAtTop(identityId, tabId)) {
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
                        if (pulling && armed && tabs.isAtTop(identityId, tabId)) beginRefresh() else cancelPull()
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
        root.removeCallbacks(finishCheck)
        indicator.resetNow()
        try { view.releaseSession() } catch (e: Exception) {
            Log.e("GhostLeaf", "GeckoView release failed", e)
            CrashDiagnostics.record("geckoview_view_release_failed", e)
        }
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
                db.addBookmark(i, c.s("url"), c.s("title")); null
            }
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
            "clearHistory" -> Reply.io(r) { db.clearHistory(ids.open(id)); null }
            "reader", "report" -> Io.ui {
                try {
                    tabs.askPage(id, c.s("tabId"), c.method) { res ->
                        if (res == null || res.isEmpty()) Reply.fail(r, "NO_PAGE_SCRIPT", "The page could not be inspected") else Reply.ok(r, res)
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
        val safeBrowsing = bool("safeBrowsing", true)
val maximum = bool("maximumSecurity", false)
        val yaml = buildString {
            append("prefs:\n")
            append("  privacy.resistFingerprinting: $resist\n")
            append("  privacy.fingerprintingProtection: true\n")
            append("  fission.autostart: true\n")
            append("  media.peerconnection.enabled: ${!blockWebRtc}\n")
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
    SQLiteOpenHelper(ctx.applicationContext, "ghostleaf_identities.db", null, 2) {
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
                url BLOB NOT NULL, title BLOB NOT NULL, created INTEGER NOT NULL)"""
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
    fun addBookmark(i: Identity, url: String, title: String) {
        writableDatabase.insertOrThrow("identity_bookmarks", null, ContentValues().apply {
            put("identity_id", i.id); put("url", enc(i, "bm.url", url)); put("title", enc(i, "bm.title", title))
            put("created", System.currentTimeMillis())
        })
    }
    fun listBookmarks(i: Identity): String {
        val arr = JSONArray()
        readableDatabase.rawQuery(
            "SELECT id,url,title,created FROM identity_bookmarks WHERE identity_id=? ORDER BY created DESC", arrayOf(i.id)
        ).use { c ->
            while (c.moveToNext()) {
                arr.put(JSONObject().put("id", c.getLong(0)).put("url", dec(i, "bm.url", c.getBlob(1)))
                    .put("title", dec(i, "bm.title", c.getBlob(2))).put("created", c.getLong(3)))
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
    fun destroy(i: Identity, why: String) {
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
        if (i.temporary) {
            keys.forget(i.id)
        } else {
            db.delete(i.id)
        }
        db.logEvent("identity_removed", null, why + (if (i.temporary) " (temporary)" else ""))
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
                if (now - last >= i.ttlMinutes * 60_000L) Io.ui { destroy(i, "inactivity") }
            }
        }
    }
    @Synchronized
    fun appBackgrounded() {
        for (i in map.values.toList()) {
            if (i.locked && i.autoLock && i.lockSeconds == 0) lock(i.id)
            if (i.temporary && i.closePolicy == "oneTime") Io.ui { destroy(i, "one-time identity left in the background") }
        }
    }
    fun destroyTemporary(onlyPolicy: String?, why: String) {
        for (i in all()) {
            if (i.tempora

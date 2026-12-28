import re
from app.geoip import DATACENTER_ASNS

CRAWLER_UA = re.compile(
    r"(googlebot|adsbot|mediapartners|google-adwords|google-read-aloud|"
    r"bingbot|slurp|duckduckbot|baiduspider|yandexbot|"
    r"facebookexternalhit|facebot|twitterbot|linkedinbot|pinterest|"
    r"applebot|semrush|ahrefs|mj12bot|dotbot|petalbot|bytespider|"
    r"headlesschrome|phantomjs|selenium|puppeteer|playwright|"
    r"curl/|wget/|python-requests|httpx|go-http-client|okhttp)", re.I)
FB_INAPP_UA = re.compile(r"(FBAN|FBAV|FBIOS|Instagram)", re.I)

def hard_crawler(ua: str) -> bool:
    return bool(CRAWLER_UA.search(ua or ""))

def is_fb_source(ua: str, referer: str, fbclid: str | None = None) -> bool:
    # fbclid अकेला काफी नहीं — सिर्फ FB UA या FB referer
    if FB_INAPP_UA.search(ua or ""): return True
    r = (referer or "").lower()
    return any(d in r for d in ("facebook.com", "fb.me", "l.facebook.com", "lm.facebook.com"))
    if FB_INAPP_UA.search(ua or ""): return True
    r = (referer or "").lower()
    return any(d in r for d in ("facebook.com", "fb.me", "l.facebook.com", "lm.facebook.com"))

def bot_score(headers: dict, ip_asn, fp: dict, cookie_visited: bool):
    _is_touch = bool(fp.get("is_touch"))
    _ua = (headers.get("user-agent") or "")
    _ua_mobile = any(x in _ua for x in ("iPhone", "Android", "Mobile", "iPad"))
    if _ua_mobile and not _is_touch:
        pass  # mobile UA + no touch — suspicious नीचे score बढ़ाएँगे
    if (not _ua_mobile) and _is_touch:
        pass  # desktop UA + touch — भी suspicious
    score, reasons = 0, []
    ua = headers.get("user-agent", "")
    lh = {k.lower(): v for k, v in headers.items()}
    if not ua: score += 5; reasons.append("empty_ua")
    if _ua_mobile and not _is_touch: score += 4; reasons.append("touch_ua_contradiction_mobile_no_touch")
    if (not _ua_mobile) and _is_touch: score += 4; reasons.append("touch_ua_contradiction_desktop_touch")
    if hard_crawler(ua): score += 10; reasons.append("crawler_ua")
    if ip_asn in DATACENTER_ASNS: score += 4; reasons.append("datacenter_asn")
    for h in ("sec-ch-ua", "sec-fetch-site", "accept-language", "accept"):
        if h not in lh: score += 1; reasons.append(f"no_{h}")
    if not fp.get("has_webgl"): score += 3; reasons.append("no_webgl")
    if fp.get("webdriver"): score += 5; reasons.append("webdriver")
    _valid_touch = bool(fp.get("is_touch")) and _ua_mobile
    if fp.get("screen_w", 0) < 1000 and not _valid_touch: score += 1; reasons.append("tiny_screen")
    wr = (fp.get("webgl_renderer") or "").lower()
    if any(x in wr for x in ("swiftshader", "llvmpipe", "mesa", "virtualbox", "vmware")):
        score += 4; reasons.append("vm_webgl")
    beh = fp.get("behavior") or {}
    if beh.get("mouse_events", 0) < 2 and not _valid_touch: score += 1; reasons.append("no_mouse")
    if beh.get("raf_jitter_ms", 0) < 0.01: score += 2; reasons.append("flat_raf")
    if beh.get("visibility_ms", 0) < 50: score += 1; reasons.append("quick_hide")
    if not cookie_visited and not lh.get("referer"):
        score += 2; reasons.append("fresh_direct")
    return score, reasons

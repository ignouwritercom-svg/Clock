# language: Python, file: app/merged.py, target: FastAPI (Python 3.12)
from __future__ import annotations
import base64, hashlib, hmac, json, re, time
from fastapi import Request, Response
from starlette.middleware.base import BaseHTTPMiddleware
from app.config import settings

SLOTS = ["tpl-a", "tpl-b", "tpl-c", "tpl-d"]
GEO_BLOCK = {"RU", "CN", "KP"}
SAFE = re.compile(r"^[A-Za-z0-9 _.,:\-+/=%]{1,2048}$")

def geo_country(req: Request) -> str:
    cc = (req.headers.get("cf-ipcountry") or "").upper()
    return cc if (cc and cc != "XX") else "US"

class GeoBlockMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, req, call_next):
        cc = geo_country(req)
        req.state.geo = cc
        allow = set()
        try:
            from app.settings_store import get_setting
            raw = await get_setting("geo_allow", "")
            allow = {c.strip().upper() for c in raw.split(",") if c.strip()}
        except Exception:
            allow = set()
        if allow and cc not in allow:
            # allow-list में नहीं है → decoy (MSN) पर redirect
            from fastapi.responses import RedirectResponse
            from app.config import settings
            return RedirectResponse(settings.decoy_url, status_code=302)
        resp = await call_next(req)
        resp.headers["x-geo"] = cc
        return resp

def pick_slot(req: Request) -> str:
    raw = req.query_params.get("tmp1")
    try:
        n = int(raw) if raw else None
    except ValueError:
        n = None
    idx = (n - 1) % len(SLOTS) if (n and n >= 1) else (int(time.time()) % len(SLOTS))
    return SLOTS[idx]

class SlotMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, req, call_next):
        slot = pick_slot(req)
        req.state.slot = slot
        resp = await call_next(req)
        resp.headers["x-slot"] = slot
        resp.headers["Vary"] = "cf-ipcountry, x-slot"
        if "Cache-Control" not in resp.headers:
            resp.headers["Cache-Control"] = "public, max-age=60, s-maxage=300, stale-while-revalidate=60"
            resp.headers["CDN-Cache-Control"] = "max-age=300"
        return resp

def _b64(b: bytes) -> str:
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()

def _sign(payload: str) -> str:
    return hmac.new(settings.watch_secret.encode(), payload.encode(), hashlib.sha256).hexdigest()

class FbclidMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, req, call_next):
        fb = req.query_params.get("fbclid")
        resp = await call_next(req)
        if fb and re.fullmatch(r"[A-Za-z0-9_-]{4,128}", fb):
            payload = _b64(json.dumps({
                "fb": fb,
                "slot": getattr(req.state, "slot", None),
                "geo": getattr(req.state, "geo", None),
                "ts": int(time.time()),
            }).encode())
            tok = f"{payload}.{_sign(payload)}"
            resp.set_cookie("fb_sig", tok, httponly=True, secure=True,
                            samesite="lax", max_age=30 * 86400)
        return resp

class ValidateQueryMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, req, call_next):
        for k, vals in req.query_params.multi_items():
            if k in ("t", "tok"):
                continue
            if not SAFE.match(vals):
                return Response(f"invalid param: {k}", status_code=400)
        return await call_next(req)

class SecurityHeadersMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, req, call_next):
        resp = await call_next(req)
        resp.headers.setdefault("Content-Security-Policy", "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline' https://challenges.cloudflare.com https://securepubads.g.doubleclick.net https://pagead2.googlesyndication.com https://adservice.google.com; frame-src https://challenges.cloudflare.com https://googleads.g.doubleclick.net; connect-src 'self' https://challenges.cloudflare.com https://pagead2.googlesyndication.com; img-src 'self' data:; object-src 'none'")
        resp.headers.setdefault("Strict-Transport-Security",
            "max-age=15552000; includeSubDomains; preload")
        resp.headers.setdefault("X-Content-Type-Options", "nosniff")
        resp.headers.setdefault("Referrer-Policy", "strict-origin-when-cross-origin")
        return resp

def sign_asset(path: str, ttl: int = 300) -> str:
    exp = int(time.time()) + ttl
    sig = hmac.new(settings.watch_secret.encode(),
                   f"{path}:{exp}".encode(), hashlib.sha256).hexdigest()
    return f"{path}?exp={exp}&sig={sig}"

def verify_asset(path: str, exp: int, sig: str) -> bool:
    if exp < int(time.time()):
        return False
    want = hmac.new(settings.watch_secret.encode(),
                    f"{path}:{exp}".encode(), hashlib.sha256).hexdigest()
    return hmac.compare_digest(want, sig)

async def verify_turnstile(token: str, ip: str) -> bool:
    import httpx
    if not token:
        return False
    body = {"secret": settings.turnstile_secret, "response": token, "remoteip": ip}
    async with httpx.AsyncClient(timeout=4.0) as c:
        r = await c.post("https://challenges.cloudflare.com/turnstile/v0/siteverify", data=body)
        return bool(r.json().get("success"))

# ---------- Local browser preview only ----------
# जब host localhost/127.0.0.1 हो और LOCAL_PREVIEW=1 हो, तो X-Origin-Auth न होने पर भी pass कराओ
# (production में LOCAL_PREVIEW=0 रहेगा, तब यह कुछ नहीं करेगा)
class LocalPreviewMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, req, call_next):
        from app.config import settings
        host = (req.headers.get("host") or "").split(":")[0]
        if getattr(settings, "local_preview", False) and host in ("localhost", "127.0.0.1"):
            # हर request पर origin header inject करो (video/poster/static सब के लिए)
            hdr = settings.cf_secret_header.lower().encode()
            if req.headers.get(settings.cf_secret_header) != settings.cf_secret_value:
                req.scope["headers"] = list(req.scope["headers"]) + [(hdr, settings.cf_secret_value.encode())]
        return await call_next(req)
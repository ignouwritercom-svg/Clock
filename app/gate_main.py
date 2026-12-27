from __future__ import annotations
import html as _html
import random as _rnd
from urllib.parse import quote as _q

from fastapi import FastAPI, Request, Response, HTTPException
from fastapi.responses import RedirectResponse, HTMLResponse
from fastapi.staticfiles import StaticFiles
from sqlalchemy import select, text as _text

from app.config import settings
from app.db import Session, find_video, Video
from app.gate import hard_crawler, is_fb_source, bot_score
from app.geoip import asn_for, DATACENTER_ASNS
from app.session import make_sid, verify_sid, fp_hash_of, ip_subnet
from app.redis_client import allow, subnet_blocked, ctr_allowed
from app.redirect import make_redirect_token
from app.merged import GeoBlockMiddleware, SlotMiddleware

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
app.add_middleware(SlotMiddleware)
app.add_middleware(GeoBlockMiddleware)
app.mount("/static", StaticFiles(directory="app/templates"), name="static")


def client_ip(req):
    return (req.headers.get("cf-connecting-ip")
            or req.headers.get("x-forwarded-for", "").split(",")[0].strip()
            or req.client.host)


def origin_ok(req):
    return req.headers.get(settings.cf_secret_header) == settings.cf_secret_value


def _fbclid_of(req: Request) -> str:
    v = (req.query_params.get("fbclid") or req.cookies.get("fbc") or "").strip()
    if not v or len(v) > 200:
        return ""
    return v


async def _meta_for(slug: str):
    try:
        async with Session() as db:
            row = (await db.execute(_text("SELECT title, description FROM videos WHERE slug=:s"), {"s": slug})).first()
            if not row:
                row = (await db.execute(_text("SELECT title, description FROM articles WHERE slug=:s"), {"s": slug})).first()
        if row:
            return (row[0] or ""), (row[1] or "")
    except Exception:
        pass
    return "", ""


@app.get("/g/{slug}")
async def gate_page(req: Request, slug: str):
    if not origin_ok(req): raise HTTPException(404)
    title, desc = await _meta_for(slug)
    t = _html.escape(title or slug.replace("-", " "))
    d = _html.escape(desc or "")
    fbclid = _fbclid_of(req)
    qs = f"?fbclid={_q(fbclid, safe='')}" if fbclid else ""
    body = f"""<!DOCTYPE html><html><head><meta charset="utf-8">
<title>{t}</title>
<meta name="description" content="{d}">
<meta property="og:title" content="{t}">
<meta property="og:description" content="{d}">
<meta property="og:type" content="video.other">
<script src="/static/gate.js"></script>
<script>setTimeout(function(){{ location.href='/r/{slug}{qs}'; }}, 900);</script>
</head><body></body></html>"""
    resp = HTMLResponse(body)
    if fbclid:
        resp.set_cookie("fbc", fbclid, httponly=True, secure=True, samesite="lax", max_age=1800)
    return resp


@app.get("/r/{slug}")
async def gate_redirect(req: Request, slug: str):
    if not origin_ok(req): raise HTTPException(404)
    ua = req.headers.get("user-agent", "")
    referer = req.headers.get("referer", "")
    ip = client_ip(req)
    sub = ip_subnet(ip)
    asn = asn_for(ip)
    if hard_crawler(ua) or asn in DATACENTER_ASNS or await subnet_blocked(sub):
        return RedirectResponse(settings.decoy_url, status_code=302)
    sid_tok = req.cookies.get("sid")
    sess = verify_sid(sid_tok, ip) if sid_tok else None
    fbclid = _fbclid_of(req)
    fb = is_fb_source(ua, referer, fbclid)
    _ctr = await ctr_allowed()
    if not (sess and sess.get("route") == "video" and fb and _ctr):
        return RedirectResponse(f"{settings.main_domain}/blog/{slug}", status_code=302)
    async with Session() as db:
        vid = await find_video(db, slug)
        if not vid:
            rows = (await db.execute(select(Video.slug).where(Video.slug.in_(['how-to-improve-home-wifi-speed', 'amazing-nature-documentary', 'top-10-tech-gadgets-2026', 'street-food-around-the-world', 'relaxing-ocean-waves-4k', 'space-exploration-highlights', 'best-travel-destinations-2026'])))).scalars().all()  # WHERE_ONLY_ACTIVE_SLUGS
            if rows:
                slug = _rnd.choice(rows)
                vid = await find_video(db, slug)
    if not vid:
        return RedirectResponse(f"{settings.main_domain}/blog/{slug}", status_code=302)
    tok = make_redirect_token(slug, ip, ua)
    extra = f"&fbclid={_q(fbclid, safe='')}" if fbclid else ""
    return RedirectResponse(f"{settings.main_domain}/blog/{slug}?t={tok}&src=facebook{extra}", status_code=302)


@app.post("/_gate")
async def gate(req: Request):
    if not origin_ok(req): raise HTTPException(404)
    ip = client_ip(req); sub = ip_subnet(ip)
    if await subnet_blocked(sub): return {"route": "blog"}
    if not await allow(f"gate:{ip}", 60, 60): return {"route": "blog"}
    fp = await req.json()
    asn = asn_for(ip)
    score, _reasons = bot_score(req.headers, asn, fp, bool(req.cookies.get("visited")))
    import sys; print("DBG_SCORE score=", score, "reasons=", _reasons, "raf=", (fp.get("behavior") or {}).get("raf_jitter_ms"), "mouse=", (fp.get("behavior") or {}).get("mouse_events"), "vis=", (fp.get("behavior") or {}).get("visibility_ms"), "touch=", fp.get("is_touch"), file=sys.stderr)
    route = "blog" if (hard_crawler(req.headers.get("user-agent", "")) or asn in DATACENTER_ASNS or score >= 3) else "video"
    sid = make_sid(ip, fp_hash_of(fp), route, score)
    resp = Response(content='{"route":"%s"}' % route, media_type="application/json")
    resp.set_cookie("sid", sid, httponly=True, secure=True, samesite="Lax", max_age=settings.sid_ttl)
    resp.set_cookie("visited", "1", httponly=True, secure=True, samesite="Lax", max_age=60*60*24*30)
    return resp


@app.get("/")
async def root(req: Request):
    return RedirectResponse(settings.decoy_url, status_code=302)


@app.get("/healthz")
async def health(): return {"ok": True}
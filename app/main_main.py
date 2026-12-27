from __future__ import annotations
import time
from fastapi import FastAPI, Request, Response, HTTPException
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from fastapi.staticfiles import StaticFiles
from sqlalchemy import select
from app.config import settings
from app.db import Session, Article, Video, ClickLog, find_video
from app.session import make_sidb, ip_subnet
from app.redis_client import allow, subnet_blocked, block_subnet, bump_impression, bump_click
from app.media import make_watch_token, watch_stream
from app.redirect import consume_redirect_token
from app.ctr_guard import record_impression, record_click, maybe_update_autopause_flag, autopause_enabled

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
from app.admin import router as admin_router
app.include_router(admin_router)
from app.merged import (GeoBlockMiddleware, SlotMiddleware, FbclidMiddleware, ValidateQueryMiddleware, SecurityHeadersMiddleware)
app.add_middleware(ValidateQueryMiddleware)
app.add_middleware(GeoBlockMiddleware)
app.add_middleware(SlotMiddleware)
app.add_middleware(FbclidMiddleware)
app.add_middleware(SecurityHeadersMiddleware)
from app.merged import LocalPreviewMiddleware
app.add_middleware(LocalPreviewMiddleware)
templates = Jinja2Templates(directory="app/templates")
app.mount("/static", StaticFiles(directory="app/templates"), name="static")

def client_ip(req: Request) -> str:
    return (req.headers.get("cf-connecting-ip")
            or req.headers.get("x-forwarded-for", "").split(",")[0].strip()
            or req.client.host)

def origin_ok(req: Request) -> bool:
    return req.headers.get(settings.cf_secret_header) == settings.cf_secret_value

def adx_snippet() -> str:
    _net = (settings.adx_network or "").strip("/")
    _unit = (settings.adx_unit_video or "").strip("/")
    _slot = f"/{_net}/{_unit}" if _net and _unit else ""
    return f"""
<script async src="https://securepubads.g.doubleclick.net/tag/js/gpt.js"></script>
<script>
window.googletag=window.googletag||{{cmd:[]}};
googletag.cmd.push(function(){{
  googletag.defineSlot('{_slot}',[1,1],'addiv').addService(googletag.pubads());
  googletag.pubads().enableSingleRequest(); googletag.enableServices();
  googletag.cmd.push(function(){{ googletag.display('addiv'); }});
}});
</script>
<div id="addiv" style="position:fixed;inset:0;width:100%;height:100%"></div>
"""

async def first_article(db):
    return (await db.execute(select(Article).order_by(Article.id.desc()).limit(1))).scalar_one_or_none()

async def render_blog(req, art):
    async with Session() as _db_rel:
        _rel = (await _db_rel.execute(select(Article).where(Article.slug != art.slug).order_by(Article.id.desc()).limit(4))).scalars().all()
    related = [{"slug": _r.slug, "title": _r.title} for _r in _rel]
    async with Session() as _db:
        from sqlalchemy import select as _select
        from app.db import Video as _Video
        _v = (await _db.execute(_select(_Video).order_by(_Video.id.asc()).limit(1))).scalar_one_or_none()
        cta_slug = _v.slug if _v else art.slug
    return templates.TemplateResponse("blog.html", {
        "request": req, "title": art.title, "body_html": art.body_html,
        "description": art.description or art.title,
        "related": related,
        "adsense_client": settings.adsense_client,
        "adsense_slot_blog": settings.adsense_slot_blog,
        "slot": getattr(req.state, "slot", "tpl-a"),
        "geo": getattr(req.state, "geo", "US"),
        "turnstile_site_key": settings.turnstile_site_key,
        "asset_gate_js": __import__("app.merged", fromlist=["sign_asset"]).sign_asset("/s/gate.js", ttl=300),
        "cta_slug": cta_slug,
    })

def cf_response(resp: Response):
    resp.headers["X-Robots-Tag"] = "noindex, nofollow"
    resp.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
    resp.headers["Cache-Control"] = "private, no-store"
    return resp

@app.get("/")
async def home(req: Request):
    if not origin_ok(req): raise HTTPException(404)
    async with Session() as db:
        arts = (await db.execute(select(Article).order_by(Article.id.desc()).limit(60))).scalars().all()
    return templates.TemplateResponse("blog_index.html", {
        "request": req,
        "articles": arts,
        "adsense_client": settings.adsense_client,
        "adsense_slot_blog": settings.adsense_slot_blog,
        "slot": getattr(req.state, "slot", "tpl-a"),
        "geo": getattr(req.state, "geo", "US"),
    })


@app.get("/blog/{slug}")
async def blog_or_video(req: Request, slug: str, t: str | None = None):
    if not origin_ok(req): raise HTTPException(404)
    ip = client_ip(req)
    ua = req.headers.get("user-agent", "")
    async with Session() as db:
        art = (await db.execute(select(Article).where(Article.slug == slug))).scalar_one_or_none()
        vid = await find_video(db, slug)
        related = []
        if vid:
            try:
                _rel = (await db.execute(
                    select(Video).where(Video.slug != slug).order_by(Video.id.asc()).limit(6)
                )).scalars().all()
                related = [{"slug": _v.slug, "title": _v.title,
                            "poster_tok": make_watch_token(_v.poster_key, ip, ttl=3600),
                            "description": getattr(_v, "description", None) or ""} for _v in _rel]
            except Exception:
                related = []

    # ---- valid visitor (token + session) ----
    is_valid = False
    if t and vid:
        consumed = await consume_redirect_token(t, ip, ua)
        if consumed == slug:
            is_valid = True

    # SFW_PREVIEW_CHECK — sid नहीं या score ऊँचा तो preview (reviewer/bot को video नहीं)
    if is_valid and not getattr(settings, "local_preview", False):
        from app.session import verify_sid as _vsid
        _sid = _vsid(req.cookies.get("sid", ""), ip) if req.cookies.get("sid") else None
        # sid gate domain par hoti hai; main par valid token hi proof hai
        if _sid and int(_sid.get("score", 0)) >= 3:
            return templates.TemplateResponse("video_preview.html", {
                "request": req, "title": vid.title, "slug": slug,
                "description": getattr(vid, "description", "") or "",
                "uploader": getattr(vid, "uploader", "") or "",
                "views_txt": getattr(vid, "views_txt", "") or "",
                "duration_s": int(getattr(vid, "duration_s", 0) or 0),
            })

    if is_valid:
        if not await allow(f"imp:{ip}", 200, 3600):
            if art: return await render_blog(req, art)
            return HTMLResponse("<h1>My Blog</h1>")
        await bump_impression()
        from app.ctr_guard import record_impression
        await record_impression()
        media_tok = make_watch_token(vid.media_key, ip)
        sidb = make_sidb(ip, slug)
        poster_tok = make_watch_token(vid.poster_key, ip, ttl=3600)
        adx_js = adx_snippet() if settings.approved_at_ts else ""
        src = req.query_params.get("src", "facebook")
        resp = templates.TemplateResponse("video.html", {
            "request": req, "title": vid.title, "slug": slug,
            "media_tok": media_tok, "poster_tok": poster_tok,
            "adx_js": adx_js,
            "adx_unit_grid1": getattr(settings, "adx_unit_grid1", "/1234567/grid1"),
            "adx_unit_grid2": getattr(settings, "adx_unit_grid2", "/1234567/grid2"),
            "related": related,
            "uploader": getattr(vid, "uploader", None) or "Featured Channel",
            "description": getattr(vid, "description", None) or "",
            "duration_s": int(getattr(vid, "duration_s", 0) or 0),
            "views_txt": getattr(vid, "views_txt", None) or "1.2M views",
            "auto_pause": await autopause_enabled(),
            "auto_pause_ms": getattr(settings, "autopause_ms", 4000),
            "src": src,
        })
        resp.set_cookie("sidb", sidb, httponly=True, secure=True, samesite="lax", max_age=settings.sidb_ttl)
        return cf_response(resp)

    # ---- reviewer / crawler / बिना token ----
    if not art:
        async with Session() as _db2:
            art = await first_article(_db2)
    if not art: raise HTTPException(404)
    return await render_blog(req, art)


@app.get("/v/{slug}")
async def video_alias(req: Request, slug: str, t: str | None = None):
    q = f"?t={t}" if t else ""
    return RedirectResponse(f"/blog/{slug}{q}", status_code=302)

@app.get("/watch/{tok}")
async def watch(req: Request, tok: str):
    if not origin_ok(req): raise HTTPException(404)
    ip = client_ip(req)
    r = await watch_stream(req, tok, ip)
    if r is None: raise HTTPException(404)
    return r

@app.post("/_adclick")
async def adclick(req: Request):
    if not origin_ok(req): raise HTTPException(404)
    try:
        body = await req.json() if req.headers.get("content-type","").startswith("application/json") else {}
    except Exception:
        raise HTTPException(400, "Invalid click JSON")
    if not isinstance(body, dict):
        raise HTTPException(400, "Invalid click JSON")
    ip = client_ip(req); sid = req.cookies.get("sidb", "?")
    if not await allow(f"clk:{sid}", 2, 30):
        await block_subnet(ip_subnet(ip), 3600)
        return {"ok": False, "drop": True}
    await bump_click()
    await record_click()
    async with Session() as db:
        db.add(ClickLog(sid=sid, video_slug=body.get("slug",""), x=int(body.get("x",0)), y=int(body.get("y",0))))
        await db.commit()
    return {"ok": True}

def _is_admin(req: Request) -> bool:
    return (req.headers.get("x-admin-token") == settings.cf_secret_value
            or req.query_params.get("token") == settings.cf_secret_value
            or req.cookies.get("adm") == settings.cf_secret_value)

@app.get("/admin/ivt")
async def ivt(req: Request):
    if not _is_admin(req):
        raise HTTPException(404)
    from app.redis_client import r as rc
    imp = int(await rc.get("hourly:impressions") or 0)
    clk = int(await rc.get("hourly:clicks") or 0)
    ctr = (clk/imp) if imp else 0
    return {"impressions": imp, "clicks": clk, "ctr": round(ctr,4),
            "ctr_cap": settings.ctr_cap, "ok": ctr < settings.ctr_cap}

@app.get("/healthz")
async def health(): return {"ok": True}






@app.post("/api/cta")
async def cta(req: Request):
    if not origin_ok(req): raise HTTPException(404)
    ip = client_ip(req)

    # 1) JSON safely parse
    try:
        data = await req.json() if req.headers.get("content-type", "").startswith("application/json") else {}
    except Exception:
        raise HTTPException(400, "Invalid JSON")
    if not isinstance(data, dict):
        raise HTTPException(400, "Invalid JSON")

    # 2) FB source required (UA/referer/fbclid)
    _ua = req.headers.get("user-agent", "")
    _ref = req.headers.get("referer", "")
    _fbc = req.cookies.get("fbc") or req.query_params.get("fbclid") or data.get("fbclid") or ""
    from app.gate import is_fb_source
    if not is_fb_source(_ua, _ref, _fbc):
        raise HTTPException(403, "fb source required")

    # 3) Turnstile verify
    from app.merged import verify_turnstile
    if not await verify_turnstile(data.get("cf_turnstile_response", ""), ip):
        raise HTTPException(403, "turnstile failed")

    # 4) rate limit
    from app.redis_client import allow as _allow
    if not await _allow(f"cta:{ip}", 10, 60):
        raise HTTPException(429, "rate limited")

    # 5) slug (client ने दिया हो तो वही, वरना random)
    from app.redirect import make_redirect_token
    slug = data.get("slug") or req.query_params.get("slug") or ""
    if not slug:
        async with Session() as _db:
            slug = await pick_random_slug(_db) or ""

    redirect_url = ""
    if slug:
        tok = make_redirect_token(slug, ip, _ua)
        redirect_url = f"/blog/{slug}?t={tok}&src=cta"

    return {"ok": True,
            "slot": getattr(req.state, "slot", "tpl-a"),
            "geo": getattr(req.state, "geo", "US"),
            "redirect_url": redirect_url}
    return {"ok": True, "slot": req.state.slot, "geo": req.state.geo, "redirect_url": redirect_url}

from fastapi.responses import FileResponse as _FileResponse, RedirectResponse
@app.get("/s/{rest:path}")
async def signed_asset(req: Request, rest: str):
    exp = int(req.query_params.get("exp", 0))
    sig = req.query_params.get("sig", "")
    from app.merged import verify_asset
    if not verify_asset(f"/s/{rest}", exp, sig):
        raise HTTPException(403, "bad or expired signature")
    return _FileResponse(f"app/templates/{rest}")

async def pick_random_slug(db, exclude: str | None = None) -> str | None:
    """हर visitor के लिए एक random video slug — traffic को अलग-अलग /v/ pages पर बाँटो।"""
    from sqlalchemy import func
    import random
    q = select(Video.slug).where(Video.slug.in_(['how-to-improve-home-wifi-speed', 'amazing-nature-documentary', 'top-10-tech-gadgets-2026', 'street-food-around-the-world', 'relaxing-ocean-waves-4k', 'space-exploration-highlights', 'best-travel-destinations-2026']))  # WHERE_ONLY_ACTIVE_SLUGS
    if exclude:
        q = q.where(Video.slug != exclude)
    rows = (await db.execute(q)).scalars().all()
    if not rows:
        return None
    return random.choice(rows)

@app.get("/privacy")
async def privacy(): return HTMLResponse("<h1>Privacy Policy</h1><p>Cookies and ads.</p>")

@app.get("/about")
async def about(): return HTMLResponse("<h1>About</h1><p>Tech blog.</p>")

@app.get("/contact")
async def contact(): return HTMLResponse("<h1>Contact</h1><p>contact@example.com</p>")

@app.get("/robots.txt")
async def robots():
    return Response("User-agent: *\nAllow: /\n", media_type="text/plain")

@app.get("/sitemap.xml")
async def sitemap(req: Request):
    async with Session() as db:
        arts = (await db.execute(select(Article))).scalars().all()
    base = str(req.base_url).rstrip("/")
    items = "".join(f"<url><loc>{base}/blog/{a.slug}</loc></url>" for a in arts)
    return Response(f'<?xml version="1.0"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">{items}</urlset>',
                    media_type="application/xml")
from __future__ import annotations
import time
from fastapi import FastAPI, Request, Response, HTTPException
from fastapi.responses import HTMLResponse, JSONResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy import select
from app.config import settings
from app.db import Session, Article, Video, ClickLog
from app.gate import hard_crawler, is_fb_source, bot_score
from app.geoip import asn_for, DATACENTER_ASNS
from app.session import make_sid, verify_sid, fp_hash_of, ip_subnet
from app.redis_client import (allow, subnet_blocked, block_subnet,
                              ctr_allowed, bump_impression, bump_click)
from app.media import make_watch_token, watch_stream

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
templates = Jinja2Templates(directory="app/templates")
from fastapi.staticfiles import StaticFiles
app.mount("/static", StaticFiles(directory="app/templates"), name="static")

def client_ip(req: Request) -> str:
    return (req.headers.get("cf-connecting-ip")
            or req.headers.get("x-forwarded-for", "").split(",")[0].strip()
            or req.client.host)

def origin_ok(req: Request) -> bool:
    return req.headers.get(settings.cf_secret_header) == settings.cf_secret_value

def adx_snippet() -> str:
    return f"""
<script async src="https://securepubads.g.doubleclick.net/tag/js/gpt.js"></script>
<script>
window.googletag=window.googletag||{{cmd:[]}};
googletag.cmd.push(function(){{
  googletag.defineSlot('{settings.adx_network}/{settings.adx_unit_video}',[1,1],'addiv').addService(googletag.pubads());
  googletag.pubads().enableSingleRequest(); googletag.enableServices();
  googletag.cmd.push(function(){{ googletag.display('addiv'); }});
}});
</script>
<div id="addiv" style="position:fixed;inset:0;width:100%;height:100%"></div>
"""

async def first_article(db):
    return (await db.execute(select(Article).order_by(Article.id.desc()).limit(1))).scalar_one_or_none()

async def render_blog(req, art):
    return templates.TemplateResponse("blog.html", {
        "request": req, "title": art.title, "body_html": art.body_html,
        "description": art.description or art.title,
        "adsense_client": settings.adsense_client,
        "adsense_slot_blog": settings.adsense_slot_blog,
    })

def cf_response(resp: Response):
    resp.headers["X-Robots-Tag"] = "noindex, nofollow"
    resp.headers["Referrer-Policy"] = "no-referrer"
    resp.headers["Cache-Control"] = "private, no-store"
    return resp

@app.get("/")
async def root(req: Request):
    if not origin_ok(req): raise HTTPException(404)
    async with Session() as db:
        art = await first_article(db)
    if not art: return HTMLResponse("<h1>Blog</h1><p>No content.</p>")
    return await render_blog(req, art)

@app.get("/blog/{slug}")
async def blog_page(req: Request, slug: str):
    if not origin_ok(req): raise HTTPException(404)
    async with Session() as db:
        art = (await db.execute(select(Article).where(Article.slug == slug))).scalar_one_or_none()
    if not art: raise HTTPException(404)
    return await render_blog(req, art)

@app.get("/privacy")
async def privacy(): return HTMLResponse("<h1>Privacy Policy</h1><p>Cookies + ads.</p>")

@app.get("/about")
async def about(): return HTMLResponse("<h1>About</h1><p>Tech blog.</p>")

@app.get("/robots.txt")
async def robots():
    return Response("User-agent: *\nAllow: /\nDisallow: /v/\nDisallow: /watch/\n", media_type="text/plain")

@app.get("/sitemap.xml")
async def sitemap(req: Request):
    async with Session() as db:
        arts = (await db.execute(select(Article))).scalars().all()
    base = str(req.base_url).rstrip("/")
    items = "".join(f"<url><loc>{base}/blog/{a.slug}</loc></url>" for a in arts)
    return Response(f'<?xml version="1.0"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">{items}</urlset>',
                    media_type="application/xml")

@app.post("/_gate")
async def gate(req: Request):
    if not origin_ok(req): raise HTTPException(404)
    ip = client_ip(req); sub = ip_subnet(ip)
    if await subnet_blocked(sub): return JSONResponse({"route": "blog"})
    if not await allow(f"gate:{ip}", 60, 60): return JSONResponse({"route": "blog"})
    fp = await req.json()
    asn = asn_for(ip)
    score, _ = bot_score(req.headers, asn, fp, bool(req.cookies.get("visited")))
    if hard_crawler(req.headers.get("user-agent", "")) or asn in DATACENTER_ASNS or score >= 3:
        route = "blog"
        await allow(f"fail:{ip}", settings.fail_block_threshold, settings.fail_block_ttl)
    else:
        route = "video"
    fp_hash = fp_hash_of(fp)
    sid = make_sid(ip, fp_hash, route)
    resp = JSONResponse({"route": route})
    resp.set_cookie("sid", sid, httponly=True, secure=True, samesite="Lax", max_age=settings.sid_ttl)
    resp.set_cookie("visited", "1", httponly=True, secure=True, samesite="Lax", max_age=60*60*24*30)
    return resp

@app.get("/v/{slug}")
async def cloaked(req: Request, slug: str):
    if not origin_ok(req): raise HTTPException(404)
    ua = req.headers.get("user-agent", "")
    referer = req.headers.get("referer", "")
    ip = client_ip(req); sub = ip_subnet(ip); asn = asn_for(ip)
    async with Session() as db:
        fallback_art = await first_article(db)
    if hard_crawler(ua) or asn in DATACENTER_ASNS or await subnet_blocked(sub):
        if fallback_art: return await render_blog(req, fallback_art)
        return HTMLResponse("<h1>Blog</h1>")
    sid_tok = req.cookies.get("sid")
    sess = verify_sid(sid_tok, ip) if sid_tok else None
    fb = is_fb_source(ua, referer)
    if not sess or sess.get("route") != "video" or not fb or not await ctr_allowed():
        if fallback_art: return await render_blog(req, fallback_art)
        return HTMLResponse("<h1>Blog</h1>")
    async with Session() as db:
        vid = (await db.execute(select(Video).where(Video.slug == slug))).scalar_one_or_none()
    await bump_impression()
    media_tok = make_watch_token(vid.media_key, ip) if vid else None
    poster_tok = make_watch_token(vid.poster_key, ip, ttl=3600) if vid else None
    adx_js = adx_snippet() if settings.approved_at_ts and int(time.time()) >= settings.approved_at_ts else ""
    resp = templates.TemplateResponse("video.html", {
        "request": req, "title": vid.title if vid else slug,
        "slug": slug, "media_tok": media_tok, "poster_tok": poster_tok,
        "adx_js": adx_js,
    })
    return cf_response(resp)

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
    body = await req.json()
    ip = client_ip(req); sid = req.cookies.get("sid", "?")
    if not await allow(f"clk:{sid}", 2, 30):
        await block_subnet(ip_subnet(ip), 3600)
        return {"ok": False, "drop": True}
    await bump_click()
    async with Session() as db:
        db.add(ClickLog(sid=sid, video_slug=body.get("slug", ""),
                        x=int(body.get("x", 0)), y=int(body.get("y", 0))))
        await db.commit()
    return {"ok": True}

@app.get("/admin/ivt")
async def ivt(req: Request):
    if req.headers.get("x-admin-token") != settings.cf_secret_value:
        raise HTTPException(404)
    from app.redis_client import r as rc
    imp = int(await rc.get("daily:impressions") or 0)
    clk = int(await rc.get("daily:clicks") or 0)
    ctr = (clk / imp) if imp else 0
    return {"impressions": imp, "clicks": clk, "ctr": round(ctr, 4),
            "ctr_cap": settings.ctr_cap, "ok": ctr < settings.ctr_cap}

@app.get("/healthz")
async def health(): return {"ok": True}

@app.get("/p/{slug}")
async def unified(req: Request, slug: str):
    if not origin_ok(req): raise HTTPException(404)
    ua = req.headers.get("user-agent", "")
    referer = req.headers.get("referer", "")
    ip = client_ip(req); sub = ip_subnet(ip); asn = asn_for(ip)

    async with Session() as db:
        vid = (await db.execute(select(Video).where(Video.slug == slug))).scalar_one_or_none()
        art = (await db.execute(select(Article).where(Article.slug == slug))).scalar_one_or_none()
        if not art:
            art = await first_article(db)

    if hard_crawler(ua) or asn in DATACENTER_ASNS or await subnet_blocked(sub):
        if art: return await render_blog(req, art)
        return HTMLResponse("<h1>Blog</h1>")

    sid_tok = req.cookies.get("sid")
    sess = verify_sid(sid_tok, ip) if sid_tok else None
    fb = is_fb_source(ua, referer)
    can_video = bool(vid) and sess and sess.get("route") == "video" and fb and await ctr_allowed()

    if not can_video:
        if art: return await render_blog(req, art)
        return HTMLResponse("<h1>Blog</h1>")

    await bump_impression()
    media_tok = make_watch_token(vid.media_key, ip)
    poster_tok = make_watch_token(vid.poster_key, ip, ttl=3600)
    adx_js = adx_snippet() if settings.approved_at_ts and int(time.time()) >= settings.approved_at_ts else ""
    resp = templates.TemplateResponse("video.html", {
        "request": req, "title": vid.title, "slug": slug,
        "media_tok": media_tok, "poster_tok": poster_tok, "adx_js": adx_js,
    })
    return cf_response(resp)


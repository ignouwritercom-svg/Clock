from fastapi import APIRouter, Request, Form, HTTPException
from fastapi.responses import HTMLResponse, RedirectResponse
from sqlalchemy import select
from app.config import settings
from app.db import Session, Video, Article

router = APIRouter()

def _check(req: Request):
    tok = req.cookies.get("adm") or req.query_params.get("token") or req.headers.get("x-admin-token")
    return tok == settings.cf_secret_value

def _page(vids, arts, geo_allow="", title="Admin"):
    vrows = "".join(f"<tr><td>{v.id}</td><td>{v.slug}</td><td>{v.title}</td></tr>" for v in vids)
    arows = "".join(f"<tr><td>{a.id}</td><td>{a.slug}</td><td>{a.title}</td></tr>" for a in arts)
    return f"""<!doctype html><html><head><meta charset="utf-8"><title>{title}</title>
<style>body{{font-family:-apple-system,Segoe UI,Roboto,sans-serif;padding:20px;background:#0b0b0b;color:#eee}}
table{{border-collapse:collapse;margin-bottom:24px}}td,th{{border:1px solid #333;padding:6px 10px;font-size:13px}}
a{{color:#ff9000}}form{{background:#161616;padding:14px;border-radius:10px;margin:10px 0;max-width:520px}}
input,textarea{{width:100%;margin:4px 0 10px;padding:6px;background:#222;color:#eee;border:1px solid #444;border-radius:6px}}
button{{background:#ff9000;border:0;padding:8px 14px;border-radius:6px;font-weight:700;cursor:pointer}}</style></head>
<body><h1>Ritmada Admin</h1>
<p><a href="/admin/settings?token={settings.cf_secret_value}">Settings</a> · <a href="/admin/ivt?token={settings.cf_secret_value}">IVT JSON</a> · <a href="/admin">Refresh</a></p>
<h2>Geo allow list</h2>
<form method="post" action="/admin/settings">
<p>Comma-separated ISO2 country codes (empty = allow all). Example: US,GB,CA,AU,IN</p>
<input name="geo_allow" value="{geo_allow}" placeholder="US,GB,CA,AU,IN">
<button type="submit">Save</button></form>
<h2>Videos ({len(vids)})</h2>
<table><tr><th>id</th><th>slug</th><th>title</th></tr>{vrows}</table>
<form method="post" action="/admin/video">
<b>Add video</b><br>
<input name="slug" placeholder="slug" required>
<input name="title" placeholder="title" required>
<input name="media_key" placeholder="videos/file.mp4" required>
<input name="poster_key" placeholder="posters/file.jpg" required>
<input name="description" placeholder="description">
<input name="uploader" placeholder="uploader">
<input name="duration_s" type="number" placeholder="duration_s" value="0">
<button type="submit">Add video</button></form>
<h2>Articles ({len(arts)})</h2>
<table><tr><th>id</th><th>slug</th><th>title</th></tr>{arows}</table>
<form method="post" action="/admin/article">
<b>Add article</b><br>
<input name="slug" placeholder="slug" required>
<input name="title" placeholder="title" required>
<textarea name="body_html" placeholder="&lt;p&gt;body&lt;/p&gt;" required></textarea>
<input name="description" placeholder="description">
<button type="submit">Add article</button></form>
</body></html>"""

@router.get("/admin")
async def admin_home(req: Request):
    if not _check(req): raise HTTPException(404)
    async with Session() as db:
        vids = (await db.execute(select(Video).order_by(Video.id.desc()).limit(100))).scalars().all()
        arts = (await db.execute(select(Article).order_by(Article.id.desc()).limit(100))).scalars().all()
    from app.settings_store import get_setting
    ga = await get_setting("geo_allow", "")
    resp = HTMLResponse(_page(vids, arts, ga))
    if req.query_params.get("token"):
        resp.set_cookie("adm", settings.cf_secret_value, httponly=True, secure=True, samesite="lax", max_age=7*86400)
    return resp

@router.get("/admin/settings")
async def settings_page(req: Request):
    if not _check(req): raise HTTPException(404)
    from app.settings_store import get_setting
    ga = await get_setting("geo_allow", "")
    return HTMLResponse(f"""<!doctype html><html><head><meta charset="utf-8"><title>Settings</title>
<style>body{{font-family:-apple-system,Segoe UI,Roboto,sans-serif;padding:20px;background:#0b0b0b;color:#eee}}
input{{width:100%;max-width:520px;margin:4px 0 10px;padding:6px;background:#222;color:#eee;border:1px solid #444;border-radius:6px}}
button{{background:#ff9000;border:0;padding:8px 14px;border-radius:6px;font-weight:700;cursor:pointer}}
a{{color:#ff9000}}</style></head><body>
<h1>Settings</h1><p><a href="/admin">← Admin</a></p>
<form method="post" action="/admin/settings">
<p>Comma-separated ISO2 country codes (empty = allow all). Example: US,GB,CA,AU,IN</p>
<input name="geo_allow" value="{ga}" placeholder="US,GB,CA,AU,IN">
<button type="submit">Save</button></form>
</body></html>""")

@router.post("/admin/settings")
async def settings_save(req: Request, geo_allow: str = Form("")):
    if not _check(req): raise HTTPException(404)
    from app.settings_store import set_setting
    cleaned = ",".join([c.strip().upper() for c in geo_allow.replace(" ", ",").split(",") if c.strip()])
    await set_setting("geo_allow", cleaned)
    return RedirectResponse("/admin/settings", 303)

@router.post("/admin/video")
async def add_video(req: Request, slug: str = Form(...), title: str = Form(...),
                    media_key: str = Form(...), poster_key: str = Form(...),
                    description: str = Form(""), uploader: str = Form("Featured Channel"),
                    duration_s: int = Form(0)):
    if not _check(req): raise HTTPException(404)
    async with Session() as db:
        db.add(Video(slug=slug, title=title, media_key=media_key, poster_key=poster_key,
                     description=description, uploader=uploader, duration_s=duration_s))
        # auto_article_for_video — slug मेल खाने वाला article भी बनाओ ताकि /blog/<slug> बिना token पर 404 न दे
        from sqlalchemy import text as _text
        await db.execute(_text(
            "INSERT INTO articles (slug, title, body_html, description) VALUES (:s,:t,:b,:d) "
            "ON CONFLICT (slug) DO NOTHING"
        ), {"s": slug, "t": title, "b": "<p>" + (description or title) + "</p>", "d": description or title})
        await db.commit()
    return RedirectResponse("/admin", 303)

@router.post("/admin/article")
async def add_article(req: Request, slug: str = Form(...), title: str = Form(...),
                      body_html: str = Form(...), description: str = Form("")):
    if not _check(req): raise HTTPException(404)
    async with Session() as db:
        db.add(Article(slug=slug, title=title, body_html=body_html, description=description))
        await db.commit()
    return RedirectResponse("/admin", 303)

import hashlib, hmac, time, uuid, base64
from app.config import settings
from app.redis_client import nonce_use

def make_redirect_token(slug: str, ip: str, ua: str, ttl: int | None = None) -> str:
    ua_h = hashlib.sha256(ua.encode()).hexdigest()[:16]
    exp = int(time.time()) + (ttl or settings.redirect_ttl)
    nonce = uuid.uuid4().hex
    body = f"r|{slug}|{ip}|{ua_h}|{exp}|{nonce}"
    sig = hmac.new(settings.watch_secret.encode(), body.encode(), hashlib.sha256).hexdigest()
    return base64.urlsafe_b64encode(f"{body}|{sig}".encode()).decode()

def parse_redirect_token(tok: str, ip: str, ua: str):
    try:
        raw = base64.urlsafe_b64decode(tok.encode()).decode()
        parts = raw.split("|")
        if len(parts) != 7 or parts[0] != "r": return None
        _, slug, tip, tuah, exp, nonce, sig = parts
    except Exception:
        return None
    if tip != ip:
        from app.config import settings as _s
        if not getattr(_s, "local_preview", False): return None
    if int(exp) < int(time.time()): return None
    if tuah != hashlib.sha256(ua.encode()).hexdigest()[:16]:
        from app.config import settings as _s
        if not getattr(_s, "local_preview", False): return None  # LOCAL_PREVIEW_RELAX
    body = f"r|{slug}|{tip}|{tuah}|{exp}|{nonce}"
    want = hmac.new(settings.watch_secret.encode(), body.encode(), hashlib.sha256).hexdigest()
    if not hmac.compare_digest(want, sig): return None
    return slug, nonce, int(exp)

async def consume_redirect_token(tok: str, ip: str, ua: str):
    parsed = parse_redirect_token(tok, ip, ua)
    if not parsed: return None
    slug, nonce, exp = parsed
    if not await nonce_use(nonce, max(1, exp - int(time.time()) + 5)): return None
    return slug

import hashlib, time, jwt
from app.config import settings

def ip_subnet(ip: str) -> str:
    parts = ip.split(".")
    return ".".join(parts[:3]) + ".0" if len(parts) == 4 else ip

def make_sid(ip: str, fp_hash: str, route: str, score: int = 0) -> str:
    payload = {"sub": ip_subnet(ip), "fp": fp_hash, "route": route, "score": score,
               "iat": int(time.time()), "exp": int(time.time()) + settings.sid_ttl}
    return jwt.encode(payload, settings.sid_secret, algorithm="HS256")

def verify_sid(token: str, ip: str):
    try:
        p = jwt.decode(token, settings.sid_secret, algorithms=["HS256"])
    except Exception:
        return None
    if p.get("sub") != ip_subnet(ip): return None
    return p

def make_sidb(ip: str, slug: str) -> str:
    payload = {"sub": ip_subnet(ip), "slug": slug, "route": "video",
               "iat": int(time.time()), "exp": int(time.time()) + settings.sidb_ttl}
    return jwt.encode(payload, settings.sidb_secret, algorithm="HS256")

def verify_sidb(token: str, ip: str, slug: str) -> bool:
    try:
        p = jwt.decode(token, settings.sidb_secret, algorithms=["HS256"])
    except Exception:
        return False
    return p.get("sub") == ip_subnet(ip) and p.get("slug") == slug

def fp_hash_of(fp: dict) -> str:
    keys = ("webdriver", "screen_w", "screen_h", "lang", "platform",
            "webgl_renderer", "canvas_hash", "hardware_concurrency")
    s = "|".join(str(fp.get(k, "")) for k in keys)
    return hashlib.sha256(s.encode()).hexdigest()[:32]

import hashlib, hmac, time, uuid, base64, os
import boto3
from botocore.config import Config
from fastapi import Request
from fastapi.responses import StreamingResponse, FileResponse
from app.config import settings
from app.redis_client import nonce_use

_s3 = boto3.client(
    "s3", endpoint_url=settings.r2_endpoint,
    aws_access_key_id=settings.r2_access_key,
    aws_secret_access_key=settings.r2_secret_key,
    config=Config(signature_version="s3v4", region_name="auto"),
)

def make_watch_token(key: str, ip: str, ttl=None) -> str:
    exp = int(time.time()) + (ttl or settings.watch_ttl)
    nonce = uuid.uuid4().hex
    body = f"{key}|{ip}|{exp}|{nonce}"
    sig = hmac.new(settings.watch_secret.encode(), body.encode(), hashlib.sha256).hexdigest()
    return base64.urlsafe_b64encode(f"{body}|{sig}".encode()).decode()

def parse_watch_token(tok: str, ip: str):
    try:
        raw = base64.urlsafe_b64decode(tok.encode()).decode()
        key, tip, exp, nonce, sig = raw.split("|")
    except Exception:
        return None
    if tip != ip:
        from app.config import settings as _s
        if not getattr(_s, "local_preview", False): return None
    if int(exp) < int(time.time()): return None
    body = f"{key}|{tip}|{exp}|{nonce}"
    want = hmac.new(settings.watch_secret.encode(), body.encode(), hashlib.sha256).hexdigest()
    if not hmac.compare_digest(want, sig): return None
    return key, nonce, int(exp)

def _mime_for(name: str) -> str:
    n = name.lower()
    if n.endswith(".mp4"): return "video/mp4"
    if n.endswith(".webm"): return "video/webm"
    if n.endswith(".jpg") or n.endswith(".jpeg"): return "image/jpeg"
    if n.endswith(".png"): return "image/png"
    return "application/octet-stream"

async def watch_stream(request: Request, tok: str, ip: str):
    from app.config import settings as _s
    parsed = parse_watch_token(tok, ip)
    if not parsed: return None
    key, nonce, exp = parsed
    # nonce_use हटाया — browser <video> एक ही URL को metadata + range requests के लिए कई बार माँगता है;
    # सुरक्षा HMAC + IP + exp से पहले से है।

    # ---- local fallback (mp4 / jpg / कोई भी) ----
    fname = key.split("/")[-1]
    local_path = os.path.join("app", "media_local", fname)
    if os.path.exists(local_path):
        return FileResponse(local_path, media_type=_mime_for(fname),
                            headers={"Cache-Control": "private, no-store",
                                     "Accept-Ranges": "bytes"})

    # ---- R2 ----
    rng = request.headers.get("range")
    kwargs = {"Bucket": settings.r2_bucket, "Key": key}
    if rng: kwargs["Range"] = rng
    obj = _s3.get_object(**kwargs)
    def gen():
        for chunk in obj["Body"].iter_chunks(64 * 1024):
            yield chunk
    headers = {"Content-Type": obj.get("ContentType", _mime_for(fname)),
               "Cache-Control": "private, no-store", "Accept-Ranges": "bytes"}
    if "ContentRange" in obj: headers["Content-Range"] = obj["ContentRange"]
    if "ContentLength" in obj: headers["Content-Length"] = str(obj["ContentLength"])
    return StreamingResponse(gen(), status_code=206 if rng else 200, headers=headers)

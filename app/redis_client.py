import redis.asyncio as redis
from app.config import settings

r = redis.from_url(settings.redis_url, decode_responses=True)

async def allow(key: str, limit: int, ttl: int) -> bool:
    n = await r.incr(key)
    if n == 1: await r.expire(key, ttl)
    return n <= limit

async def subnet_blocked(subnet: str) -> bool:
    return bool(await r.get(f"blk:{subnet}"))

async def block_subnet(subnet: str, ttl: int) -> None:
    await r.setex(f"blk:{subnet}", ttl, "1")

async def nonce_use(nonce: str, ttl: int) -> bool:
    return bool(await r.set(f"nonce:{nonce}", "1", ex=ttl, nx=True))

async def ctr_allowed() -> bool:
    imp = int(await r.get("hourly:impressions") or 0)
    clk = int(await r.get("hourly:clicks") or 0)
    if imp < 200: return True
    return (clk / imp) < settings.ctr_cap

async def bump_impression():
    n = await r.incr("hourly:impressions")
    if n == 1: await r.expire("hourly:impressions", 3600)

async def bump_click():
    n = await r.incr("hourly:clicks")
    if n == 1: await r.expire("hourly:clicks", 3600)

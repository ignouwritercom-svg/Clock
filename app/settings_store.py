from sqlalchemy import text
from app.db import Session

CACHE_PREFIX = "app:setting:"

async def get_setting(key: str, default: str = "") -> str:
    from app.redis_client import r as redis
    ck = CACHE_PREFIX + key
    try:
        cached = await redis.get(ck)
        if cached is not None:
            return cached.decode() if isinstance(cached, (bytes, bytearray)) else str(cached)
    except Exception:
        pass
    val = default
    try:
        async with Session() as db:
            row = (await db.execute(text("SELECT value FROM app_settings WHERE key=:k"), {"k": key})).first()
        if row is not None:
            val = row[0] or ""
    except Exception:
        pass
    try:
        await redis.set(ck, val, ex=60)
    except Exception:
        pass
    return val

async def set_setting(key: str, value: str):
    from app.redis_client import r as redis
    async with Session() as db:
        await db.execute(text(
            "INSERT INTO app_settings (key, value, updated_at) VALUES (:k, :v, now()) "
            "ON CONFLICT (key) DO UPDATE SET value=EXCLUDED.value, updated_at=now()"
        ), {"k": key, "v": value})
        await db.commit()
    try:
        await redis.delete(CACHE_PREFIX + key)
    except Exception:
        pass

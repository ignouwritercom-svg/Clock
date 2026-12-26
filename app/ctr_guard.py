# language: Python, file: app/ctr_guard.py
import time
from app.config import settings
from app.redis_client import r as redis

OFF_KEY = "autopause:off"
WIN_SEC = int(getattr(settings, "autopause_window_sec", 600))   # 10 मिनट
IMP_KEY = "ctr:win:imp"
CLK_KEY = "ctr:win:clk"

async def _bump(key: str):
    """window counter बढ़ाओ और पहली बार पर TTL सेट करो।"""
    v = await redis.incr(key)
    if v == 1:
        await redis.expire(key, WIN_SEC)
    return v

async def record_impression():
    await _bump(IMP_KEY)
    await _evaluate()

async def record_click():
    await _bump(CLK_KEY)
    await _evaluate()

async def _evaluate():
    imp = int(await redis.get(IMP_KEY) or 0)
    clk = int(await redis.get(CLK_KEY) or 0)
    ctr = (clk / imp) if imp else 0.0

    high = getattr(settings, "autopause_ctr_high", 0.10)
    low  = getattr(settings, "autopause_ctr_low", 0.07)
    off_ttl = getattr(settings, "autopause_off_ttl", 600)
    min_imp = getattr(settings, "autopause_min_impressions", 20)

    if imp >= min_imp:
        if ctr >= high:
            await redis.set(OFF_KEY, "1", ex=off_ttl)
        elif ctr <= low:
            await redis.delete(OFF_KEY)
    return ctr

async def maybe_update_autopause_flag():
    """पुराने API से compatibility — counters बढ़ाए बिना सिर्फ evaluate."""
    return await _evaluate()

async def autopause_enabled() -> bool:
    return not bool(await redis.get(OFF_KEY))

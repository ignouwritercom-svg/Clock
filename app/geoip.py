import functools, geoip2.database
from app.config import settings

DATACENTER_ASNS = {
    16509, 14618, 15169, 396982, 24940, 14061, 13335,
    8075, 20940, 16625, 54113, 19551, 32244, 36352,
    9009, 212238, 60068, 16276, 51167, 49981, 28753,
}

@functools.lru_cache(maxsize=16384)
def asn_for(ip: str):
    try:
        with geoip2.database.Reader(settings.geoip_db) as r:
            return r.asn(ip).autonomous_system_number
    except Exception:
        return None

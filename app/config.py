from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    database_url: str = "postgresql+asyncpg://app:app@db:5432/app"
    redis_url: str = "redis://redis:6379/0"
    geoip_db: str = "/app/GeoLite2-ASN.mmdb"
    cf_secret_header: str = "X-Origin-Auth"
    cf_secret_value: str = "CHANGE_ME_RANDOM_32"
    gate_domain: str = "https://gate.example.com"
    decoy_url: str = "https://www.msn.com/"
    sid_secret: str = "CHANGE_ME_JWT_SECRET_32"
    sid_ttl: int = 21600
    main_domain: str = "https://main.example.com"
    sidb_secret: str = "CHANGE_ME_JWT_B_SECRET_32"
    sidb_ttl: int = 1800
    redirect_ttl: int = 30
    watch_secret: str = "CHANGE_ME_WATCH_HMAC_32"
    watch_ttl: int = 300
    r2_endpoint: str = "https://example.r2.cloudflarestorage.com"
    r2_bucket: str = "media-private"
    r2_access_key: str = "testkey"
    r2_secret_key: str = "testsecret"
    adsense_client: str = "ca-pub-0000000000000000"
    adsense_slot_blog: str = "1111111111"
    adx_network: str = "/1234567"
    adx_unit_video: str = "video_overlay"
    adx_unit_grid1: str = "/1234567/grid1"
    adx_unit_grid2: str = "/1234567/grid2"
    approved_at_ts: int = 0
    fail_block_threshold: int = 5
    fail_block_ttl: int = 86400
    ctr_cap: float = 0.025
    turnstile_secret: str = "CHANGE_ME_TURNSTILE"
    turnstile_site_key: str = "CHANGE_ME_SITEKEY"
    local_preview: bool = True
    autopause_ctr_high: float = 0.10
    autopause_ctr_low: float = 0.07
    autopause_off_ttl: int = 600
    autopause_min_impressions: int = 20
    autopause_window_sec: int = 600
    autopause_ms: int = 4000
    ivt_warn_pct: float = 0.05
    class Config:
        env_file = ".env"

settings = Settings()

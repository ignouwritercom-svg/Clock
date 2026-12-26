from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from sqlalchemy import String, Integer, Text, DateTime, func, select
from app.config import settings

engine = create_async_engine(settings.database_url, pool_size=10, max_overflow=20)
Session = async_sessionmaker(engine, expire_on_commit=False, class_=AsyncSession)

class Base(DeclarativeBase): pass

class Article(Base):
    __tablename__ = "articles"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    slug: Mapped[str] = mapped_column(String(128), unique=True, index=True)
    title: Mapped[str] = mapped_column(String(255))
    description: Mapped[str] = mapped_column(String(255), default="")
    body_html: Mapped[str] = mapped_column(Text)
    created_at: Mapped[str] = mapped_column(DateTime(timezone=True), server_default=func.now())

class Video(Base):
    __tablename__ = "videos"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    slug: Mapped[str] = mapped_column(String(128), unique=True, index=True)
    title: Mapped[str] = mapped_column(String(255))
    media_key: Mapped[str] = mapped_column(String(255))
    poster_key: Mapped[str] = mapped_column(String(255))
    aliases: Mapped[str] = mapped_column(Text, default="")
    created_at: Mapped[str] = mapped_column(DateTime(timezone=True), server_default=func.now())

class ClickLog(Base):
    __tablename__ = "click_logs"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    sid: Mapped[str] = mapped_column(String(64), index=True)
    video_slug: Mapped[str] = mapped_column(String(128))
    x: Mapped[int] = mapped_column(Integer)
    y: Mapped[int] = mapped_column(Integer)
    ts: Mapped[str] = mapped_column(DateTime(timezone=True), server_default=func.now())

async def find_video(db, slug: str):
    v = (await db.execute(select(Video).where(Video.slug == slug))).scalar_one_or_none()
    if v: return v
    all_v = (await db.execute(select(Video))).scalars().all()
    for v in all_v:
        if slug in [a.strip() for a in (v.aliases or "").split(",") if a.strip()]:
            return v
    return None

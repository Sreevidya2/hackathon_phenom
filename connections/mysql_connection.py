"""MySQL connection helpers using SQLAlchemy and PyMySQL."""

from urllib.parse import quote_plus

from sqlalchemy import create_engine
from sqlalchemy.engine import Engine

from config.database_config import DatabaseSettings


def create_mysql_engine(settings: DatabaseSettings) -> Engine:
    if not settings.user:
        raise ValueError("MySQL user is required")
    if not settings.database:
        raise ValueError("MySQL database is required")

    url = (
        f"mysql+pymysql://{quote_plus(settings.user)}:{quote_plus(settings.password)}@"
        f"{settings.host}:{settings.port}/{quote_plus(settings.database)}"
        "?charset=utf8mb4"
    )
    return create_engine(url, pool_pre_ping=True)


def close_engine(engine: Engine | None) -> None:
    if engine is not None:
        engine.dispose()

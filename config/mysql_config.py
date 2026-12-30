import os
from urllib.parse import quote_plus

from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()
HOST = os.getenv("DB_HOST", "127.0.0.1")
PORT = int(os.getenv("DB_PORT", "3307"))
USER = os.getenv("DB_USER", "")
PASSWORD = os.getenv("DB_PASSWORD", "")
SOURCE_DB = os.getenv("SOURCE_DB", "hr_source")
TARGET_DB = os.getenv("TARGET_DB", "hr_target")


def engine(database: str):
    if not USER:
        raise ValueError("DB_USER is required")
    url = (
        f"mysql+pymysql://{quote_plus(USER)}:{quote_plus(PASSWORD)}@"
        f"{HOST}:{PORT}/{quote_plus(database)}?charset=utf8mb4"
    )
    return create_engine(url, pool_pre_ping=True)

source_engine = engine(SOURCE_DB)
target_engine = engine(TARGET_DB)

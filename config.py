import os
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()
HOST = os.getenv('DB_HOST', '127.0.0.1')
PORT = int(os.getenv('DB_PORT', '3307'))
USER = os.getenv('DB_USER', 'root')
PASSWORD = os.getenv('DB_PASSWORD', 'root123')
SOURCE_DB = os.getenv('SOURCE_DB', 'hr_source')
TARGET_DB = os.getenv('TARGET_DB', 'hr_target')

def engine(database: str):
    url = f"mysql+pymysql://{USER}:{PASSWORD}@{HOST}:{PORT}/{database}?charset=utf8mb4"
    return create_engine(url, pool_pre_ping=True)

source_engine = engine(SOURCE_DB)
target_engine = engine(TARGET_DB)

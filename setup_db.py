from pathlib import Path
from sqlalchemy import create_engine, text
from config import HOST, PORT, USER, PASSWORD

base = Path(__file__).parent
server = create_engine(f'mysql+pymysql://{USER}:{PASSWORD}@{HOST}:{PORT}/?charset=utf8mb4')
with server.begin() as conn:
    conn.execute(text('CREATE DATABASE IF NOT EXISTS hr_source'))
    conn.execute(text('CREATE DATABASE IF NOT EXISTS hr_target'))
for db, script in [('hr_source', '01_source_schema.sql'), ('hr_target', '02_target_schema.sql')]:
    sql = (base / 'sql' / script).read_text()
    db_engine = create_engine(f'mysql+pymysql://{USER}:{PASSWORD}@{HOST}:{PORT}/{db}?charset=utf8mb4')
    # Execute statements individually; schema files contain simple CREATE TABLE statements.
    with db_engine.begin() as conn:
        for statement in sql.split(';'):
            statement = statement.strip()
            if statement and not statement.upper().startswith('USE '):
                conn.execute(text(statement))
print('Databases and tables created: hr_source, hr_target')

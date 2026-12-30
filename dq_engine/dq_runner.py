import pandas as pd
from sqlalchemy import text

from config import target_engine
from dq_engine.null_check import check_null_values
from dq_engine.datatype_check import check_datatypes

TABLES = [
    "candidates",
    "jobs",
    "job_applications",
    "interviews",
    "offers"
]

def run_dq_checks():
    null_results = []
    datatype_results = []

    for table in TABLES:

        query = text(
            f"SELECT * FROM hr_target_db.`{table}`"
        )

        df = pd.read_sql(query, target_engine)

        null_results.append(
            check_null_values(table, df)
        )

        datatype_results.append(
            check_datatypes(target_engine, table)
        )

    null_report = pd.concat(null_results, ignore_index=True)
    datatype_report = pd.concat(datatype_results, ignore_index=True)

    return null_report, datatype_report
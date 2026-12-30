import pandas as pd
from sqlalchemy import text

EXPECTED_TYPES = {
    "candidates": {
        "candidate_id": "bigint",
        "first_name": "varchar",
        "last_name": "varchar",
        "email": "varchar",
        "date_of_birth": "date",
        "total_experience_years": "decimal"
    },
    "jobs": {
        "job_id": "bigint",
        "job_title": "varchar",
        "opened_date": "date",
        "min_salary": "decimal"
    },
    "job_applications": {
        "application_id": "bigint",
        "candidate_id": "bigint",
        "application_date": "date",
        "application_status": "varchar"
    },
    "interviews": {
        "interview_id": "bigint",
        "scheduled_at": "datetime",
        "score": "decimal"
    },
    "offers": {
        "offer_id": "bigint",
        "offered_ctc": "decimal",
        "offer_date": "date"
    }
}

def check_datatypes(engine, table_name):
    query = text("""
        SELECT COLUMN_NAME, DATA_TYPE
        FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = 'hr_target_db'
          AND TABLE_NAME = :table_name
    """)

    actual_df = pd.read_sql(
        query,
        engine,
        params={"table_name": table_name}
    )

    expected = EXPECTED_TYPES.get(table_name, {})
    results = []

    for column, expected_type in expected.items():
        actual_row = actual_df[
            actual_df["COLUMN_NAME"] == column
        ]

        if actual_row.empty:
            actual_type = "MISSING"
            status = "FAIL"
        else:
            actual_type = actual_row.iloc[0]["DATA_TYPE"].lower()
            status = (
                "PASS"
                if actual_type == expected_type
                else "FAIL"
            )

        results.append({
            "table_name": table_name,
            "column_name": column,
            "expected_type": expected_type,
            "actual_type": actual_type,
            "status": status
        })

    return pd.DataFrame(results)
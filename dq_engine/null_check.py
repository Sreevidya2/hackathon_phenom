import pandas as pd

# Business-required fields for DQ validation.
# Add or remove columns based on business requirements.
REQUIRED_COLUMNS = {
    "candidates": ["candidate_id", "first_name", "last_name", "email", "phone"],
    "jobs": ["job_id", "job_title", "department"],
    "job_applications": ["application_id", "candidate_id", "job_id"],
    "interviews": ["interview_id", "application_id"],
    "offers": ["offer_id", "application_id", "offered_ctc"]
}

def check_null_values(table_name, df):
    results = []
    required_columns = REQUIRED_COLUMNS.get(table_name, [])

    for column in df.columns:
        null_count = int(df[column].isna().sum())

        if column in required_columns and null_count > 0:
            status = "FAIL"
        else:
            status = "PASS"

        results.append({
            "table_name": table_name,
            "column_name": column,
            "total_records": len(df),
            "null_count": null_count,
            "required_column": column in required_columns,
            "status": status
        })

    return pd.DataFrame(results)
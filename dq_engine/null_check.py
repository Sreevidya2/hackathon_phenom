
import pandas as pd


def check_null_values(df: pd.DataFrame) -> pd.DataFrame:
    """
    Check null values across all columns in a DataFrame.
    """

    total_records = len(df)

    results = []

    for column in df.columns:

        null_count = int(df[column].isna().sum())

        null_percentage = (
            (null_count / total_records) * 100
            if total_records > 0
            else 0
        )

        status = "FAIL" if null_count > 0 else "PASS"

        results.append({
            "column_name": column,
            "total_records": total_records,
            "null_count": null_count,
            "null_percentage": round(null_percentage, 2),
            "status": status
        })

    return pd.DataFrame(results)

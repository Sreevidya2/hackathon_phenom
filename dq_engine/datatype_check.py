import pandas as pd


def check_data_types(df: pd.DataFrame, expected_schema: dict) -> pd.DataFrame:
    """
    Validate actual DataFrame datatypes against expected datatypes.
    """

    results = []

    for column, expected_type in expected_schema.items():

        # Check whether expected column exists
        if column not in df.columns:
            results.append({
                "column_name": column,
                "expected_datatype": expected_type,
                "actual_datatype": "COLUMN NOT FOUND",
                "status": "FAIL"
            })
            continue

        # Get actual datatype
        actual_type = str(df[column].dtype)

        # Compare expected and actual datatypes
        status = (
            "PASS"
            if actual_type == expected_type
            else "FAIL"
        )

        results.append({
            "column_name": column,
            "expected_datatype": expected_type,
            "actual_datatype": actual_type,
            "status": status
        })

    return pd.DataFrame(results)
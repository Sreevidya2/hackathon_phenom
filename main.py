"""Run the project's MySQL reconciliation or central data-quality checks."""

from datetime import datetime
import argparse
import json
from pathlib import Path

import pandas as pd
from sqlalchemy import text

from config import source_engine, target_engine
from dq_engine.dq_runner import run_dq_checks


OUT = Path("reports")
OUT.mkdir(exist_ok=True)
KEYS = {
    "candidates": "candidate_id",
    "jobs": "job_id",
    "applications": "application_id",
    "interviews": "interview_id",
    "offers": "offer_id",
}
STATUS_MAP = {
    "Applied": "APPLIED",
    "Screening": "IN_PROGRESS",
    "Interview": "INTERVIEW",
    "Rejected": "REJECTED",
    "Selected": "SELECTED",
}


def load_table(engine, table):
    return pd.read_sql(text(f"SELECT * FROM `{table}`"), engine)


def normalize_source(table, frame):
    frame = frame.copy()
    if table == "candidates" and "email" in frame.columns:
        frame["email"] = frame["email"].astype("string").str.strip().str.lower()
    if table == "applications" and "application_status" in frame.columns:
        frame["application_status"] = frame["application_status"].map(STATUS_MAP).fillna(
            frame["application_status"]
        )
    return frame


def clean_value(value):
    if pd.isna(value):
        return None
    if hasattr(value, "to_pydatetime"):
        return value.to_pydatetime().isoformat(sep=" ")
    if hasattr(value, "isoformat"):
        return value.isoformat()
    if hasattr(value, "item"):
        return value.item()
    return value


def reconcile_table(table, key):
    source = normalize_source(table, load_table(source_engine, table))
    target = load_table(target_engine, table)
    issues = []

    if source.columns.tolist() != target.columns.tolist():
        issues.append({
            "table_name": table,
            "record_key": "TABLE",
            "column_name": "SCHEMA",
            "source_value": str(source.columns.tolist()),
            "target_value": str(target.columns.tolist()),
            "issue_type": "SCHEMA_MISMATCH",
        })

    for label, frame in (("SOURCE", source), ("TARGET", target)):
        duplicates = frame[frame.duplicated(key, keep=False)]
        for _, row in duplicates.iterrows():
            issues.append({
                "table_name": table,
                "record_key": str(row[key]),
                "column_name": key,
                "source_value": label,
                "target_value": label,
                "issue_type": f"DUPLICATE_KEY_{label}",
            })

    source_by_key = source.drop_duplicates(key).set_index(key, drop=False)
    target_by_key = target.drop_duplicates(key).set_index(key, drop=False)
    source_keys = set(source_by_key.index)
    target_keys = set(target_by_key.index)

    for missing in sorted(source_keys - target_keys):
        issues.append({
            "table_name": table,
            "record_key": str(missing),
            "column_name": "*",
            "source_value": "PRESENT",
            "target_value": "MISSING",
            "issue_type": "MISSING_IN_TARGET",
        })
    for unexpected in sorted(target_keys - source_keys):
        issues.append({
            "table_name": table,
            "record_key": str(unexpected),
            "column_name": "*",
            "source_value": "MISSING",
            "target_value": "PRESENT",
            "issue_type": "EXTRA_IN_TARGET",
        })

    for record_key in sorted(source_keys & target_keys):
        for column in source.columns:
            if column == key or column not in target.columns:
                continue
            source_value = clean_value(source_by_key.loc[record_key, column])
            target_value = clean_value(target_by_key.loc[record_key, column])
            if source_value != target_value:
                issues.append({
                    "table_name": table,
                    "record_key": str(record_key),
                    "column_name": column,
                    "source_value": str(source_value),
                    "target_value": str(target_value),
                    "issue_type": "VALUE_MISMATCH",
                })

    summary = {
        "table": table,
        "source_count": len(source),
        "target_count": len(target),
        "matched_keys": len(source_keys & target_keys),
        "missing_in_target": len(source_keys - target_keys),
        "extra_in_target": len(target_keys - source_keys),
    }
    return issues, summary


def run_reconciliation():
    all_issues = []
    summaries = []
    for table, key in KEYS.items():
        issues, summary = reconcile_table(table, key)
        all_issues.extend(issues)
        summaries.append(summary)

    null_report, datatype_report = run_dq_checks()
    null_report.to_csv(OUT / "null_check_report.csv", index=False)
    datatype_report.to_csv(OUT / "datatype_check_report.csv", index=False)
    null_failures = int((null_report["status"] == "FAIL").sum())
    datatype_failures = int((datatype_report["status"] == "FAIL").sum())
    print("\n=== DATA QUALITY SUMMARY ===")
    print("NULL check failures:", null_failures)
    print("Datatype check failures:", datatype_failures)
    print("Total DQ failures:", null_failures + datatype_failures)

    issues_frame = pd.DataFrame(all_issues, columns=[
        "table_name", "record_key", "column_name", "source_value", "target_value", "issue_type"
    ])
    summary_frame = pd.DataFrame(summaries)
    metrics = {
        "run_timestamp": datetime.now().isoformat(timespec="seconds"),
        "source_records": int(summary_frame.source_count.sum()),
        "target_records": int(summary_frame.target_count.sum()),
        "total_exceptions": len(issues_frame),
        "tables_checked": len(KEYS),
        "status": "PASS" if issues_frame.empty else "FAIL",
    }

    issues_frame.to_csv(OUT / "reconciliation_exceptions.csv", index=False)
    summary_frame.to_csv(OUT / "table_summary.csv", index=False)
    (OUT / "run_summary.json").write_text(json.dumps(metrics, indent=2), encoding="utf-8")

    print("\n=== RECONCILIATION SUMMARY ===")
    print(summary_frame.to_string(index=False))
    print(json.dumps(metrics, indent=2))
    print(f"Exception detail: {OUT / 'reconciliation_exceptions.csv'}")
    return metrics


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--data-quality",
        action="store_true",
        help="Run the central accuracy, uniqueness, and freshness validations instead",
    )
    args = parser.parse_args()

    if args.data_quality:
        from data_quality import run_data_quality

        report = run_data_quality()
        print("\nConsolidated data-quality report:")
        print(json.dumps(report, indent=2, default=str))
        return 0 if report["execution_status"] == "SUCCESS" and report["overall_quality_status"] == "PASS" else 1

    metrics = run_reconciliation()
    return 0 if metrics["status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())

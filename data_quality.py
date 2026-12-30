"""Central Python data-quality validation framework."""

from datetime import datetime, timezone
from decimal import Decimal, InvalidOperation
from pathlib import Path
import json
import re
import time
import uuid

from sqlalchemy import text

from config.database_config import load_config
from connections.mysql_connection import close_engine, create_mysql_engine


SQL_ROOT = Path(__file__).resolve().parent / "sql"
IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_$]*$")


def validate_identifier(identifier: str) -> str:
    if not isinstance(identifier, str) or not identifier:
        raise ValueError("Identifier must be a non-empty string")
    if not IDENTIFIER.fullmatch(identifier):
        raise ValueError(f"Unsafe SQL identifier: {identifier!r}")
    return identifier


def quote_table(table: str) -> str:
    parts = table.split(".")
    if len(parts) not in (1, 2):
        raise ValueError(f"Table must contain one or two identifier parts: {table!r}")
    return ".".join(f"`{validate_identifier(part)}`" for part in parts)


def quote_columns(columns) -> list[str]:
    return [f"`{validate_identifier(column)}`" for column in columns]


def load_sql(relative_path: str, replacements: dict[str, str]) -> str:
    sql = (SQL_ROOT / relative_path).read_text(encoding="utf-8")
    for placeholder, value in replacements.items():
        sql = sql.replace("{{" + placeholder + "}}", value)
    missing = re.findall(r"{{([A-Za-z0-9_]+)}}", sql)
    if missing:
        raise ValueError(f"Missing SQL template replacements: {missing}")
    return sql.strip()


def normalize_value(value):
    if value is None:
        return None
    if isinstance(value, Decimal):
        return value
    if hasattr(value, "isoformat"):
        return value.isoformat()
    try:
        return Decimal(str(value).strip())
    except (InvalidOperation, AttributeError, ValueError):
        return str(value).strip()


def parse_timestamp(value):
    if value is None:
        return None
    if isinstance(value, datetime):
        parsed = value
    else:
        text_value = str(value).strip()
        if not text_value:
            return None
        parsed = datetime.fromisoformat(text_value.replace("Z", "+00:00"))
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.astimezone(timezone.utc)


def _row_key(row, key_columns):
    return tuple(row[column] for column in key_columns)


def _fetch_key_counts(connection, table, key_columns):
    key_sql = ", ".join(quote_columns(key_columns))
    sql = load_sql("accuracy/source_keys.sql", {
        "TABLE": quote_table(table),
        "KEY_COLUMNS": key_sql,
    })
    with connection.begin():
        rows = connection.execute(text(sql)).mappings().all()
    return {_row_key(row, key_columns): int(row["occurrence_count"])
            for row in rows}


def _fetch_record_count(connection, table):
    sql = load_sql("accuracy/source_counts.sql", {"TABLE": quote_table(table)})
    with connection.begin():
        return int(connection.execute(text(sql)).scalar_one())


def _fetch_rows_for_keys(connection, table, key_columns, comparison_columns, keys):
    if not keys:
        return {}

    quoted_keys = quote_columns(key_columns)
    predicates = []
    parameters = {}
    for index, key in enumerate(keys):
        key_predicates = []
        for column_index, value in enumerate(key):
            parameter_name = f"k{index}_{column_index}"
            key_predicates.append(f"{quoted_keys[column_index]} = :{parameter_name}")
            parameters[parameter_name] = value
        predicates.append("(" + " AND ".join(key_predicates) + ")")

    selected = quote_columns(key_columns + comparison_columns)
    sql = load_sql("accuracy/rows_for_keys.sql", {
        "TABLE": quote_table(table),
        "KEY_COLUMNS": ", ".join(selected[:len(key_columns)]),
        "COMPARISON_COLUMNS": ", ".join(selected[len(key_columns):]),
        "KEY_PREDICATE": " OR ".join(predicates),
    })
    with connection.begin():
        rows = connection.execute(text(sql), parameters).mappings().all()
    return {_row_key(row, key_columns): row for row in rows}


def accuracy_check(source_connection, destination_connection, source_table: str,
                   destination_table: str, business_keys: list[str],
                   comparison_columns: list[str]) -> dict:
    """Compare source and destination records using SQL and composite business keys."""
    for column in business_keys + comparison_columns:
        validate_identifier(column)

    source_counts = _fetch_key_counts(source_connection, source_table, business_keys)
    destination_counts = _fetch_key_counts(destination_connection, destination_table, business_keys)
    source_count = _fetch_record_count(source_connection, source_table)
    destination_count = _fetch_record_count(destination_connection, destination_table)

    source_keys = set(source_counts)
    destination_keys = set(destination_counts)
    missing = sorted(source_keys - destination_keys)
    unexpected = sorted(destination_keys - source_keys)
    common_unique = sorted(
        key for key in source_keys & destination_keys
        if source_counts[key] == 1 and destination_counts[key] == 1
    )

    source_rows = _fetch_rows_for_keys(
        source_connection, source_table, business_keys, comparison_columns, common_unique
    )
    destination_rows = _fetch_rows_for_keys(
        destination_connection, destination_table, business_keys, comparison_columns, common_unique
    )

    mismatches = []
    mismatched_keys = set()
    for key in common_unique:
        source_row = source_rows[key]
        destination_row = destination_rows[key]
        for column in comparison_columns:
            source_value = normalize_value(source_row[column])
            destination_value = normalize_value(destination_row[column])
            if source_value != destination_value:
                mismatched_keys.add(key)
                mismatches.append({
                    "key": dict(zip(business_keys, key)),
                    "column": column,
                    "source": source_value,
                    "destination": destination_value,
                })

    failed_records = len(missing) + len(unexpected) + len(mismatches)
    return {
        "passed": failed_records == 0,
        "total_records_checked": source_count + destination_count,
        "failed_records": failed_records,
        "source_count": source_count,
        "destination_count": destination_count,
        "matched_count": len(common_unique) - len(mismatched_keys),
        "missing_count": len(missing),
        "unexpected_count": len(unexpected),
        "mismatch_count": len(mismatches),
        "missing_records": [dict(zip(business_keys, key)) for key in missing],
        "unexpected_records": [dict(zip(business_keys, key)) for key in unexpected],
        "mismatches": mismatches,
        "duplicate_source_keys": [
            {"key": dict(zip(business_keys, key)), "occurrence_count": count}
            for key, count in source_counts.items() if count > 1
        ],
        "duplicate_destination_keys": [
            {"key": dict(zip(business_keys, key)), "occurrence_count": count}
            for key, count in destination_counts.items() if count > 1
        ],
    }


def uniqueness_check(source_connection, destination_connection, source_table: str,
                     destination_table: str, business_keys: list[str]) -> dict:
    """Identify duplicate business keys separately in source and destination tables."""
    for column in business_keys:
        validate_identifier(column)

    key_sql = ", ".join(quote_columns(business_keys))
    duplicates = {}
    total_records_checked = 0

    for dataset_name, connection, table in (
        ("source", source_connection, source_table),
        ("destination", destination_connection, destination_table),
    ):
        sql = load_sql("uniqueness/duplicates.sql", {
            "TABLE": quote_table(table),
            "KEY_COLUMNS": key_sql,
        })
        with connection.begin():
            rows = connection.execute(text(sql)).mappings().all()

        duplicate_rows = []
        for row in rows:
            key = tuple(row[column] for column in business_keys)
            duplicate_rows.append({
                "key": dict(zip(business_keys, key)),
                "occurrence_count": int(row["occurrence_count"]),
            })
        duplicates[dataset_name] = duplicate_rows
        total_records_checked += _fetch_record_count(connection, table)

    duplicate_key_count = sum(len(items) for items in duplicates.values())
    return {
        "passed": duplicate_key_count == 0,
        "total_records_checked": total_records_checked,
        "failed_records": duplicate_key_count,
        "duplicate_key_count": duplicate_key_count,
        "source_duplicate_keys": duplicates["source"],
        "destination_duplicate_keys": duplicates["destination"],
        "duplicates": duplicates,
    }


def freshness_check(source_connection, source_table: str, freshness_column: str,
                    freshness_sla_hours: float, now=None) -> dict:
    """Check source freshness using the latest valid timestamp."""
    validate_identifier(freshness_column)
    sql = load_sql("freshness/source_freshness.sql", {
        "TABLE": quote_table(source_table),
        "TIMESTAMP_COLUMN": quote_columns([freshness_column])[0],
    })
    with source_connection.begin():
        row = source_connection.execute(text(sql)).mappings().one()

    total_rows = int(row["total_rows"])
    null_timestamps = int(row["null_timestamps"] or 0)
    invalid_timestamps = int(row["invalid_timestamps"] or 0)

    if total_rows == 0:
        return {
            "passed": False,
            "total_records_checked": 0,
            "failed_records": 1,
            "reason": "Source table is empty",
            "latest_timestamp": None,
            "age_hours": None,
            "invalid_timestamps": 0,
            "null_timestamps": 0,
        }

    try:
        latest = parse_timestamp(row["latest_timestamp"])
    except (TypeError, ValueError):
        latest = None

    if latest is None:
        return {
            "passed": False,
            "total_records_checked": total_rows,
            "failed_records": 1,
            "reason": "No valid source timestamps found",
            "latest_timestamp": None,
            "age_hours": None,
            "invalid_timestamps": invalid_timestamps,
            "null_timestamps": null_timestamps,
        }

    current_time = now or datetime.now(timezone.utc)
    if current_time.tzinfo is None:
        current_time = current_time.replace(tzinfo=timezone.utc)
    current_time = current_time.astimezone(timezone.utc)
    age_hours = (current_time - latest).total_seconds() / 3600
    bad_timestamp_count = null_timestamps + invalid_timestamps
    passed = age_hours >= 0 and age_hours <= freshness_sla_hours and bad_timestamp_count == 0

    return {
        "passed": passed,
        "total_records_checked": total_rows,
        "failed_records": 0 if passed else 1,
        "reason": None if passed else "Timestamp is stale, in the future, NULL, or invalid",
        "latest_timestamp": latest.isoformat(),
        "age_hours": round(age_hours, 2),
        "freshness_sla_hours": freshness_sla_hours,
        "invalid_timestamps": invalid_timestamps,
        "null_timestamps": null_timestamps,
    }


def generate_report(execution_id: str, source_table: str, destination_table: str,
                    checks: dict, execution_status: str = "SUCCESS") -> dict:
    """Generate consolidated report and operational records for existing schemas."""
    enabled_failures = [
        name for name, result in checks.items()
        if not result.get("disabled", False) and not result["passed"]
    ]
    overall_status = "FAIL" if enabled_failures else "PASS"

    print("\n| Validation | Status | Failed Records |")
    print("|---|---|---|")
    for name in ("Accuracy", "Uniqueness", "Source Freshness"):
        result = checks[name]
        print(f"| {name} | {'PASS' if result['passed'] else 'FAIL'} | {result['failed_records']} |")
    print(f"Overall data quality status: {overall_status}")
    print(f"Script execution status: {execution_status}")

    balance = []
    audit = []
    logs = []
    errors = []

    for name, result in checks.items():
        status = "PASS" if result.get("passed") else "FAIL"
        failed_records = result.get("failed_records", 0)
        total_records = result.get("total_records_checked", 0)
        balance.append({
            "run_id": execution_id,
            "source_table": source_table,
            "target_table": destination_table,
            "validation_type": name.upper(),
            "source_value": str(total_records),
            "target_value": str(failed_records),
            "difference_value": str(failed_records),
            "balance_status": "MATCH" if status == "PASS" else "MISMATCH",
        })
        audit.append({
            "run_id": execution_id,
            "event_type": "VALIDATE",
            "Pipeline_Name": f"{source_table}->{destination_table}",
            "action": name,
            "event_status": "SUCCESS" if status == "PASS" else "FAILED",
            "remarks": json.dumps(result, default=str),
        })
        logs.append({
            "run_id": execution_id,
            "pipeline_name": "data-quality-validation",
            "activity_name": name,
            "log_level": "INFO" if status == "PASS" else "WARN",
            "log_message": f"Validation {status}",
            "duration_seconds": result.get("duration_seconds", 0),
            "records_processed": total_records,
        })
        if status == "FAIL" and not result.get("disabled", False):
            errors.append({
                "run_id": execution_id,
                "record_key": None,
                "source_name": source_table,
                "target_name": destination_table,
                "error_type": "DATA_QUALITY",
                "error_code": f"{name.upper()}_FAILURE",
                "error_message": json.dumps(result, default=str),
                "severity": "MEDIUM",
                "resolution_status": "OPEN",
            })

    return {
        "execution_id": execution_id,
        "execution_status": execution_status,
        "overall_quality_status": overall_status,
        "checks": checks,
        "operational_records": {
            "balance": balance,
            "audit": audit,
            "logging": logs,
            "error": errors,
        },
    }


def run_data_quality(config=None):
    """Load configuration, run enabled checks, and safely close database connections."""
    config = config or load_config()
    execution_id = str(uuid.uuid4())
    source_engine = None
    destination_engine = None

    try:
        source_engine = create_mysql_engine(config.source)
        destination_engine = create_mysql_engine(config.destination)

        with source_engine.connect() as source_connection, destination_engine.connect() as destination_connection:
            checks = {}

            if config.accuracy_enabled:
                started = time.perf_counter()
                result = accuracy_check(
                    source_connection, destination_connection,
                    config.source_table, config.destination_table,
                    config.business_keys, config.comparison_columns,
                )
                result["duration_seconds"] = round(time.perf_counter() - started, 6)
            else:
                result = {"passed": True, "disabled": True, "total_records_checked": 0,
                          "failed_records": 0, "duration_seconds": 0}
            checks["Accuracy"] = result

            if config.uniqueness_enabled:
                started = time.perf_counter()
                result = uniqueness_check(
                    source_connection, destination_connection,
                    config.source_table, config.destination_table,
                    config.business_keys,
                )
                result["duration_seconds"] = round(time.perf_counter() - started, 6)
            else:
                result = {"passed": True, "disabled": True, "total_records_checked": 0,
                          "failed_records": 0, "duration_seconds": 0}
            checks["Uniqueness"] = result

            if config.freshness_enabled:
                started = time.perf_counter()
                result = freshness_check(
                    source_connection, config.source_table,
                    config.freshness_column, config.freshness_sla_hours,
                )
                result["duration_seconds"] = round(time.perf_counter() - started, 6)
            else:
                result = {"passed": True, "disabled": True, "total_records_checked": 0,
                          "failed_records": 0, "duration_seconds": 0}
            checks["Source Freshness"] = result

            return generate_report(
                execution_id,
                config.source_table,
                config.destination_table,
                checks,
                "SUCCESS",
            )

    except Exception as exc:
        print(f"\nSCRIPT EXECUTION ERROR: {type(exc).__name__}: {exc}")
        print("Overall data quality status: FAIL")
        print("Script execution status: ERROR")
        error = {
            "passed": False,
            "execution_error": True,
            "failed_records": 0,
            "total_records_checked": 0,
            "error_type": type(exc).__name__,
            "error_message": str(exc),
        }
        return {
            "execution_id": execution_id,
            "execution_status": "ERROR",
            "overall_quality_status": "FAIL",
            "checks": {},
            "execution_error": error,
            "operational_records": {
                "balance": [],
                "audit": [{
                    "run_id": execution_id,
                    "event_type": "VALIDATE",
                    "Pipeline_Name": f"{config.source_table}->{config.destination_table}",
                    "action": "execute-data-quality",
                    "event_status": "FAILED",
                    "remarks": str(exc),
                }],
                "logging": [],
                "error": [{
                    "run_id": execution_id,
                    "source_name": config.source_table,
                    "target_name": config.destination_table,
                    "error_type": "SYSTEM",
                    "error_code": "EXECUTION_FAILURE",
                    "error_message": str(exc),
                    "severity": "CRITICAL",
                    "resolution_status": "OPEN",
                }],
            },
        }

    finally:
        close_engine(destination_engine)
        close_engine(source_engine)


if __name__ == "__main__":
    report = run_data_quality()
    print("\nConsolidated report JSON:")
    print(json.dumps(report, indent=2, default=str))
    raise SystemExit(0 if report["execution_status"] == "SUCCESS" and
                     report["overall_quality_status"] == "PASS" else 1)

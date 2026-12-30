import argparse
import json
import os
import sys
import uuid
from collections import defaultdict
from datetime import datetime, timezone

import pyodbc
import config


def get_connection():
    connection_string = (
        f"DRIVER={{{config.DRIVER}}};"
        f"SERVER={config.DB_HOST},{config.DB_PORT};"
        f"DATABASE={config.DB_NAME};"
        f"UID={config.DB_USERNAME};"
        f"PWD={config.DB_PASSWORD};"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
    )

    return pyodbc.connect(connection_string)


def load_routing(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def read_issues(conn, run_id, balance_table):
    # Table name comes from trusted local configuration; run_id is parameterized.
    query = f"""
        SELECT balance_id, run_id, source_table, target_table,
               validation_type, source_value, target_value,
               difference_value, balance_status, checked_at
        FROM {balance_table}
        WHERE run_id = ?
          AND UPPER(balance_status) IN ('MISMATCH', 'WARNING')
        ORDER BY balance_status, validation_type, source_table
    """
    cursor = conn.cursor()
    cursor.execute(query, run_id)
    columns = [column[0] for column in cursor.description]
    return [dict(zip(columns, row)) for row in cursor.fetchall()]


def recipients_for(issue, routing):
    validation_type = (issue.get("validation_type") or "").upper()
    recipients = routing.get("validation_type_recipients", {}).get(validation_type)
    if not recipients:
        recipients = routing.get("default_recipients", [])
    return recipients


def format_issue(issue):
    return (
        f"- Status: {issue.get('balance_status')} | "
        f"Validation: {issue.get('validation_type')} | "
        f"Source: {issue.get('source_table')} | "
        f"Target: {issue.get('target_table')} | "
        f"Source value: {issue.get('source_value')} | "
        f"Target value: {issue.get('target_value')} | "
        f"Difference: {issue.get('difference_value')}"
    )


def create_notification_rows(issues, routing, run_id):
    # Group by recipient so each recipient receives one consolidated alert per run.
    grouped = defaultdict(list)
    for issue in issues:
        for recipient in recipients_for(issue, routing):
            if recipient:
                grouped[recipient].append(issue)

    notifications = []
    for recipient, recipient_issues in grouped.items():
        has_mismatch = any(
            str(i.get("balance_status", "")).upper() == "MISMATCH"
            for i in recipient_issues
        )
        notification_type = "BALANCE_MISMATCH" if has_mismatch else "DQ_ALERT"
        severity = "HIGH" if has_mismatch else "MEDIUM"
        subject = f"Data Quality Alert - Run {run_id}"
        message = (
            f"DQ validation issues were found for run_id={run_id}.\n\n"
            + "\n".join(format_issue(i) for i in recipient_issues)
            + "\n\nPlease review the affected datasets and validation results."
        )
        notifications.append({
            "notification_id": str(uuid.uuid4()),
            "run_id": run_id,
            "notification_type": notification_type,
            "severity": severity,
            "recipient": recipient,
            "subject": subject,
            "message": message,
        })
    return notifications


def insert_pending_notifications(conn, notifications, notification_table):
    cursor = conn.cursor()
    for n in notifications:
        cursor.execute(
            f"""
            INSERT INTO {notification_table}
                (notification_id, run_id, notification_type, severity,
                 recipient, subject, message, channel, notification_status,
                 created_at, sent_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, SYSUTCDATETIME(), NULL)
            """,
            n["notification_id"], n["run_id"], n["notification_type"],
            n["severity"], n["recipient"], n["subject"], n["message"],
            "OTHER", "PENDING"
        )
    conn.commit()


def mark_notification_status(conn, notification_table, notification_id, status):
    cursor = conn.cursor()
    cursor.execute(
        f"""
        UPDATE {notification_table}
        SET notification_status = ?,
            sent_at = CASE WHEN ? = 'SENT' THEN SYSUTCDATETIME() ELSE sent_at END
        WHERE notification_id = ?
        """,
        status, status, notification_id
    )
    conn.commit()


def main():
    parser = argparse.ArgumentParser(
        description="Read DQ balance results for a run and generate notifications."
    )
    parser.add_argument("--run-id", required=True, help="Run ID provided by the DQ pipeline")
    parser.add_argument(
        "--routing",
        default="config/recipient_routing.json",
        help="Path to recipient routing JSON"
    )
    args = parser.parse_args()

    balance_table = os.environ.get("BALANCE_TABLE", "dbo.balance_table")
    notification_table = os.environ.get("NOTIFICATION_TABLE", "dbo.notification_table")
    routing = load_routing(args.routing)

    conn = None
    try:
        conn = get_connection()
        issues = read_issues(conn, args.run_id, balance_table)

        if not issues:
            print(f"No MISMATCH/WARNING results found for run_id={args.run_id}. No alert required.")
            return 0

        notifications = create_notification_rows(issues, routing, args.run_id)
        if not notifications:
            print("Issues were found, but no recipients were configured. No notifications created.")
            return 2

        # Persist first, then demonstrate delivery in the console.
        insert_pending_notifications(conn, notifications, notification_table)

        for n in notifications:
            print("\n" + "=" * 72)
            print("SIMULATED NOTIFICATION (console demo; no email/Teams message sent)")
            print(f"To: {n['recipient']}")
            print(f"Subject: {n['subject']}")
            print(n["message"])
            # In this local demo, SENT means the console simulation was displayed.
            # Replace this block with a real email/Teams sender before production use.
            mark_notification_status(conn, notification_table, n["notification_id"], "SENT")

        print(f"\nCreated {len(notifications)} notification record(s) for run_id={args.run_id}.")
        return 0

    except Exception as exc:
        print(f"Notification pipeline failed: {exc}", file=sys.stderr)
        return 1
    finally:
        if conn is not None:
            conn.close()



import argparse
import os

from send_notifications import process_run


def main():
    parser = argparse.ArgumentParser(
        description="Run the Data Quality Notification Pipeline"
    )

    parser.add_argument(
        "--run-id",
        default=os.getenv("RUN_ID", "RUN001"),
        help="Run ID produced by the DQ pipeline"
    )

    args = parser.parse_args()

    print("=" * 50)
    print("Starting Notification Pipeline")
    print(f"Run ID: {args.run_id}")
    print("=" * 50)

    process_run(args.run_id)

    print("Notification pipeline execution completed.")


if __name__ == "__main__":
    main()

if __name__ == "__main__":
    raise SystemExit(main())

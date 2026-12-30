
import os
import uuid
import smtplib
import pyodbc

from email.message import EmailMessage
from datetime import datetime


# 1. SQL Server connection
CONNECTION_STRING = (
    r"DRIVER={ODBC Driver 18 for SQL Server};"
    r"SERVER=YESWANTH_TEJA\MSSQLSERVER01;"
    r"DATABASE=my_db;"
    r"Trusted_Connection=yes;"
    r"TrustServerCertificate=yes;"
)


def get_issues(run_id):
    """Fetch mismatches and warnings for a specific run."""

    with pyodbc.connect(CONNECTION_STRING) as conn:
        cursor = conn.cursor()

        cursor.execute("""
            SELECT
                balance_id,
                source_table,
                target_table,
                validation_type,
                source_value,
                target_value,
                difference_value,
                balance_status
            FROM dbo.BalanceTable
            WHERE run_id = ?
              AND balance_status IN ('MISMATCH', 'WARNING')
            ORDER BY balance_id
        """, run_id)

        columns = [column[0] for column in cursor.description]
        return [
            dict(zip(columns, row))
            for row in cursor.fetchall()
        ]


def build_email(run_id, issues):
    """Create a readable email containing all issues."""

    lines = [
        f"Data quality report for run: {run_id}",
        f"Total issues detected: {len(issues)}",
        ""
    ]

    for issue in issues:
        lines.extend([
            f"Status: {issue['balance_status']}",
            f"Validation: {issue['validation_type']}",
            f"Source table: {issue['source_table']}",
            f"Target table: {issue['target_table']}",
            f"Source value: {issue['source_value']}",
            f"Target value: {issue['target_value']}",
            f"Difference: {issue['difference_value']}",
            "-" * 40
        ])

    return "\n".join(lines)


def send_email(subject, body):
    """Send email using Gmail SMTP."""

    sender = os.environ["SMTP_USERNAME"]
    recipient = os.environ["ALERT_TO"]

    message = EmailMessage()
    message["From"] = sender
    message["To"] = recipient
    message["Subject"] = subject
    message.set_content(body)

    with smtplib.SMTP("smtp.gmail.com", 587, timeout=30) as server:
        server.ehlo()
        server.starttls()
        server.ehlo()

        server.login(
            sender,
            os.environ["SMTP_PASSWORD"]
        )

        server.send_message(message)

    print(f"Email accepted by Gmail for {recipient}")


def save_notification(run_id, recipient, subject, body, status):
    """Store the notification result in SQL Server."""

    now = datetime.now()
    notification_id = str(uuid.uuid4())

    with pyodbc.connect(CONNECTION_STRING) as conn:
        cursor = conn.cursor()

        cursor.execute("""
            INSERT INTO dbo.NotificationTable
            (
                notification_id,
                run_id,
                notification_type,
                severity,
                recipient,
                subject,
                message,
                channel,
                notification_status,
                created_at,
                sent_at
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
            notification_id,
            run_id,
            "DQ_ALERT",
            "HIGH",
            recipient,
            subject,
            body,
            "EMAIL",
            status,
            now,
            now if status == "SENT" else None
        )

        conn.commit()


def main():
    # Test run ID
    run_id = "RUN001"

    recipient = os.environ["ALERT_TO"]
    subject = f"Data Quality Alert - {run_id}"

    issues = get_issues(run_id)

    if not issues:
        print(f"No mismatches or warnings found for {run_id}")
        return

    print(f"Found {len(issues)} issues for {run_id}")

    body = build_email(run_id, issues)

    try:
        send_email(subject, body)

    except Exception as error:
        print("Email sending failed:", error)

        save_notification(
            run_id,
            recipient,
            subject,
            body + f"\n\nEmail error: {error}",
            "FAILED"
        )
        return

    save_notification(
        run_id,
        recipient,
        subject,
        body,
        "SENT"
    )

    print("Notification status saved in SQL Server.")


if __name__ == "__main__":
    main()





def process_run(run_id):
    """Process DQ issues and send notifications for a specific run."""

    recipient = os.environ["ALERT_TO"]
    subject = f"Data Quality Alert - {run_id}"

    issues = get_issues(run_id)

    if not issues:
        print(f"No mismatches or warnings found for {run_id}.")
        return

    print(f"Found {len(issues)} issues for {run_id}.")

    body = build_email(run_id, issues)

    try:
        send_email(subject, body)

    except Exception as error:
        print(f"Email sending failed: {error}")

        try:
            save_notification(
                run_id,
                recipient,
                subject,
                body + f"\n\nEmail error: {error}",
                "FAILED"
            )
        except Exception as log_error:
            print(f"Could not save failure log: {log_error}")

        raise

    save_notification(
        run_id,
        recipient,
        subject,
        body,
        "SENT"
    )

    print("Notification status saved in SQL Server.")


def main():
    import argparse

    parser = argparse.ArgumentParser(
        description="Send DQ notifications for a specific run."
    )
    parser.add_argument(
        "--run-id",
        default=os.getenv("RUN_ID", "RUN001"),
        help="Run ID from the DQ pipeline"
    )

    args = parser.parse_args()
    process_run(args.run_id)


if __name__ == "__main__":
    main()

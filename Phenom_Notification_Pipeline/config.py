# config.py

DB_HOST = r"YESWANTH_TEJA\MSSQLSERVER01"
DB_NAME = "my_db"

CONNECTION_STRING = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    f"SERVER={DB_HOST};"
    f"DATABASE={DB_NAME};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)


{
  "dashboard": {
    "title": "Data Quality Monitoring Dashboard",
    "refresh_interval_seconds": 30,
    "default_run": "All Runs"
  },
  "statuses": {
    "success": ["MATCH"],
    "issues": ["MISMATCH", "WARNING"],
    "display_order": ["MATCH", "MISMATCH", "WARNING"]
  },
  "charts": {
    "show_status_trend": True,
    "show_match_rate": True,
    "show_issue_trend": True,
    "show_run_history": True
  },
  "notifications": {
    "issue_notification_type": "DQ_ALERT",
    "default_severity": "HIGH",
    "channel": "EMAIL"
  }
}


{
  "notifications": {
    "enabled": True,
    "channel": "EMAIL",
    "notification_type": "DQ_ALERT",
    "trigger_statuses": [
      "MISMATCH",
      "WARNING"
    ],
    "severity_by_status": {
      "MISMATCH": "HIGH",
      "WARNING": "MEDIUM"
    },
    "recipients_by_status": {
      "MISMATCH": [
        "data-team@example.com"
      ],
      "WARNING": [
        "data-team@example.com"
      ]
    },
    "default_recipient": "",
    "subject_prefix": "Data Quality Alert",
    "send_when_no_issues": False
  }
}



{
  "notifications": {
    "enabled": True,
    "channel": "EMAIL",
    "notification_type": "DQ_ALERT",
    "trigger_statuses": [
      "MISMATCH",
      "WARNING"
    ],
    "severity_by_status": {
      "MISMATCH": "HIGH",
      "WARNING": "MEDIUM"
    },
    "recipients_by_status": {
      "MISMATCH": [],
      "WARNING": []
    },
    "default_recipient": "",
    "subject_prefix": "Data Quality Alert",
    "send_when_no_issues": False
  },
  "dashboard": {
    "title": "Data Quality Monitoring Dashboard",
    "refresh_interval_seconds": 30
  }
}

# Notification Table

| Column Name | Data Type | Description |
|---|---|---|
| notification_id | STRING | Unique notification ID |
| run_id | STRING | Pipeline execution ID |
| notification_type | STRING | FAILURE / DQ_ALERT / BALANCE_MISMATCH / SUCCESS |
| severity | STRING | CRITICAL / HIGH / MEDIUM / LOW |
| recipient | STRING | Email address, group or notification destination |
| subject | STRING | Notification subject |
| message | STRING | Notification content |
| channel | STRING | EMAIL / TEAMS / OTHER |
| notification_status | STRING | PENDING / SENT / FAILED |
| created_at | TIMESTAMP | Notification creation time |
| sent_at | TIMESTAMP | Delivery attempt timestamp |

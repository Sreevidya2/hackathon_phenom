# Audit Table

| Column Name | Data Type | Description |
|---|---|---|
| audit_id | STRING | Unique audit event ID |
| run_id | STRING | Pipeline execution ID |
| event_type | STRING | INGEST / TRANSFORM / VALIDATE / LOAD |
| Pipeline_Name | STRING | Source, target, table or pipeline name |
| action | STRING | Action performed |
| actor | STRING | User or service identity |
| event_status | STRING | SUCCESS / FAILED |
| event_timestamp | TIMESTAMP | Event timestamp |
| remarks | STRING | Additional audit details |

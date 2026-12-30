# Error Table

| Column Name | Data Type | Description |
|---|---|---|
| error_id | STRING | Unique error ID |
| run_id | STRING | Pipeline execution ID |
| record_key | STRING | Business key of the failed record, if available |
| source_name | STRING | Source dataset or file |
| target_name | STRING | Intended target dataset |
| error_type | STRING | DATA_QUALITY / SCHEMA / TRANSFORMATION / SYSTEM |
| error_code | STRING | Standardized error code |
| error_message | STRING | Error description |
| severity | STRING | CRITICAL / HIGH / MEDIUM / LOW |
| resolution_status | STRING | OPEN / RESOLVED / REPROCESSED |
| retry_count | INT | Number of processing retries |
| created_at | TIMESTAMP | Error occurrence timestamp |
| resolved_at | TIMESTAMP | Resolution timestamp, if resolved |

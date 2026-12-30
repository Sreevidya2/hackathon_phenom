# Logging Table

| Column Name | Data Type | Description |
|---|---|---|
| log_id | STRING | Unique log record ID |
| run_id | STRING | Pipeline execution ID |
| pipeline_name | STRING | Pipeline or notebook name |
| activity_name | STRING | Current processing step |
| log_level | STRING | INFO / WARN / ERROR / DEBUG |
| log_message | STRING | Execution message |
| start_time | TIMESTAMP | Step start time, if applicable |
| end_time | TIMESTAMP | Step end time, if applicable |
| duration_seconds | BIGINT | Step execution duration |
| records_processed | BIGINT | Records processed in this step |
| created_at | TIMESTAMP | Log creation timestamp |

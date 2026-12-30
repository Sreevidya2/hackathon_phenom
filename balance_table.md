# Balance Table

| Column Name | Data Type | Description |
|---|---|---|
| balance_id | STRING | Unique balance check ID |
| run_id | STRING | Pipeline execution ID |
| source_table | STRING | Source dataset name |
| target_table | STRING | Target dataset name |
| source_count | BIGINT | Number of source records |
| target_count | BIGINT | Number of target records |
| source_amount | DECIMAL(18,2) | Source aggregate amount, if applicable |
| target_amount | DECIMAL(18,2) | Target aggregate amount, if applicable |
| count_difference | BIGINT | Source count minus target count |
| balance_status | STRING | MATCH / MISMATCH / WARNING |
| checked_at | TIMESTAMP | Reconciliation timestamp |

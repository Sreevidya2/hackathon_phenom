# Balance Table

## Purpose
The Balance Table stores the results of reconciliation and data-quality validation checks performed during a pipeline run. The `validation_type` column identifies the kind of check performed, allowing multiple validation types to be recorded in the same table.

## Schema

| Column | Data type | Description |
|---|---|---|
| `balance_id` | STRING | Unique identifier for each validation result. |
| `run_id` | STRING | Identifier for the pipeline execution. |
| `source_table` | STRING | Name of the source dataset or table. |
| `target_table` | STRING | Name of the target dataset or table. |
| `validation_type` | STRING | Type of validation performed, such as `RECORD_COUNT`, `AGGREGATE_AMOUNT`, `DUPLICATE_CHECK`, `NULL_CHECK`, `SCHEMA_CHECK`, `DATA_TYPE_CHECK`, `HASH_CHECK`, `REFERENTIAL_INTEGRITY`, or `BUSINESS_RULE`. |
| `source_value` | STRING | Source-side value or result used in the comparison. |
| `target_value` | STRING | Target-side value or result used in the comparison. |
| `difference_value` | STRING | Difference or mismatch details. |
| `balance_status` | STRING | Outcome of the validation: `MATCH`, `MISMATCH`, or `WARNING`. |
| `checked_at` | TIMESTAMP | Date and time when the validation was performed. |

## Example Records

| run_id | validation_type | source_value | target_value | difference_value | balance_status |
|---|---|---|---|---|---|
| `RUN001` | `RECORD_COUNT` | `1000` | `1000` | `0` | `MATCH` |
| `RUN001` | `AGGREGATE_AMOUNT` | `50000.00` | `50000.00` | `0.00` | `MATCH` |
| `RUN001` | `DUPLICATE_CHECK` | `0` | `3` | `3` | `MISMATCH` |
| `RUN001` | `NULL_CHECK` | `0` | `5` | `5` | `MISMATCH` |
| `RUN001` | `SCHEMA_CHECK` | `MATCH` | `MISMATCH` | `Schema differences detected` | `MISMATCH` |

*The records above are illustrative examples.*

## Design Notes

- Store one row per validation check per pipeline run. This makes it possible to track several validation types for the same source and target.
- Use a consistent set of values for `validation_type` across pipelines.
- `source_value`, `target_value`, and `difference_value` are strings so that the table can accommodate numeric comparisons as well as text-based results such as schema checks.
- For detailed record-level failures or diagnostic messages, store the full details in the Error Table and reference the relevant `run_id` and, where useful, `balance_id`.
- The notification pipeline can query this table for rows where `balance_status` is `MISMATCH` or `WARNING` and send the appropriate alert.

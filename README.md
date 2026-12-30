# Data Pipeline Operational Framework

This repository contains the tabular schema definitions for the operational framework used by the data pipeline.

## Tables

- `balance_table.md` — Source-to-target reconciliation and balancing.
- `audit_table.md` — Audit trail for pipeline and data-processing events.
- `notification_table.md` — Alerts and notification delivery tracking.
- `logging_table.md` — Pipeline/activity execution logs.
- `error_table.md` — Data, schema, transformation, and system errors.

## Common identifiers

`run_id` is the common pipeline execution identifier used across the operational tables.

## Recommended usage

- Write execution/activity information to the Logging table.
- Write reconciliation results to the Balance table.
- Write traceability events to the Audit table.
- Write failures and rejected-record information to the Error table.
- Create Notification records when configured events require an alert.

These schemas are intended to be implemented as Delta tables in a Microsoft Fabric Lakehouse or equivalent analytical storage layer.

## Data Quality Validation Framework

The framework validates source-to-destination data using separate MySQL connections and SQL scripts. It supports:

- Accuracy: missing records, unexpected records, composite keys, and configurable column mismatches.
- Uniqueness: duplicate business keys in source and destination datasets.
- Source freshness: latest source timestamp, timezone normalization, SLA age, NULL, invalid, stale, future, and empty-table handling.

### Architecture

```text
main.py or python data_quality.py
  -> data_quality.py
     -> accuracy_check()
     -> uniqueness_check()
     -> freshness_check()
     -> generate_report()
     -> run_data_quality()
```

All validation execution functions reside in the root `data_quality.py`. Existing configuration and MySQL connection modules remain supporting infrastructure. SQL templates remain under `sql/accuracy`, `sql/uniqueness`, and `sql/freshness`. Table and column names are identifier-validated before SQL execution.

### Default entity configuration

The existing `hr_candidate_recruitment_mysql.sql` script initializes:

- Source: `hr_source_db.candidates`
- Destination: `hr_target_db.candidates`
- Business key: `candidate_id`
- Comparison columns: candidate name, email, profile status, and expected CTC
- Timestamp: `updated_at`

Composite keys are supported. For example, use `candidate_id,skill_id` for `candidate_skills`.

### Installation

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

### MySQL configuration

Copy `.env.example` to `.env` and configure separate source and destination credentials. Never commit `.env` or credentials.

```env
DQ_SOURCE_HOST=127.0.0.1
DQ_SOURCE_PORT=3306
DQ_SOURCE_DATABASE=hr_source_db
DQ_SOURCE_USER=<source-user>
DQ_SOURCE_PASSWORD=<source-password>
DQ_DEST_HOST=127.0.0.1
DQ_DEST_PORT=3306
DQ_DEST_DATABASE=hr_target_db
DQ_DEST_USER=<destination-user>
DQ_DEST_PASSWORD=<destination-password>
DQ_SOURCE_TABLE=hr_source_db.candidates
DQ_DESTINATION_TABLE=hr_target_db.candidates
DQ_BUSINESS_KEYS=candidate_id
DQ_COMPARISON_COLUMNS=first_name,last_name,email,profile_status,expected_ctc
DQ_FRESHNESS_COLUMN=updated_at
DQ_FRESHNESS_SLA_HOURS=24
DQ_ENABLE_ACCURACY=true
DQ_ENABLE_UNIQUENESS=true
DQ_ENABLE_FRESHNESS=true
```

Prefer read-only MySQL accounts for validation. The framework does not create or modify source/destination records.

### Execute

```bash
python data_quality.py
```

`main.py` remains available as a compatibility entry point.

### Output

```text
| Validation | Status | Failed Records |
|---|---|---|
| Accuracy | FAIL | 4 |
| Uniqueness | FAIL | 2 |
| Source Freshness | PASS | 0 |
Overall data quality status: FAIL
Script execution status: SUCCESS
```

The JSON report includes an execution ID, per-check details, and mappings for the existing balance, audit, logging, and error table structures. Execution failures are distinct from data-quality failures.

### Independent validation functions

The functions can be imported independently from the central script:

```python
from data_quality import accuracy_check, uniqueness_check, freshness_check
from data_quality import generate_report, run_data_quality
```

### Add another entity

Set `DQ_SOURCE_TABLE`, `DQ_DESTINATION_TABLE`, `DQ_BUSINESS_KEYS`, `DQ_COMPARISON_COLUMNS`, and `DQ_FRESHNESS_COLUMN` in `.env`. Use comma-separated business and comparison columns. For composite keys, use names such as:

```env
DQ_SOURCE_TABLE=hr_source_db.candidate_skills
DQ_DESTINATION_TABLE=hr_target_db.candidate_skills
DQ_BUSINESS_KEYS=candidate_id,skill_id
DQ_COMPARISON_COLUMNS=proficiency_level,years_experience,is_primary
DQ_FRESHNESS_COLUMN=updated_at
```

If the entity does not contain a timestamp column, disable freshness or configure a valid timestamp column.

### Testing

Run unit tests without MySQL:

```bash
python -m unittest discover -s tests -v
```

Initialize the isolated test schema:

```bash
mysql -u <user> -p < tests/sql/init_data_quality_test_schema.sql
```

Then configure `DQ_SOURCE_DATABASE=data_quality_test`, `DQ_SOURCE_TABLE=data_quality_test.source_candidates`, `DQ_DESTINATION_DATABASE=data_quality_test`, and `DQ_DESTINATION_TABLE=data_quality_test.destination_candidates`. Run integration tests with:

```bash
DQ_INTEGRATION_TEST=1 python -m unittest discover -s tests -v
```

The test SQL is separate from `hr_candidate_recruitment_mysql.sql` and only drops `data_quality_test`, never production or shared entity schemas.
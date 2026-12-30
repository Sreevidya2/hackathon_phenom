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

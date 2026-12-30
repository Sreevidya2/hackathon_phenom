# Local SQL Server Notification Pipeline

This project implements **only the notification component**. A separate DQ process/team owns validation and writes results to the Balance Table.

## Flow

1. Receive `run_id` from the DQ process.
2. Query SQL Server Balance Table for that run where `balance_status` is `MISMATCH` or `WARNING`.
3. Route each issue by `validation_type` using `config/recipient_routing.json`.
4. Group issues per recipient and create a notification record in the Notification Table with `PENDING` status.
5. Print a simulated notification to the console and update the record to `SENT`.

**The current sender is a console demo, not a real email/Teams integration.** In this demo, `SENT` means the simulated notification was displayed. Before production, replace the console block with an actual delivery integration and only mark `SENT` after the provider confirms success.

## Expected Balance Table columns

The script expects these columns (matching the proposed schema):

- `balance_id`, `run_id`, `source_table`, `target_table`
- `validation_type`, `source_value`, `target_value`, `difference_value`
- `balance_status`, `checked_at`

## Expected Notification Table columns

The script expects:

- `notification_id`, `run_id`, `notification_type`, `severity`
- `recipient`, `subject`, `message`, `channel`, `notification_status`
- `created_at`, `sent_at`

Ensure SQL Server column types can accept these values. `notification_id` should accept a UUID string, such as `VARCHAR(36)` or `NVARCHAR(36)`.

## Setup

1. Install Python 3.10+.
2. Install Microsoft ODBC Driver for SQL Server (ODBC Driver 18 is recommended).
3. Install dependencies:

   ```bash
   python -m pip install -r requirements.txt
   ```

4. Set the connection string as an environment variable. Example for Windows PowerShell with Windows authentication:

   ```powershell
   $env:SQLSERVER_CONNECTION_STRING = "DRIVER={ODBC Driver 18 for SQL Server};SERVER=localhost;DATABASE=YourDatabase;Trusted_Connection=yes;TrustServerCertificate=yes;"
   ```

   For SQL authentication, use `UID=...;PWD=...;` instead of `Trusted_Connection=yes`. Keep credentials out of source control.

5. If your tables use different schema or names, set:

   ```powershell
   $env:BALANCE_TABLE = "dbo.balance_table"
   $env:NOTIFICATION_TABLE = "dbo.notification_table"
   ```

6. Edit `config/recipient_routing.json` to use actual recipient email addresses. The included addresses are placeholders.

## Run

From the project root:

```powershell
python src/notification_pipeline.py --run-id RUN001
```

## Integration with the DQ team

The DQ team can invoke this script after the Balance Table writes are committed:

```powershell
python src/notification_pipeline.py --run-id "<actual-run-id>"
```

Agree on:
- Exact SQL Server database, schema, and table names.
- Exact column names and types.
- How the `run_id` is passed.
- Which recipient owns each validation type.
- Whether the child process should retry when SQL Server is temporarily unavailable.

## Notes

- The run ID is passed as a parameter to the SQL query.
- Table names come from environment configuration and should only be set by a trusted operator.
- The script assumes the Balance Table contains the proposed `source_value`, `target_value`, and `difference_value` columns. If your actual schema uses `source_count`, `target_count`, and `count_difference`, update the query and message formatter accordingly.
- `channel` is set to `OTHER` for the console demo. Update it to `EMAIL` or `TEAMS` when a real sender is implemented.
- Add a logging table integration and robust retry/idempotency handling before production use.

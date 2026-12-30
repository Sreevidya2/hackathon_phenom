
import streamlit as st
import pandas as pd
import plotly.express as px
import pyodbc
import json
from pathlib import Path




CONFIG_PATH = Path(__file__).with_name("config.json")

with open(CONFIG_PATH, "r", encoding="utf-8") as file:
    CONFIG = json.load(file)

DASHBOARD_CONFIG = CONFIG["dashboard"]
STATUS_CONFIG = CONFIG["statuses"]
CHART_CONFIG = CONFIG["charts"]
NOTIFICATION_CONFIG = CONFIG["notifications"]


# --------------------------------------------------
# 1. Page configuration
# --------------------------------------------------
st.set_page_config(
    page_title="Data Quality Dashboard",
    page_icon="📊",
    layout="wide"
)

st.title(f"📊 {DASHBOARD_CONFIG['title']}")
st.caption("Monitor source-to-target validation results and notification status.")

# --------------------------------------------------
# 2. SQL Server connection
# --------------------------------------------------
CONNECTION_STRING = (
    r"DRIVER={ODBC Driver 18 for SQL Server};"
    r"SERVER=YESWANTH_TEJA\MSSQLSERVER01;"
    r"DATABASE=my_db;"
    r"Trusted_Connection=yes;"
    r"TrustServerCertificate=yes;"
)


def load_balance_data():
    query = """
        SELECT
            balance_id,
            run_id,
            source_table,
            target_table,
            validation_type,
            source_value,
            target_value,
            difference_value,
            balance_status,
            checked_at
        FROM dbo.BalanceTable
        ORDER BY checked_at DESC
    """

    with pyodbc.connect(CONNECTION_STRING) as conn:
        return pd.read_sql_query(query, conn)


def load_notification_data():
    query = """
        SELECT
            notification_id,
            run_id,
            notification_type,
            severity,
            recipient,
            subject,
            channel,
            notification_status,
            created_at,
            sent_at
        FROM dbo.NotificationTable
        ORDER BY created_at DESC
    """

    with pyodbc.connect(CONNECTION_STRING) as conn:
        return pd.read_sql_query(query, conn)


# --------------------------------------------------
# 3. Refresh and load data
# --------------------------------------------------
if st.sidebar.button("🔄 Refresh dashboard", use_container_width=True):
    st.cache_data.clear()
    st.rerun()


@st.cache_data(ttl=30)
def get_balance_data():
    return load_balance_data()


@st.cache_data(ttl=30)
def get_notification_data():
    return load_notification_data()


try:
    balance_df = get_balance_data()
    notification_df = get_notification_data()

except Exception as error:
    st.error("Unable to load dashboard data from SQL Server.")
    st.code(str(error))
    st.info(
        "Check that SQL Server is running, the tables exist, "
        "and the connection details match your local setup."
    )
    st.stop()


if balance_df.empty:
    st.warning("No validation results found in dbo.BalanceTable.")
    st.stop()


# --------------------------------------------------
# 4. Sidebar filters
# --------------------------------------------------
st.sidebar.header("Dashboard Filters")

run_ids = sorted(
    balance_df["run_id"].dropna().astype(str).unique().tolist()
)

selected_run = st.sidebar.selectbox(
    "Select Run ID",
    options=["All Runs"] + run_ids
)

status_options = sorted(
    balance_df["balance_status"].dropna().astype(str).unique().tolist()
)

selected_statuses = st.sidebar.multiselect(
    "Filter by Status",
    options=status_options,
    default=status_options
)

filtered_df = balance_df.copy()

if selected_run != "All Runs":
    filtered_df = filtered_df[
        filtered_df["run_id"].astype(str) == selected_run
    ]

filtered_df = filtered_df[
    filtered_df["balance_status"].isin(selected_statuses)
]

if selected_run == "All Runs":
    filtered_notifications = notification_df.copy()
else:
    filtered_notifications = notification_df[
        notification_df["run_id"].astype(str) == selected_run
    ]


# --------------------------------------------------
# 5. KPI cards
# --------------------------------------------------
total_checks = len(filtered_df)

matches = int(
    (filtered_df["balance_status"] == "MATCH").sum()
)

mismatches = int(
    (filtered_df["balance_status"] == "MISMATCH").sum()
)

warnings = int(
    (filtered_df["balance_status"] == "WARNING").sum()
)

col1, col2, col3, col4 = st.columns(4)

col1.metric("Total Validations", total_checks)
col2.metric("Matches", matches)
col3.metric("Mismatches", mismatches)
col4.metric("Warnings", warnings)

if total_checks:
    pass_rate = matches / total_checks * 100
    st.progress(
        int(pass_rate),
        text=f"Match rate: {pass_rate:.1f}%"
    )



# --------------------------------------------------
# 5A. HISTORICAL TRENDS ACROSS ALL PIPELINE RUNS
# --------------------------------------------------
st.header("📈 Historical Data Quality Trends")
st.caption("Historical trends use all available runs, independently of the detail filters.")

history_df = balance_df.copy()
history_df["checked_at"] = pd.to_datetime(
    history_df["checked_at"], errors="coerce"
)

# Summarize validation results for each run
history_summary = (
    history_df.groupby("run_id")
    .agg(
        run_time=("checked_at", "max"),
        total_checks=("balance_id", "count")
    )
    .reset_index()
)

# Count each status for every run
status_summary = pd.crosstab(
    history_df["run_id"],
    history_df["balance_status"]
)

for status in ["MATCH", "MISMATCH", "WARNING"]:
    if status not in status_summary.columns:
        status_summary[status] = 0

status_summary = status_summary.reset_index()

history_summary = history_summary.merge(
    status_summary,
    on="run_id",
    how="left"
)

# Calculate match rate
history_summary["match_rate"] = (
    history_summary["MATCH"]
    / history_summary["total_checks"].replace(0, pd.NA)
    * 100
).fillna(0)

history_summary = history_summary.sort_values(
    ["run_time", "run_id"]
)

# Chart 1: Status trends across runs
st.subheader("1. Validation Status by Run")

status_trend = history_summary.melt(
    id_vars=["run_id", "run_time"],
    value_vars=["MATCH", "MISMATCH", "WARNING"],
    var_name="Status",
    value_name="Count"
)

fig_status_trend = px.line(
    status_trend,
    x="run_id",
    y="Count",
    color="Status",
    markers=True,
    custom_data=["run_time"],
    title="Matches, Mismatches and Warnings Across Runs"
)

fig_status_trend.update_layout(
    xaxis_title="Pipeline Run ID",
    yaxis_title="Validation Count",
    hovermode="x unified"
)

st.plotly_chart(
    fig_status_trend,
    use_container_width=True
)

# Chart 2: Match rate over time
st.subheader("2. Data Quality Match Rate")

fig_match_rate = px.line(
    history_summary,
    x="run_id",
    y="match_rate",
    markers=True,
    hover_data=["run_time", "total_checks"],
    title="Percentage of Validations Passing per Run"
)

fig_match_rate.update_layout(
    xaxis_title="Pipeline Run ID",
    yaxis_title="Match Rate (%)",
    yaxis_range=[0, 100]
)

st.plotly_chart(
    fig_match_rate,
    use_container_width=True
)

# Chart 3: Issues by validation type across runs
st.subheader("3. Issue Trends by Validation Type")

historical_issues = history_df[
    history_df["balance_status"].isin(["MISMATCH", "WARNING"])
].copy()

if historical_issues.empty:
    st.info("No historical mismatches or warnings found.")
else:
    issue_trend = (
        historical_issues.groupby(
            ["run_id", "validation_type", "balance_status"]
        )
        .size()
        .reset_index(name="Issue Count")
    )

    fig_issue_trend = px.bar(
        issue_trend,
        x="run_id",
        y="Issue Count",
        color="validation_type",
        barmode="stack",
        hover_data=["balance_status"],
        title="Historical Issues by Run and Validation Type"
    )

    fig_issue_trend.update_layout(
        xaxis_title="Pipeline Run ID",
        yaxis_title="Number of Issues"
    )

    st.plotly_chart(
        fig_issue_trend,
        use_container_width=True
    )

# Historical run summary
st.subheader("4. Run-by-Run History")

st.dataframe(
    history_summary[
        [
            "run_id",
            "run_time",
            "total_checks",
            "MATCH",
            "MISMATCH",
            "WARNING",
            "match_rate"
        ]
    ].rename(
        columns={
            "run_id": "Run ID",
            "run_time": "Run Time",
            "total_checks": "Total Checks",
            "MATCH": "Matches",
            "MISMATCH": "Mismatches",
            "WARNING": "Warnings",
            "match_rate": "Match Rate (%)"
        }
    ),
    use_container_width=True,
    hide_index=True
)






# --------------------------------------------------
# 6. Charts
# --------------------------------------------------
st.subheader("Validation Overview")

chart_col1, chart_col2 = st.columns(2)

with chart_col1:
    st.markdown("**Validation Status Distribution**")

    if filtered_df.empty:
        st.info("No results for the selected filters.")
    else:
        status_counts = (
            filtered_df["balance_status"]
            .value_counts()
            .rename_axis("Status")
            .reset_index(name="Count")
        )

        fig_status = px.pie(
            status_counts,
            names="Status",
            values="Count",
            hole=0.45,
            title="Match vs Mismatch vs Warning"
        )

        st.plotly_chart(fig_status, use_container_width=True)

with chart_col2:
    st.markdown("**Issues by Validation Type**")

    issues_df = filtered_df[
        filtered_df["balance_status"].isin(["MISMATCH", "WARNING"])
    ]

    if issues_df.empty:
        st.info("No mismatches or warnings for the selected filters.")
    else:
        issue_counts = (
            issues_df.groupby(
                ["validation_type", "balance_status"]
            )
            .size()
            .reset_index(name="Count")
        )

        fig_issues = px.bar(
            issue_counts,
            x="validation_type",
            y="Count",
            color="balance_status",
            barmode="group",
            title="Data Quality Issues"
        )

        fig_issues.update_layout(
            xaxis_title="Validation Type",
            yaxis_title="Number of Issues"
        )

        st.plotly_chart(fig_issues, use_container_width=True)


# --------------------------------------------------
# 7. Detailed balance results
# --------------------------------------------------
st.subheader("Balance Table Details")

issue_only = st.checkbox(
    "Show only mismatches and warnings",
    value=False
)

display_df = filtered_df.copy()

if issue_only:
    display_df = display_df[
        display_df["balance_status"].isin(["MISMATCH", "WARNING"])
    ]

st.dataframe(
    display_df,
    use_container_width=True,
    hide_index=True
)

csv_data = display_df.to_csv(index=False).encode("utf-8")

st.download_button(
    label="⬇️ Download balance results as CSV",
    data=csv_data,
    file_name="balance_results.csv",
    mime="text/csv"
)


# --------------------------------------------------
# 8. Notification monitoring
# --------------------------------------------------
st.subheader("Notification Monitoring")

if filtered_notifications.empty:
    st.info("No notification records found for this selection.")
else:
    notification_col1, notification_col2, notification_col3 = st.columns(3)

    notification_col1.metric(
        "Total Notifications",
        len(filtered_notifications)
    )

    notification_col2.metric(
        "Sent",
        int(
            (filtered_notifications["notification_status"] == "SENT").sum()
        )
    )

    notification_col3.metric(
        "Failed",
        int(
            (filtered_notifications["notification_status"] == "FAILED").sum()
        )
    )

    st.dataframe(
        filtered_notifications,
        use_container_width=True,
        hide_index=True
    )


# --------------------------------------------------
# 9. Footer
# --------------------------------------------------
st.caption(
    "Data source: SQL Server | Database: my_db | "
    "Tables: dbo.BalanceTable, dbo.NotificationTable"
)

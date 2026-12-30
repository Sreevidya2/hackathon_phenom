from datetime import datetime, timezone
import json
import pandas as pd
from sqlalchemy import text

# Each entity is independently reconcilable and can be enabled/disabled per tenant.
TABLE_CONFIG = {
    "candidates": {"key": "candidate_id", "compare": ["full_name", "email", "phone", "location", "experience_years"], "numeric": ["experience_years"], "required": ["candidate_id", "email"]},
    "jobs": {"key": "job_id", "compare": ["title", "department", "location", "status"], "numeric": [], "required": ["job_id", "title"]},
    "applications": {"key": "application_id", "compare": ["candidate_id", "job_id", "application_status", "applied_at", "source_channel"], "numeric": [], "required": ["application_id", "candidate_id", "job_id"]},
    "interviews": {"key": "interview_id", "compare": ["application_id", "interview_round", "interview_status", "scheduled_at", "score"], "numeric": ["score"], "required": ["interview_id", "application_id"]},
    "offers": {"key": "offer_id", "compare": ["application_id", "annual_salary", "currency", "offer_status", "offered_at"], "numeric": ["annual_salary"], "required": ["offer_id", "application_id"]},
    "onboarding": {"key": "onboarding_id", "compare": ["candidate_id", "start_date", "onboarding_status", "completion_pct"], "numeric": ["completion_pct"], "required": ["onboarding_id", "candidate_id"]},
}


def load_table(engine, table, tenant_id):
    # Tenant predicate is pushed down to MySQL; only this tenant's batch is transferred.
    return pd.read_sql(text(f"SELECT * FROM `{table}` WHERE tenant_id = :tenant_id"), engine, params={"tenant_id": tenant_id})


def _safe_records(df):
    return json.loads(df.to_json(orient="records", date_format="iso", default_handler=str))


def reconcile_tenant(tenant_id, source_engine, target_engine, platform_engine):
    started = datetime.now(timezone.utc)
    entity_results = []
    total_source = total_target = total_missing = total_extra = total_duplicates = total_nulls = total_mismatches = 0
    critical = False
    warnings = []

    for table, cfg in TABLE_CONFIG.items():
        src, dst = load_table(source_engine, table, tenant_id), load_table(target_engine, table, tenant_id)
        key = cfg["key"]
        src_count, dst_count = len(src), len(dst)
        src_dup = int(src[key].duplicated(keep=False).sum()) if src_count else 0
        dst_dup = int(dst[key].duplicated(keep=False).sum()) if dst_count else 0
        nulls = int(src[cfg["required"]].isna().sum().sum() + dst[cfg["required"]].isna().sum().sum()) if (src_count or dst_count) else 0
        src_valid, dst_valid = src.dropna(subset=[key]), dst.dropna(subset=[key])
        src_keys, dst_keys = set(src_valid[key].tolist()), set(dst_valid[key].tolist())
        missing_keys = sorted(src_keys - dst_keys)
        extra_keys = sorted(dst_keys - src_keys)

        # Compare non-key fields only for keys that exist on both sides.
        common = src_valid.merge(dst_valid, on=key, how="inner", suffixes=("_src", "_tgt"))
        mismatch_rows = []
        for col in cfg["compare"]:
            left, right = common[f"{col}_src"], common[f"{col}_tgt"]
            unequal = ~(left.eq(right) | (left.isna() & right.isna()))
            for _, row in common.loc[unequal, [key, f"{col}_src", f"{col}_tgt"]].head(100).iterrows():
                mismatch_rows.append({"key": row[key], "column": col, "source_value": None if pd.isna(row[f"{col}_src"]) else str(row[f"{col}_src"]), "target_value": None if pd.isna(row[f"{col}_tgt"]) else str(row[f"{col}_tgt"])})

        numeric_diffs = {}
        for col in cfg["numeric"]:
            s_total = float(pd.to_numeric(src[col], errors="coerce").fillna(0).sum()) if src_count else 0.0
            t_total = float(pd.to_numeric(dst[col], errors="coerce").fillna(0).sum()) if dst_count else 0.0
            if abs(s_total - t_total) > 0.0001:
                numeric_diffs[col] = {"source_total": s_total, "target_total": t_total, "difference": round(s_total - t_total, 4)}

        duplicate_count = src_dup + dst_dup
        missing_count, extra_count = len(missing_keys), len(extra_keys)
        mismatch_count = len(mismatch_rows)
        # Mandatory key/relationship nulls and duplicate IDs are batch-critical.
        status = "HEALTHY"
        if duplicate_count or nulls:
            status = "QUARANTINED"
            critical = True
            warnings.append(f"{table}: duplicate keys or mandatory nulls")
        elif missing_count or extra_count or mismatch_count or numeric_diffs:
            status = "DEGRADED"
            warnings.append(f"{table}: source/target differences detected")
        elif src_count != dst_count:
            status = "INCOMPLETE"
            warnings.append(f"{table}: row counts differ")

        entity_results.append({
            "entity": table, "status": status,
            "source_rows": src_count, "target_rows": dst_count,
            "missing_in_target": missing_count, "extra_in_target": extra_count,
            "duplicate_key_rows": duplicate_count, "mandatory_null_values": nulls,
            "column_mismatch_count": mismatch_count, "numeric_differences": numeric_diffs,
            "missing_keys_sample": missing_keys[:20], "extra_keys_sample": extra_keys[:20],
            "mismatch_sample": mismatch_rows[:20]
        })
        total_source += src_count; total_target += dst_count
        total_missing += missing_count; total_extra += extra_count
        total_duplicates += duplicate_count; total_nulls += nulls; total_mismatches += mismatch_count

    if critical:
        overall = "QUARANTINED"
        explanation = "Critical integrity issue found. Affected entity batches require quarantine and remediation before trusted downstream use."
    elif warnings:
        overall = "DEGRADED"
        explanation = "Data arrived, but one or more reconciliation checks failed. Review the entity-level differences before using affected reports."
    else:
        overall = "TRUSTED"
        explanation = "All configured entity checks passed for this tenant and run."

    completed = datetime.now(timezone.utc)
    summary = {
        "tenant_id": tenant_id, "status": overall, "explanation": explanation,
        "started_at": started.isoformat(), "completed_at": completed.isoformat(),
        "duration_seconds": round((completed-started).total_seconds(), 3),
        "source_rows": total_source, "target_rows": total_target,
        "missing_in_target": total_missing, "extra_in_target": total_extra,
        "duplicate_key_rows": total_duplicates, "mandatory_null_values": total_nulls,
        "column_mismatch_count": total_mismatches, "entities": entity_results
    }
    with platform_engine.begin() as conn:
        result = conn.execute(text("""INSERT INTO reconciliation_runs
          (tenant_id, status, started_at, completed_at, source_rows, target_rows, missing_rows, extra_rows, duplicate_rows, null_values, mismatch_count, result_json)
          VALUES (:tenant_id,:status,:started,:completed,:source_rows,:target_rows,:missing,:extra,:duplicates,:nulls,:mismatches,:result)"""), {
            "tenant_id": tenant_id, "status": overall, "started": started.replace(tzinfo=None), "completed": completed.replace(tzinfo=None),
            "source_rows": total_source, "target_rows": total_target, "missing": total_missing, "extra": total_extra,
            "duplicates": total_duplicates, "nulls": total_nulls, "mismatches": total_mismatches,
            "result": json.dumps(summary, default=str)
        })
        run_id = result.lastrowid
    summary["run_id"] = run_id
    return summary

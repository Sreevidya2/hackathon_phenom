"""Pandas-based key and column reconciliation between MySQL source and target."""
from pathlib import Path
from datetime import datetime
import json
import pandas as pd
from sqlalchemy import text
from config import source_engine, target_engine
from dq_engine.dq_runner import run_dq_checks

OUT=Path('reports'); OUT.mkdir(exist_ok=True)
KEYS={'candidates':'candidate_id','jobs':'job_id','applications':'application_id','interviews':'interview_id','offers':'offer_id'}
# Target-side transformation rules are applied to source before comparison.
STATUS_MAP={'Applied':'APPLIED','Screening':'IN_PROGRESS','Interview':'INTERVIEW','Rejected':'REJECTED','Selected':'SELECTED'}

def load_table(engine, table):
    return pd.read_sql(text(f'SELECT * FROM {table}'), engine)

def normalize_source(table, df):
    df=df.copy()
    if table=='candidates': df['email']=df['email'].astype('string').str.strip().str.lower()
    if table=='applications': df['application_status']=df['application_status'].map(STATUS_MAP).fillna(df['application_status'])
    return df

def clean_value(value):
    if pd.isna(value): return None
    if hasattr(value,'to_pydatetime'): return value.to_pydatetime().isoformat(sep=' ')
    if hasattr(value,'isoformat'): return value.isoformat()
    if hasattr(value,'item'): return value.item()
    return value

def reconcile_table(table, key):
    src=normalize_source(table,load_table(source_engine,table))
    tgt=load_table(target_engine,table)
    result=[]
    # Structural checks
    if src.columns.tolist()!=tgt.columns.tolist():
        result.append(dict(table_name=table,record_key='TABLE',column_name='SCHEMA',source_value=str(src.columns.tolist()),target_value=str(tgt.columns.tolist()),issue_type='SCHEMA_MISMATCH'))
    # Duplicate primary-key checks
    for side,df in [('SOURCE',src),('TARGET',tgt)]:
        dup=df[df.duplicated(key,keep=False)]
        for _,r in dup.iterrows(): result.append(dict(table_name=table,record_key=str(r[key]),column_name=key,source_value=side,target_value=side,issue_type=f'DUPLICATE_KEY_{side}'))
    s=src.drop_duplicates(key).set_index(key,drop=False)
    t=tgt.drop_duplicates(key).set_index(key,drop=False)
    for missing in sorted(set(s.index)-set(t.index)):
        result.append(dict(table_name=table,record_key=str(missing),column_name='*',source_value='PRESENT',target_value='MISSING',issue_type='MISSING_IN_TARGET'))
    for extra in sorted(set(t.index)-set(s.index)):
        result.append(dict(table_name=table,record_key=str(extra),column_name='*',source_value='MISSING',target_value='PRESENT',issue_type='EXTRA_IN_TARGET'))
    for idx in sorted(set(s.index)&set(t.index)):
        for col in src.columns:
            if col==key: continue
            sv,tv=clean_value(s.loc[idx,col]),clean_value(t.loc[idx,col])
            if sv!=tv:
                result.append(dict(table_name=table,record_key=str(idx),column_name=col,source_value=str(sv),target_value=str(tv),issue_type='VALUE_MISMATCH'))

    return result, {'table':table,'source_count':len(src),'target_count':len(tgt),'matched_keys':len(set(s.index)&set(t.index)),
                    'missing_in_target':len(set(s.index)-set(t.index)),'extra_in_target':len(set(t.index)-set(s.index))}

def main():
    all_issues=[]; summaries=[]
    for table,key in KEYS.items():
        issues,summary=reconcile_table(table,key); all_issues.extend(issues); summaries.append(summary)
    
    # Run Data Quality checks after reconciliation
    null_report, datatype_report = run_dq_checks()
    
    # Save DQ reports
    null_report.to_csv(
        OUT / "null_check_report.csv",
        index=False
    )
    
    datatype_report.to_csv(
        OUT / "datatype_check_report.csv",
        index=False
    )
    
    # Calculate DQ metrics
    dq_failures = (
        int((null_report["status"] == "FAIL").sum())
        + int((datatype_report["status"] == "FAIL").sum())
    )
    
    print("\n=== DATA QUALITY SUMMARY ===")
    print("NULL check failures:", (null_report["status"] == "FAIL").sum())
    print("Datatype check failures:", (datatype_report["status"] == "FAIL").sum())
    print("Total DQ failures:", dq_failures)

    issues_df=pd.DataFrame(all_issues,columns=['table_name','record_key','column_name','source_value','target_value','issue_type'])
    summary_df=pd.DataFrame(summaries)
    total_src=int(summary_df.source_count.sum()); total_tgt=int(summary_df.target_count.sum())
    metrics={'run_timestamp':datetime.now().isoformat(timespec='seconds'),'source_records':total_src,'target_records':total_tgt,
             'total_exceptions':len(issues_df),'tables_checked':len(KEYS),'status':'PASS' if issues_df.empty else 'FAIL'}
    issues_df.to_csv(OUT/'reconciliation_exceptions.csv',index=False)
    summary_df.to_csv(OUT/'table_summary.csv',index=False)
    (OUT/'run_summary.json').write_text(json.dumps(metrics,indent=2))
    print('\n=== RECONCILIATION SUMMARY ===')
    print(summary_df.to_string(index=False))
    print(json.dumps(metrics,indent=2))
    print(f"Exception detail: {OUT/'reconciliation_exceptions.csv'}")

if __name__=='__main__': main()

"""Create deterministic sample HR data in source and migrate it to target."""
import argparse
from datetime import date, datetime, timedelta
import pandas as pd
from sqlalchemy import text
from config import source_engine, target_engine

TABLES = ['offers', 'interviews', 'applications', 'jobs', 'candidates']

def build_data():
    candidates = []
    for i in range(1, 51):
        candidates.append(dict(candidate_id=i, first_name=f'Candidate{i}', last_name=f'User{i}',
            email=f'candidate{i}@example.com', phone=f'+91-90000{i:05d}', experience_years=round((i % 10) + 1.5, 1),
            current_city=['Hyderabad','Bengaluru','Pune','Chennai'][i % 4],
            skills=', '.join(['Python','SQL','Spark'][:(i % 3)+1]),
            created_at=datetime(2026, 1, 1) + timedelta(days=i)))
    jobs = [dict(job_id=i, job_title=title, department=dept, location=loc, employment_type='Full-time', status='Open' if i % 3 else 'Closed')
            for i, (title, dept, loc) in enumerate([
             ('Data Engineer','Technology','Hyderabad'),('Senior Data Engineer','Technology','Hyderabad'),
             ('Python Developer','Engineering','Bengaluru'),('Cloud Engineer','Technology','Pune'),
             ('Data Analyst','Analytics','Hyderabad'),('QA Engineer','Quality','Chennai'),
             ('DevOps Engineer','Technology','Bengaluru'),('Java Developer','Engineering','Pune'),
             ('Business Analyst','Operations','Hyderabad'),('Platform Engineer','Technology','Chennai')], 1)]
    applications=[]; interviews=[]; offers=[]
    for i in range(1, 51):
        aid=i
        applications.append(dict(application_id=aid, candidate_id=i, job_id=((i-1)%10)+1,
            application_date=date(2026, 2, 1)+timedelta(days=i),
            application_status=['Applied','Screening','Interview','Rejected','Selected'][i%5],
            source_channel=['LinkedIn','Referral','Company Website'][i%3]))
        if i % 2 == 0:
            interviews.append(dict(interview_id=i, application_id=aid, interview_round=(i%3)+1,
                interview_date=datetime(2026, 3, 1)+timedelta(days=i), interviewer=f'Interviewer{(i%5)+1}',
                interview_status=['Completed','Scheduled','No Show'][i%3], feedback_score=round(5+(i%6)*0.5,1)))
        if i % 5 == 0:
            offers.append(dict(offer_id=i, application_id=aid, offered_ctc=round(8+(i%12)*1.25,2), currency='INR',
                offer_date=date(2026, 4, 1)+timedelta(days=i), offer_status=['Released','Accepted','Declined'][i%3],
                joining_date=date(2026, 5, 1)+timedelta(days=i) if i%3==1 else None))
    return {'candidates':candidates,'jobs':jobs,'applications':applications,'interviews':interviews,'offers':offers}

def replace_dataset(engine, data):
    # Delete children before parents to respect foreign-key constraints.
    with engine.begin() as conn:
        for table in ['offers', 'interviews', 'applications', 'candidates', 'jobs']:
            conn.execute(text(f'DELETE FROM {table}'))
    # Insert parents before children.
    for table in ['candidates', 'jobs', 'applications', 'interviews', 'offers']:
        pd.DataFrame(data[table]).to_sql(table, engine, if_exists='append', index=False, method='multi')

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--inject-issues', action='store_true', help='Introduce controlled target-side defects for demo')
    args=parser.parse_args()
    data=build_data()
    replace_dataset(source_engine, data)
    # Example migration transformations: lowercase email and standardize status values.
    migrated={k:[dict(r) for r in v] for k,v in data.items()}
    for row in migrated['candidates']:
        row['email']=row['email'].strip().lower()
    status_map={'Applied':'APPLIED','Screening':'IN_PROGRESS','Interview':'INTERVIEW','Rejected':'REJECTED','Selected':'SELECTED'}
    for row in migrated['applications']:
        row['application_status']=status_map[row['application_status']]
    replace_dataset(target_engine, migrated)
    if args.inject_issues:
        with target_engine.begin() as conn:
            conn.execute(text("UPDATE candidates SET phone='+91-9999999999' WHERE candidate_id=7"))
            conn.execute(text("DELETE FROM applications WHERE application_id=11"))
            conn.execute(text("UPDATE offers SET offered_ctc=99.99 WHERE offer_id=10"))
    print('Seeded 50 candidates and migrated related recruitment data to target.')
    if args.inject_issues: print('Demo defects injected: candidate phone mismatch, missing application, offer CTC mismatch.')

if __name__=='__main__': main()

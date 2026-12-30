
"""
Expected schema configuration for the HR Recruitment DQ Framework.

Database: hr_target_db
Purpose: Validate already-transformed MySQL data.
"""

DATABASE_NAME = "hr_target_db"

EXPECTED_SCHEMA = {
    "candidates": {
        "candidate_id": "BIGINT",
        "first_name": "VARCHAR",
        "last_name": "VARCHAR",
        "date_of_birth": "DATE",
        "gender": "VARCHAR",
        "email": "VARCHAR",
        "phone": "VARCHAR",
        "total_experience_years": "DECIMAL",
        "current_ctc": "DECIMAL",
        "expected_ctc": "DECIMAL",
        "notice_period_days": "SMALLINT",
        "source_channel": "VARCHAR",
        "profile_status": "VARCHAR",
        "created_at": "DATETIME",
        "updated_at": "DATETIME",
    },

    "candidate_addresses": {
        "address_id": "BIGINT",
        "candidate_id": "BIGINT",
        "address_type": "VARCHAR",
        "city": "VARCHAR",
        "state": "VARCHAR",
        "country": "VARCHAR",
        "postal_code": "VARCHAR",
        "is_current": "BOOLEAN",
    },

    "candidate_education": {
        "education_id": "BIGINT",
        "candidate_id": "BIGINT",
        "qualification": "VARCHAR",
        "specialization": "VARCHAR",
        "institution": "VARCHAR",
        "university": "VARCHAR",
        "graduation_year": "SMALLINT",
        "grade": "VARCHAR",
    },

    "candidate_experience": {
        "experience_id": "BIGINT",
        "candidate_id": "BIGINT",
        "employer_name": "VARCHAR",
        "job_title": "VARCHAR",
        "employment_type": "VARCHAR",
        "start_date": "DATE",
        "end_date": "DATE",
        "is_current": "BOOLEAN",
        "description": "VARCHAR",
    },

    "skills": {
        "skill_id": "BIGINT",
        "skill_name": "VARCHAR",
        "skill_category": "VARCHAR",
    },

    "candidate_skills": {
        "candidate_id": "BIGINT",
        "skill_id": "BIGINT",
        "proficiency_level": "VARCHAR",
        "years_experience": "DECIMAL",
        "is_primary": "BOOLEAN",
    },

    "candidate_certifications": {
        "certification_id": "BIGINT",
        "candidate_id": "BIGINT",
        "certification_name": "VARCHAR",
        "issuing_organization": "VARCHAR",
        "issue_date": "DATE",
        "expiry_date": "DATE",
        "credential_id": "VARCHAR",
    },

    "candidate_projects": {
        "project_id": "BIGINT",
        "candidate_id": "BIGINT",
        "project_name": "VARCHAR",
        "domain": "VARCHAR",
        "role_name": "VARCHAR",
        "technology_stack": "VARCHAR",
        "start_date": "DATE",
        "end_date": "DATE",
        "project_summary": "VARCHAR",
    },

    "recruiters": {
        "recruiter_id": "BIGINT",
        "recruiter_name": "VARCHAR",
        "email": "VARCHAR",
        "phone": "VARCHAR",
        "team_name": "VARCHAR",
        "is_active": "BOOLEAN",
    },

    "jobs": {
        "job_id": "BIGINT",
        "job_title": "VARCHAR",
        "department": "VARCHAR",
        "location": "VARCHAR",
        "employment_type": "VARCHAR",
        "min_experience_years": "DECIMAL",
        "max_experience_years": "DECIMAL",
        "min_salary": "DECIMAL",
        "max_salary": "DECIMAL",
        "job_status": "VARCHAR",
        "opened_date": "DATE",
        "recruiter_id": "BIGINT",
    },

    "job_applications": {
        "application_id": "BIGINT",
        "candidate_id": "BIGINT",
        "job_id": "BIGINT",
        "recruiter_id": "BIGINT",
        "application_date": "DATE",
        "application_status": "VARCHAR",
        "resume_version": "VARCHAR",
        "referral_source": "VARCHAR",
    },

    "interviews": {
        "interview_id": "BIGINT",
        "application_id": "BIGINT",
        "interview_round": "VARCHAR",
        "interview_type": "VARCHAR",
        "scheduled_at": "DATETIME",
        "interviewer_name": "VARCHAR",
        "interview_status": "VARCHAR",
        "score": "DECIMAL",
        "feedback": "VARCHAR",
    },

    "offers": {
        "offer_id": "BIGINT",
        "application_id": "BIGINT",
        "offered_ctc": "DECIMAL",
        "currency": "CHAR",
        "offer_date": "DATE",
        "joining_date": "DATE",
        "offer_status": "VARCHAR",
        "variable_pay_pct": "DECIMAL",
    },
}

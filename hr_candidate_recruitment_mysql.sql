-- Complete IT Candidate Recruitment Lifecycle Database
-- MySQL 8.0+ | Run this script in MySQL Workbench
-- Creates separate source and target schemas, seeds 50 candidates, and loads target tables.
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS hr_source_db;
DROP DATABASE IF EXISTS hr_target_db;
CREATE DATABASE hr_source_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE hr_target_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET FOREIGN_KEY_CHECKS = 1;

-- Tables in hr_source_db
CREATE TABLE hr_source_db.candidates (
  candidate_id BIGINT PRIMARY KEY,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  date_of_birth DATE NULL,
  gender VARCHAR(30) NULL,
  email VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  total_experience_years DECIMAL(4,1) NOT NULL DEFAULT 0,
  current_ctc DECIMAL(12,2) NULL,
  expected_ctc DECIMAL(12,2) NULL,
  notice_period_days SMALLINT NULL,
  source_channel VARCHAR(40) NULL,
  profile_status VARCHAR(30) NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  UNIQUE KEY uq_candidate_email (email)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.candidate_addresses (
  address_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  address_type VARCHAR(20) NOT NULL,
  city VARCHAR(80) NOT NULL,
  state VARCHAR(80) NOT NULL,
  country VARCHAR(80) NOT NULL,
  postal_code VARCHAR(20) NULL,
  is_current BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_address_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.candidate_education (
  education_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  qualification VARCHAR(100) NOT NULL,
  specialization VARCHAR(120) NULL,
  institution VARCHAR(160) NOT NULL,
  university VARCHAR(160) NULL,
  graduation_year SMALLINT NULL,
  grade VARCHAR(30) NULL,
  CONSTRAINT fk_education_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.candidate_experience (
  experience_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  employer_name VARCHAR(160) NOT NULL,
  job_title VARCHAR(120) NOT NULL,
  employment_type VARCHAR(30) NULL,
  start_date DATE NOT NULL,
  end_date DATE NULL,
  is_current BOOLEAN NOT NULL DEFAULT FALSE,
  description VARCHAR(500) NULL,
  CONSTRAINT fk_experience_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.skills (
  skill_id BIGINT PRIMARY KEY,
  skill_name VARCHAR(100) NOT NULL,
  skill_category VARCHAR(60) NOT NULL,
  UNIQUE KEY uq_skill_name (skill_name)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.candidate_skills (
  candidate_id BIGINT NOT NULL,
  skill_id BIGINT NOT NULL,
  proficiency_level VARCHAR(20) NOT NULL,
  years_experience DECIMAL(4,1) NOT NULL DEFAULT 0,
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (candidate_id, skill_id),
  CONSTRAINT fk_cs_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id),
  CONSTRAINT fk_cs_skill FOREIGN KEY (skill_id) REFERENCES hr_source_db.skills(skill_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.candidate_certifications (
  certification_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  certification_name VARCHAR(160) NOT NULL,
  issuing_organization VARCHAR(120) NOT NULL,
  issue_date DATE NULL,
  expiry_date DATE NULL,
  credential_id VARCHAR(100) NULL,
  CONSTRAINT fk_cert_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.candidate_projects (
  project_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  project_name VARCHAR(160) NOT NULL,
  domain VARCHAR(80) NOT NULL,
  role_name VARCHAR(100) NOT NULL,
  technology_stack VARCHAR(300) NOT NULL,
  start_date DATE NULL,
  end_date DATE NULL,
  project_summary VARCHAR(500) NULL,
  CONSTRAINT fk_project_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.recruiters (
  recruiter_id BIGINT PRIMARY KEY,
  recruiter_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  team_name VARCHAR(100) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE KEY uq_recruiter_email (email)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.jobs (
  job_id BIGINT PRIMARY KEY,
  job_title VARCHAR(140) NOT NULL,
  department VARCHAR(80) NOT NULL,
  location VARCHAR(100) NOT NULL,
  employment_type VARCHAR(30) NOT NULL,
  min_experience_years DECIMAL(4,1) NOT NULL,
  max_experience_years DECIMAL(4,1) NOT NULL,
  min_salary DECIMAL(12,2) NULL,
  max_salary DECIMAL(12,2) NULL,
  job_status VARCHAR(30) NOT NULL,
  opened_date DATE NOT NULL,
  recruiter_id BIGINT NOT NULL,
  CONSTRAINT fk_job_recruiter FOREIGN KEY (recruiter_id) REFERENCES hr_source_db.recruiters(recruiter_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.job_applications (
  application_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  job_id BIGINT NOT NULL,
  recruiter_id BIGINT NOT NULL,
  application_date DATE NOT NULL,
  application_status VARCHAR(30) NOT NULL,
  resume_version VARCHAR(40) NULL,
  referral_source VARCHAR(80) NULL,
  CONSTRAINT fk_app_candidate FOREIGN KEY (candidate_id) REFERENCES hr_source_db.candidates(candidate_id),
  CONSTRAINT fk_app_job FOREIGN KEY (job_id) REFERENCES hr_source_db.jobs(job_id),
  CONSTRAINT fk_app_recruiter FOREIGN KEY (recruiter_id) REFERENCES hr_source_db.recruiters(recruiter_id),
  UNIQUE KEY uq_candidate_job (candidate_id, job_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.interviews (
  interview_id BIGINT PRIMARY KEY,
  application_id BIGINT NOT NULL,
  interview_round VARCHAR(40) NOT NULL,
  interview_type VARCHAR(30) NOT NULL,
  scheduled_at DATETIME NOT NULL,
  interviewer_name VARCHAR(120) NULL,
  interview_status VARCHAR(30) NOT NULL,
  score DECIMAL(5,2) NULL,
  feedback VARCHAR(500) NULL,
  CONSTRAINT fk_interview_application FOREIGN KEY (application_id) REFERENCES hr_source_db.job_applications(application_id)
) ENGINE=InnoDB;
CREATE TABLE hr_source_db.offers (
  offer_id BIGINT PRIMARY KEY,
  application_id BIGINT NOT NULL,
  offered_ctc DECIMAL(12,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  offer_date DATE NOT NULL,
  joining_date DATE NULL,
  offer_status VARCHAR(30) NOT NULL,
  variable_pay_pct DECIMAL(5,2) NULL,
  CONSTRAINT fk_offer_application FOREIGN KEY (application_id) REFERENCES hr_source_db.job_applications(application_id),
  UNIQUE KEY uq_offer_application (application_id)
) ENGINE=InnoDB;

-- Tables in hr_target_db
CREATE TABLE hr_target_db.candidates (
  candidate_id BIGINT PRIMARY KEY,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  date_of_birth DATE NULL,
  gender VARCHAR(30) NULL,
  email VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  total_experience_years DECIMAL(4,1) NOT NULL DEFAULT 0,
  current_ctc DECIMAL(12,2) NULL,
  expected_ctc DECIMAL(12,2) NULL,
  notice_period_days SMALLINT NULL,
  source_channel VARCHAR(40) NULL,
  profile_status VARCHAR(30) NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  UNIQUE KEY uq_candidate_email (email)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.candidate_addresses (
  address_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  address_type VARCHAR(20) NOT NULL,
  city VARCHAR(80) NOT NULL,
  state VARCHAR(80) NOT NULL,
  country VARCHAR(80) NOT NULL,
  postal_code VARCHAR(20) NULL,
  is_current BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_address_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.candidate_education (
  education_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  qualification VARCHAR(100) NOT NULL,
  specialization VARCHAR(120) NULL,
  institution VARCHAR(160) NOT NULL,
  university VARCHAR(160) NULL,
  graduation_year SMALLINT NULL,
  grade VARCHAR(30) NULL,
  CONSTRAINT fk_education_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.candidate_experience (
  experience_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  employer_name VARCHAR(160) NOT NULL,
  job_title VARCHAR(120) NOT NULL,
  employment_type VARCHAR(30) NULL,
  start_date DATE NOT NULL,
  end_date DATE NULL,
  is_current BOOLEAN NOT NULL DEFAULT FALSE,
  description VARCHAR(500) NULL,
  CONSTRAINT fk_experience_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.skills (
  skill_id BIGINT PRIMARY KEY,
  skill_name VARCHAR(100) NOT NULL,
  skill_category VARCHAR(60) NOT NULL,
  UNIQUE KEY uq_skill_name (skill_name)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.candidate_skills (
  candidate_id BIGINT NOT NULL,
  skill_id BIGINT NOT NULL,
  proficiency_level VARCHAR(20) NOT NULL,
  years_experience DECIMAL(4,1) NOT NULL DEFAULT 0,
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (candidate_id, skill_id),
  CONSTRAINT fk_cs_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id),
  CONSTRAINT fk_cs_skill FOREIGN KEY (skill_id) REFERENCES hr_target_db.skills(skill_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.candidate_certifications (
  certification_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  certification_name VARCHAR(160) NOT NULL,
  issuing_organization VARCHAR(120) NOT NULL,
  issue_date DATE NULL,
  expiry_date DATE NULL,
  credential_id VARCHAR(100) NULL,
  CONSTRAINT fk_cert_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.candidate_projects (
  project_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  project_name VARCHAR(160) NOT NULL,
  domain VARCHAR(80) NOT NULL,
  role_name VARCHAR(100) NOT NULL,
  technology_stack VARCHAR(300) NOT NULL,
  start_date DATE NULL,
  end_date DATE NULL,
  project_summary VARCHAR(500) NULL,
  CONSTRAINT fk_project_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.recruiters (
  recruiter_id BIGINT PRIMARY KEY,
  recruiter_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  team_name VARCHAR(100) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE KEY uq_recruiter_email (email)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.jobs (
  job_id BIGINT PRIMARY KEY,
  job_title VARCHAR(140) NOT NULL,
  department VARCHAR(80) NOT NULL,
  location VARCHAR(100) NOT NULL,
  employment_type VARCHAR(30) NOT NULL,
  min_experience_years DECIMAL(4,1) NOT NULL,
  max_experience_years DECIMAL(4,1) NOT NULL,
  min_salary DECIMAL(12,2) NULL,
  max_salary DECIMAL(12,2) NULL,
  job_status VARCHAR(30) NOT NULL,
  opened_date DATE NOT NULL,
  recruiter_id BIGINT NOT NULL,
  CONSTRAINT fk_job_recruiter FOREIGN KEY (recruiter_id) REFERENCES hr_target_db.recruiters(recruiter_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.job_applications (
  application_id BIGINT PRIMARY KEY,
  candidate_id BIGINT NOT NULL,
  job_id BIGINT NOT NULL,
  recruiter_id BIGINT NOT NULL,
  application_date DATE NOT NULL,
  application_status VARCHAR(30) NOT NULL,
  resume_version VARCHAR(40) NULL,
  referral_source VARCHAR(80) NULL,
  CONSTRAINT fk_app_candidate FOREIGN KEY (candidate_id) REFERENCES hr_target_db.candidates(candidate_id),
  CONSTRAINT fk_app_job FOREIGN KEY (job_id) REFERENCES hr_target_db.jobs(job_id),
  CONSTRAINT fk_app_recruiter FOREIGN KEY (recruiter_id) REFERENCES hr_target_db.recruiters(recruiter_id),
  UNIQUE KEY uq_candidate_job (candidate_id, job_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.interviews (
  interview_id BIGINT PRIMARY KEY,
  application_id BIGINT NOT NULL,
  interview_round VARCHAR(40) NOT NULL,
  interview_type VARCHAR(30) NOT NULL,
  scheduled_at DATETIME NOT NULL,
  interviewer_name VARCHAR(120) NULL,
  interview_status VARCHAR(30) NOT NULL,
  score DECIMAL(5,2) NULL,
  feedback VARCHAR(500) NULL,
  CONSTRAINT fk_interview_application FOREIGN KEY (application_id) REFERENCES hr_target_db.job_applications(application_id)
) ENGINE=InnoDB;
CREATE TABLE hr_target_db.offers (
  offer_id BIGINT PRIMARY KEY,
  application_id BIGINT NOT NULL,
  offered_ctc DECIMAL(12,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  offer_date DATE NOT NULL,
  joining_date DATE NULL,
  offer_status VARCHAR(30) NOT NULL,
  variable_pay_pct DECIMAL(5,2) NULL,
  CONSTRAINT fk_offer_application FOREIGN KEY (application_id) REFERENCES hr_target_db.job_applications(application_id),
  UNIQUE KEY uq_offer_application (application_id)
) ENGINE=InnoDB;

-- SOURCE SEED DATA: 50 synthetic candidates
INSERT INTO hr_source_db.candidates VALUES
(1001, 'Aarav', 'Sharma', '1989-01-01', 'Female', 'aarav.sharma1001@example.com', '+91-9810000000', 1.0, 550000.0, 632500.0, 0, 'LinkedIn', 'NEW', '2025-01-01', '2025-01-04'),
(1002, 'Ananya', 'Reddy', '1989-06-23', 'Male', 'ananya.reddy1002@example.com', '+91-9810007919', 1.7, 660000.0, 792000.0, 15, 'Naukri', 'SCREENING', '2025-01-10', '2025-01-13'),
(1003, 'Rohan', 'Patel', '1989-12-13', 'Prefer not to say', 'rohan.patel1003@example.com', '+91-9810015838', 2.4, 770000.0, 962500.0, 30, 'Employee Referral', 'IN_PROCESS', '2025-01-19', '2025-01-22'),
(1004, 'Isha', 'Nair', '1990-06-04', 'Female', 'isha.nair1004@example.com', '+91-9810023757', 3.1, 880000.0, 1144000.0, 45, 'Company Website', 'ON_HOLD', '2025-01-28', '2025-01-31'),
(1005, 'Vikram', 'Kumar', '1990-11-24', 'Male', 'vikram.kumar1005@example.com', '+91-9810031676', 3.8, 990000.0, 1138500.0, 60, 'Recruitment Agency', 'REJECTED', '2025-02-06', '2025-02-09'),
(1006, 'Meera', 'Rao', '1991-05-16', 'Prefer not to say', 'meera.rao1006@example.com', '+91-9810039595', 4.5, 1100000.0, 1320000.0, 90, 'LinkedIn', 'HIRED', '2025-02-15', '2025-02-18'),
(1007, 'Arjun', 'Singh', '1991-11-05', 'Female', 'arjun.singh1007@example.com', '+91-9810047514', 5.2, 1210000.0, 1512500.0, 0, 'Naukri', 'NEW', '2025-02-24', '2025-02-27'),
(1008, 'Kavya', 'Iyer', '1992-04-26', 'Male', 'kavya.iyer1008@example.com', '+91-9810055433', 5.9, 1320000.0, 1716000.0, 15, 'Employee Referral', 'SCREENING', '2025-03-05', '2025-03-08'),
(1009, 'Rahul', 'Gupta', '1992-10-16', 'Prefer not to say', 'rahul.gupta1009@example.com', '+91-9810063352', 6.6, 1430000.0, 1644500.0, 30, 'Company Website', 'IN_PROCESS', '2025-03-14', '2025-03-17'),
(1010, 'Priya', 'Menon', '1993-04-07', 'Female', 'priya.menon1010@example.com', '+91-9810071271', 7.3, 1540000.0, 1848000.0, 45, 'Recruitment Agency', 'ON_HOLD', '2025-03-23', '2025-03-26'),
(1011, 'Aditya', 'Das', '1993-09-27', 'Male', 'aditya.das1011@example.com', '+91-9810079190', 1.0, 1650000.0, 2062500.0, 60, 'LinkedIn', 'REJECTED', '2025-04-01', '2025-04-04'),
(1012, 'Sneha', 'Joshi', '1994-03-19', 'Prefer not to say', 'sneha.joshi1012@example.com', '+91-9810087109', 1.7, 1760000.0, 2288000.0, 90, 'Naukri', 'HIRED', '2025-04-10', '2025-04-13'),
(1013, 'Karthik', 'Verma', '1994-09-08', 'Female', 'karthik.verma1013@example.com', '+91-9810095028', 2.4, 550000.0, 632500.0, 0, 'Employee Referral', 'NEW', '2025-04-19', '2025-04-22'),
(1014, 'Divya', 'Kulkarni', '1995-02-28', 'Male', 'divya.kulkarni1014@example.com', '+91-9810102947', 3.1, 660000.0, 792000.0, 15, 'Company Website', 'SCREENING', '2025-04-28', '2025-05-01'),
(1015, 'Nikhil', 'Mishra', '1995-08-20', 'Prefer not to say', 'nikhil.mishra1015@example.com', '+91-9810110866', 3.8, 770000.0, 962500.0, 30, 'Recruitment Agency', 'IN_PROCESS', '2025-05-07', '2025-05-10'),
(1016, 'Pooja', 'Chowdhury', '1996-02-09', 'Female', 'pooja.chowdhury1016@example.com', '+91-9810118785', 4.5, 880000.0, 1144000.0, 45, 'LinkedIn', 'ON_HOLD', '2025-05-16', '2025-05-19'),
(1017, 'Sanjay', 'Shetty', '1996-07-31', 'Male', 'sanjay.shetty1017@example.com', '+91-9810126704', 5.2, 990000.0, 1138500.0, 60, 'Naukri', 'REJECTED', '2025-05-25', '2025-05-28'),
(1018, 'Neha', 'Bhat', '1997-01-20', 'Prefer not to say', 'neha.bhat1018@example.com', '+91-9810134623', 5.9, 1100000.0, 1320000.0, 90, 'Employee Referral', 'HIRED', '2025-06-03', '2025-06-06'),
(1019, 'Varun', 'Kapoor', '1997-07-12', 'Female', 'varun.kapoor1019@example.com', '+91-9810142542', 6.6, 1210000.0, 1512500.0, 0, 'Company Website', 'NEW', '2025-06-12', '2025-06-15'),
(1020, 'Aditi', 'Naidu', '1998-01-01', 'Male', 'aditi.naidu1020@example.com', '+91-9810150461', 7.3, 1320000.0, 1716000.0, 15, 'Recruitment Agency', 'SCREENING', '2025-06-21', '2025-06-24'),
(1021, 'Manish', 'Sharma', '1998-06-23', 'Prefer not to say', 'manish.sharma1021@example.com', '+91-9810158380', 1.0, 1430000.0, 1644500.0, 30, 'LinkedIn', 'IN_PROCESS', '2025-06-30', '2025-07-03'),
(1022, 'Sahana', 'Reddy', '1998-12-13', 'Female', 'sahana.reddy1022@example.com', '+91-9810166299', 1.7, 1540000.0, 1848000.0, 45, 'Naukri', 'ON_HOLD', '2025-07-09', '2025-07-12'),
(1023, 'Akash', 'Patel', '1999-06-04', 'Male', 'akash.patel1023@example.com', '+91-9810174218', 2.4, 1650000.0, 2062500.0, 60, 'Employee Referral', 'REJECTED', '2025-07-18', '2025-07-21'),
(1024, 'Riya', 'Nair', '1999-11-24', 'Prefer not to say', 'riya.nair1024@example.com', '+91-9810182137', 3.1, 1760000.0, 2288000.0, 90, 'Company Website', 'HIRED', '2025-07-27', '2025-07-30'),
(1025, 'Deepak', 'Kumar', '2000-05-15', 'Female', 'deepak.kumar1025@example.com', '+91-9810190056', 3.8, 550000.0, 632500.0, 0, 'Recruitment Agency', 'NEW', '2025-08-05', '2025-08-08'),
(1026, 'Tanvi', 'Rao', '2000-11-04', 'Male', 'tanvi.rao1026@example.com', '+91-9810197975', 4.5, 660000.0, 792000.0, 15, 'LinkedIn', 'SCREENING', '2025-08-14', '2025-08-17'),
(1027, 'Harish', 'Singh', '2001-04-26', 'Prefer not to say', 'harish.singh1027@example.com', '+91-9810205894', 5.2, 770000.0, 962500.0, 30, 'Naukri', 'IN_PROCESS', '2025-08-23', '2025-08-26'),
(1028, 'Swati', 'Iyer', '2001-10-16', 'Female', 'swati.iyer1028@example.com', '+91-9810213813', 5.9, 880000.0, 1144000.0, 45, 'Employee Referral', 'ON_HOLD', '2025-09-01', '2025-09-04'),
(1029, 'Gaurav', 'Gupta', '2002-04-07', 'Male', 'gaurav.gupta1029@example.com', '+91-9810221732', 6.6, 990000.0, 1138500.0, 60, 'Company Website', 'REJECTED', '2025-09-10', '2025-09-13'),
(1030, 'Nandini', 'Menon', '1989-01-18', 'Prefer not to say', 'nandini.menon1030@example.com', '+91-9810229651', 7.3, 1100000.0, 1320000.0, 90, 'Recruitment Agency', 'HIRED', '2025-09-19', '2025-09-22'),
(1031, 'Abhishek', 'Das', '1989-07-10', 'Female', 'abhishek.das1031@example.com', '+91-9810237570', 1.0, 1210000.0, 1512500.0, 0, 'LinkedIn', 'NEW', '2025-09-28', '2025-10-01'),
(1032, 'Madhuri', 'Joshi', '1989-12-30', 'Male', 'madhuri.joshi1032@example.com', '+91-9810245489', 1.7, 1320000.0, 1716000.0, 15, 'Naukri', 'SCREENING', '2025-10-07', '2025-10-10'),
(1033, 'Suresh', 'Verma', '1990-06-21', 'Prefer not to say', 'suresh.verma1033@example.com', '+91-9810253408', 2.4, 1430000.0, 1644500.0, 30, 'Employee Referral', 'IN_PROCESS', '2025-10-16', '2025-10-19'),
(1034, 'Keerthi', 'Kulkarni', '1990-12-11', 'Female', 'keerthi.kulkarni1034@example.com', '+91-9810261327', 3.1, 1540000.0, 1848000.0, 45, 'Company Website', 'ON_HOLD', '2025-10-25', '2025-10-28'),
(1035, 'Vivek', 'Mishra', '1991-06-02', 'Male', 'vivek.mishra1035@example.com', '+91-9810269246', 3.8, 1650000.0, 2062500.0, 60, 'Recruitment Agency', 'REJECTED', '2025-11-03', '2025-11-06'),
(1036, 'Shreya', 'Chowdhury', '1991-11-22', 'Prefer not to say', 'shreya.chowdhury1036@example.com', '+91-9810277165', 4.5, 1760000.0, 2288000.0, 90, 'LinkedIn', 'HIRED', '2025-11-12', '2025-11-15'),
(1037, 'Rakesh', 'Shetty', '1992-05-13', 'Female', 'rakesh.shetty1037@example.com', '+91-9810285084', 5.2, 550000.0, 632500.0, 0, 'Naukri', 'NEW', '2025-11-21', '2025-11-24'),
(1038, 'Anjali', 'Bhat', '1992-11-02', 'Male', 'anjali.bhat1038@example.com', '+91-9810293003', 5.9, 660000.0, 792000.0, 15, 'Employee Referral', 'SCREENING', '2025-11-30', '2025-12-03'),
(1039, 'Mohan', 'Kapoor', '1993-04-24', 'Prefer not to say', 'mohan.kapoor1039@example.com', '+91-9810300922', 6.6, 770000.0, 962500.0, 30, 'Company Website', 'IN_PROCESS', '2025-12-09', '2025-12-12'),
(1040, 'Lavanya', 'Naidu', '1993-10-14', 'Female', 'lavanya.naidu1040@example.com', '+91-9810308841', 7.3, 880000.0, 1144000.0, 45, 'Recruitment Agency', 'ON_HOLD', '2025-12-18', '2025-12-21'),
(1041, 'Yash', 'Sharma', '1994-04-05', 'Male', 'yash.sharma1041@example.com', '+91-9810316760', 1.0, 990000.0, 1138500.0, 60, 'LinkedIn', 'REJECTED', '2025-12-27', '2025-12-30'),
(1042, 'Bhavana', 'Reddy', '1994-09-25', 'Prefer not to say', 'bhavana.reddy1042@example.com', '+91-9810324679', 1.7, 1100000.0, 1320000.0, 90, 'Naukri', 'HIRED', '2026-01-05', '2026-01-08'),
(1043, 'Pranav', 'Patel', '1995-03-17', 'Female', 'pranav.patel1043@example.com', '+91-9810332598', 2.4, 1210000.0, 1512500.0, 0, 'Employee Referral', 'NEW', '2026-01-14', '2026-01-17'),
(1044, 'Siri', 'Nair', '1995-09-06', 'Male', 'siri.nair1044@example.com', '+91-9810340517', 3.1, 1320000.0, 1716000.0, 15, 'Company Website', 'SCREENING', '2026-01-23', '2026-01-26'),
(1045, 'Naveen', 'Kumar', '1996-02-26', 'Prefer not to say', 'naveen.kumar1045@example.com', '+91-9810348436', 3.8, 1430000.0, 1644500.0, 30, 'Recruitment Agency', 'IN_PROCESS', '2026-02-01', '2026-02-04'),
(1046, 'Pallavi', 'Rao', '1996-08-17', 'Female', 'pallavi.rao1046@example.com', '+91-9810356355', 4.5, 1540000.0, 1848000.0, 45, 'LinkedIn', 'ON_HOLD', '2026-02-10', '2026-02-13'),
(1047, 'Siddharth', 'Singh', '1997-02-06', 'Male', 'siddharth.singh1047@example.com', '+91-9810364274', 5.2, 1650000.0, 2062500.0, 60, 'Naukri', 'REJECTED', '2026-02-19', '2026-02-22'),
(1048, 'Amruta', 'Iyer', '1997-07-29', 'Prefer not to say', 'amruta.iyer1048@example.com', '+91-9810372193', 5.9, 1760000.0, 2288000.0, 90, 'Employee Referral', 'HIRED', '2026-02-28', '2026-03-03'),
(1049, 'Kiran', 'Gupta', '1998-01-18', 'Female', 'kiran.gupta1049@example.com', '+91-9810380112', 6.6, 550000.0, 632500.0, 0, 'Company Website', 'NEW', '2026-03-09', '2026-03-12'),
(1050, 'Tejas', 'Menon', '1998-07-10', 'Male', 'tejas.menon1050@example.com', '+91-9810388031', 7.3, 660000.0, 792000.0, 15, 'Recruitment Agency', 'SCREENING', '2026-03-18', '2026-03-21');

INSERT INTO hr_source_db.candidate_addresses VALUES
(2001, 1001, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500000', 1),
(2002, 1002, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500001', 1),
(2003, 1003, 'CURRENT', 'Pune', 'Maharashtra', 'India', '500002', 1),
(2004, 1004, 'CURRENT', 'Chennai', 'Tamil Nadu', 'India', '500003', 1),
(2005, 1005, 'CURRENT', 'Mumbai', 'Maharashtra', 'India', '500004', 1),
(2006, 1006, 'CURRENT', 'Delhi', 'Delhi', 'India', '500005', 1),
(2007, 1007, 'CURRENT', 'Kochi', 'Kerala', 'India', '500006', 1),
(2008, 1008, 'CURRENT', 'Visakhapatnam', 'Andhra Pradesh', 'India', '500007', 1),
(2009, 1009, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500008', 1),
(2010, 1010, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500009', 1),
(2011, 1011, 'CURRENT', 'Pune', 'Maharashtra', 'India', '500010', 1),
(2012, 1012, 'CURRENT', 'Chennai', 'Tamil Nadu', 'India', '500011', 1),
(2013, 1013, 'CURRENT', 'Mumbai', 'Maharashtra', 'India', '500012', 1),
(2014, 1014, 'CURRENT', 'Delhi', 'Delhi', 'India', '500013', 1),
(2015, 1015, 'CURRENT', 'Kochi', 'Kerala', 'India', '500014', 1),
(2016, 1016, 'CURRENT', 'Visakhapatnam', 'Andhra Pradesh', 'India', '500015', 1),
(2017, 1017, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500016', 1),
(2018, 1018, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500017', 1),
(2019, 1019, 'CURRENT', 'Pune', 'Maharashtra', 'India', '500018', 1),
(2020, 1020, 'CURRENT', 'Chennai', 'Tamil Nadu', 'India', '500019', 1),
(2021, 1021, 'CURRENT', 'Mumbai', 'Maharashtra', 'India', '500020', 1),
(2022, 1022, 'CURRENT', 'Delhi', 'Delhi', 'India', '500021', 1),
(2023, 1023, 'CURRENT', 'Kochi', 'Kerala', 'India', '500022', 1),
(2024, 1024, 'CURRENT', 'Visakhapatnam', 'Andhra Pradesh', 'India', '500023', 1),
(2025, 1025, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500024', 1),
(2026, 1026, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500025', 1),
(2027, 1027, 'CURRENT', 'Pune', 'Maharashtra', 'India', '500026', 1),
(2028, 1028, 'CURRENT', 'Chennai', 'Tamil Nadu', 'India', '500027', 1),
(2029, 1029, 'CURRENT', 'Mumbai', 'Maharashtra', 'India', '500028', 1),
(2030, 1030, 'CURRENT', 'Delhi', 'Delhi', 'India', '500029', 1),
(2031, 1031, 'CURRENT', 'Kochi', 'Kerala', 'India', '500030', 1),
(2032, 1032, 'CURRENT', 'Visakhapatnam', 'Andhra Pradesh', 'India', '500031', 1),
(2033, 1033, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500032', 1),
(2034, 1034, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500033', 1),
(2035, 1035, 'CURRENT', 'Pune', 'Maharashtra', 'India', '500034', 1),
(2036, 1036, 'CURRENT', 'Chennai', 'Tamil Nadu', 'India', '500035', 1),
(2037, 1037, 'CURRENT', 'Mumbai', 'Maharashtra', 'India', '500036', 1),
(2038, 1038, 'CURRENT', 'Delhi', 'Delhi', 'India', '500037', 1),
(2039, 1039, 'CURRENT', 'Kochi', 'Kerala', 'India', '500038', 1),
(2040, 1040, 'CURRENT', 'Visakhapatnam', 'Andhra Pradesh', 'India', '500039', 1),
(2041, 1041, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500040', 1),
(2042, 1042, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500041', 1),
(2043, 1043, 'CURRENT', 'Pune', 'Maharashtra', 'India', '500042', 1),
(2044, 1044, 'CURRENT', 'Chennai', 'Tamil Nadu', 'India', '500043', 1),
(2045, 1045, 'CURRENT', 'Mumbai', 'Maharashtra', 'India', '500044', 1),
(2046, 1046, 'CURRENT', 'Delhi', 'Delhi', 'India', '500045', 1),
(2047, 1047, 'CURRENT', 'Kochi', 'Kerala', 'India', '500046', 1),
(2048, 1048, 'CURRENT', 'Visakhapatnam', 'Andhra Pradesh', 'India', '500047', 1),
(2049, 1049, 'CURRENT', 'Hyderabad', 'Telangana', 'India', '500048', 1),
(2050, 1050, 'CURRENT', 'Bengaluru', 'Karnataka', 'India', '500049', 1);

INSERT INTO hr_source_db.candidate_education VALUES
(3001, 1001, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2015, '7.0/10'),
(3002, 1002, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2016, '7.1/10'),
(3003, 1003, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2017, '7.2/10'),
(3004, 1004, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2018, '7.3/10'),
(3005, 1005, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2019, '7.4/10'),
(3006, 1006, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2020, '7.5/10'),
(3007, 1007, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2021, '7.6/10'),
(3008, 1008, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2022, '7.7/10'),
(3009, 1009, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2023, '7.8/10'),
(3010, 1010, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2015, '7.9/10'),
(3011, 1011, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2016, '8.0/10'),
(3012, 1012, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2017, '8.1/10'),
(3013, 1013, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2018, '8.2/10'),
(3014, 1014, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2019, '8.3/10'),
(3015, 1015, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2020, '8.4/10'),
(3016, 1016, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2021, '8.5/10'),
(3017, 1017, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2022, '8.6/10'),
(3018, 1018, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2023, '8.7/10'),
(3019, 1019, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2015, '8.8/10'),
(3020, 1020, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2016, '8.9/10'),
(3021, 1021, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2017, '9.0/10'),
(3022, 1022, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2018, '9.1/10'),
(3023, 1023, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2019, '9.2/10'),
(3024, 1024, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2020, '9.3/10'),
(3025, 1025, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2021, '9.4/10'),
(3026, 1026, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2022, '9.5/10'),
(3027, 1027, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2023, '9.6/10'),
(3028, 1028, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2015, '9.7/10'),
(3029, 1029, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2016, '9.8/10'),
(3030, 1030, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2017, '9.9/10'),
(3031, 1031, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2018, '7.0/10'),
(3032, 1032, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2019, '7.1/10'),
(3033, 1033, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2020, '7.2/10'),
(3034, 1034, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2021, '7.3/10'),
(3035, 1035, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2022, '7.4/10'),
(3036, 1036, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2023, '7.5/10'),
(3037, 1037, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2015, '7.6/10'),
(3038, 1038, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2016, '7.7/10'),
(3039, 1039, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2017, '7.8/10'),
(3040, 1040, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2018, '7.9/10'),
(3041, 1041, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2019, '8.0/10'),
(3042, 1042, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2020, '8.1/10'),
(3043, 1043, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2021, '8.2/10'),
(3044, 1044, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2022, '8.3/10'),
(3045, 1045, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2023, '8.4/10'),
(3046, 1046, 'B.Tech', 'Computer Science', 'Vasavi Institute', 'JNTU', 2015, '8.5/10'),
(3047, 1047, 'B.E.', 'Information Technology', 'JNTU College', 'VTU', 2016, '8.6/10'),
(3048, 1048, 'MCA', 'Computer Applications', 'PES University', 'Anna University', 2017, '8.7/10'),
(3049, 1049, 'B.Sc', 'Computer Science', 'Anna University', 'Osmania University', 2018, '8.8/10'),
(3050, 1050, 'M.Tech', 'Data Science', 'Osmania University', 'Savitribai Phule Pune University', 2019, '8.9/10');

INSERT INTO hr_source_db.candidate_experience VALUES
(4001, 1001, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2020-01-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4002, 1002, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2021-02-01', '2022-06-17', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4003, 1003, 'Vertex Digital', 'Senior Data Engineer', 'FULL_TIME', '2022-03-01', '2023-07-16', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4004, 1004, 'CloudAxis Technologies', 'Backend Developer', 'FULL_TIME', '2023-04-01', '2024-08-16', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4005, 1005, 'DataBridge Labs', 'Cloud Engineer', 'FULL_TIME', '2024-05-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4006, 1006, 'Northstar IT', 'QA Automation Engineer', 'FULL_TIME', '2020-06-01', '2021-10-19', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4007, 1007, 'Asterion Software', 'DevOps Engineer', 'FULL_TIME', '2021-07-01', '2022-11-19', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4008, 1008, 'InnovaWorks', 'Data Analyst', 'FULL_TIME', '2022-08-01', '2023-12-21', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4009, 1009, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2023-09-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4010, 1010, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2024-10-01', '2026-02-22', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4011, 1011, 'Vertex Digital', 'Senior Data Engineer', 'FULL_TIME', '2020-11-01', '2022-03-26', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4012, 1012, 'CloudAxis Technologies', 'Backend Developer', 'FULL_TIME', '2021-12-01', '2023-04-26', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4013, 1013, 'DataBridge Labs', 'Cloud Engineer', 'FULL_TIME', '2022-01-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4014, 1014, 'Northstar IT', 'QA Automation Engineer', 'FULL_TIME', '2023-02-01', '2024-06-28', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4015, 1015, 'Asterion Software', 'DevOps Engineer', 'FULL_TIME', '2024-03-01', '2025-07-28', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4016, 1016, 'InnovaWorks', 'Data Analyst', 'FULL_TIME', '2020-04-01', '2021-08-29', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4017, 1017, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2021-05-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4018, 1018, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2022-06-01', '2023-10-31', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4019, 1019, 'Vertex Digital', 'Senior Data Engineer', 'FULL_TIME', '2023-07-01', '2024-11-30', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4020, 1020, 'CloudAxis Technologies', 'Backend Developer', 'FULL_TIME', '2024-08-01', '2026-01-02', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4021, 1021, 'DataBridge Labs', 'Cloud Engineer', 'FULL_TIME', '2020-09-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4022, 1022, 'Northstar IT', 'QA Automation Engineer', 'FULL_TIME', '2021-10-01', '2023-03-06', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4023, 1023, 'Asterion Software', 'DevOps Engineer', 'FULL_TIME', '2022-11-01', '2024-04-06', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4024, 1024, 'InnovaWorks', 'Data Analyst', 'FULL_TIME', '2023-12-01', '2025-05-07', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4025, 1025, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2024-01-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4026, 1026, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2020-02-01', '2021-07-10', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4027, 1027, 'Vertex Digital', 'Senior Data Engineer', 'FULL_TIME', '2021-03-01', '2022-08-09', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4028, 1028, 'CloudAxis Technologies', 'Backend Developer', 'FULL_TIME', '2022-04-01', '2023-09-10', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4029, 1029, 'DataBridge Labs', 'Cloud Engineer', 'FULL_TIME', '2023-05-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4030, 1030, 'Northstar IT', 'QA Automation Engineer', 'FULL_TIME', '2024-06-01', '2025-11-12', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4031, 1031, 'Asterion Software', 'DevOps Engineer', 'FULL_TIME', '2020-07-01', '2021-12-13', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4032, 1032, 'InnovaWorks', 'Data Analyst', 'FULL_TIME', '2021-08-01', '2023-01-14', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4033, 1033, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2022-09-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4034, 1034, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2023-10-01', '2025-03-17', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4035, 1035, 'Vertex Digital', 'Senior Data Engineer', 'FULL_TIME', '2024-11-01', '2026-04-19', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4036, 1036, 'CloudAxis Technologies', 'Backend Developer', 'FULL_TIME', '2020-12-01', '2022-05-20', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4037, 1037, 'DataBridge Labs', 'Cloud Engineer', 'FULL_TIME', '2021-01-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4038, 1038, 'Northstar IT', 'QA Automation Engineer', 'FULL_TIME', '2022-02-01', '2023-07-23', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4039, 1039, 'Asterion Software', 'DevOps Engineer', 'FULL_TIME', '2023-03-01', '2024-08-20', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4040, 1040, 'InnovaWorks', 'Data Analyst', 'FULL_TIME', '2024-04-01', '2025-09-22', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4041, 1041, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2020-05-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4042, 1042, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2021-06-01', '2022-11-24', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4043, 1043, 'Vertex Digital', 'Senior Data Engineer', 'FULL_TIME', '2022-07-01', '2023-12-25', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4044, 1044, 'CloudAxis Technologies', 'Backend Developer', 'FULL_TIME', '2023-08-01', '2025-01-25', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4045, 1045, 'DataBridge Labs', 'Cloud Engineer', 'FULL_TIME', '2024-09-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4046, 1046, 'Northstar IT', 'QA Automation Engineer', 'FULL_TIME', '2020-10-01', '2022-03-30', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4047, 1047, 'Asterion Software', 'DevOps Engineer', 'FULL_TIME', '2021-11-01', '2023-05-01', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4048, 1048, 'InnovaWorks', 'Data Analyst', 'FULL_TIME', '2022-12-01', '2024-05-31', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4049, 1049, 'TechNova Solutions', 'Data Engineer', 'FULL_TIME', '2023-01-01', NULL, 1, 'Worked on enterprise software delivery and cross-functional engineering initiatives.'),
(4050, 1050, 'BluePeak Systems', 'Software Engineer', 'FULL_TIME', '2024-02-01', '2025-08-03', 0, 'Worked on enterprise software delivery and cross-functional engineering initiatives.');

INSERT INTO hr_source_db.skills VALUES
(1, 'SQL', 'Database'),
(2, 'Python', 'Programming'),
(3, 'PySpark', 'Data Engineering'),
(4, 'Java', 'Programming'),
(5, 'AWS', 'Cloud'),
(6, 'Azure', 'Cloud'),
(7, 'GCP', 'Cloud'),
(8, 'Databricks', 'Data Engineering'),
(9, 'Airflow', 'Orchestration'),
(10, 'Kafka', 'Streaming'),
(11, 'Snowflake', 'Database'),
(12, 'Spark', 'Data Engineering'),
(13, 'Terraform', 'DevOps'),
(14, 'Docker', 'DevOps'),
(15, 'Kubernetes', 'DevOps'),
(16, 'Selenium', 'Testing'),
(17, 'Cypress', 'Testing'),
(18, 'React', 'Frontend'),
(19, 'Node.js', 'Backend'),
(20, 'Spring Boot', 'Backend');

INSERT INTO hr_source_db.candidate_skills VALUES
(1001, 1, 'BEGINNER', 0.5, 1),
(1001, 4, 'INTERMEDIATE', 1.0, 0),
(1001, 8, 'ADVANCED', 1.5, 0),
(1002, 2, 'INTERMEDIATE', 1.0, 1),
(1002, 5, 'ADVANCED', 1.5, 0),
(1002, 9, 'BEGINNER', 2.0, 0),
(1003, 3, 'ADVANCED', 1.5, 1),
(1003, 6, 'BEGINNER', 2.0, 0),
(1003, 10, 'INTERMEDIATE', 2.5, 0),
(1004, 4, 'BEGINNER', 2.0, 1),
(1004, 7, 'INTERMEDIATE', 2.5, 0),
(1004, 11, 'ADVANCED', 3.0, 0),
(1005, 5, 'INTERMEDIATE', 2.5, 1),
(1005, 8, 'ADVANCED', 3.0, 0),
(1005, 12, 'BEGINNER', 3.5, 0),
(1006, 6, 'ADVANCED', 3.0, 1),
(1006, 9, 'BEGINNER', 3.5, 0),
(1006, 13, 'INTERMEDIATE', 4.0, 0),
(1007, 7, 'BEGINNER', 3.5, 1),
(1007, 10, 'INTERMEDIATE', 4.0, 0),
(1007, 14, 'ADVANCED', 0.5, 0),
(1008, 8, 'INTERMEDIATE', 4.0, 1),
(1008, 11, 'ADVANCED', 0.5, 0),
(1008, 15, 'BEGINNER', 1.0, 0),
(1009, 9, 'ADVANCED', 0.5, 1),
(1009, 12, 'BEGINNER', 1.0, 0),
(1009, 16, 'INTERMEDIATE', 1.5, 0),
(1010, 10, 'BEGINNER', 1.0, 1),
(1010, 13, 'INTERMEDIATE', 1.5, 0),
(1010, 17, 'ADVANCED', 2.0, 0),
(1011, 11, 'INTERMEDIATE', 1.5, 1),
(1011, 14, 'ADVANCED', 2.0, 0),
(1011, 18, 'BEGINNER', 2.5, 0),
(1012, 12, 'ADVANCED', 2.0, 1),
(1012, 15, 'BEGINNER', 2.5, 0),
(1012, 19, 'INTERMEDIATE', 3.0, 0),
(1013, 1, 'BEGINNER', 2.5, 1),
(1013, 16, 'INTERMEDIATE', 3.0, 0),
(1013, 20, 'ADVANCED', 3.5, 0),
(1014, 2, 'INTERMEDIATE', 3.0, 1),
(1014, 17, 'ADVANCED', 3.5, 0),
(1014, 1, 'BEGINNER', 4.0, 0),
(1015, 3, 'ADVANCED', 3.5, 1),
(1015, 18, 'BEGINNER', 4.0, 0),
(1015, 2, 'INTERMEDIATE', 0.5, 0),
(1016, 4, 'BEGINNER', 4.0, 1),
(1016, 19, 'INTERMEDIATE', 0.5, 0),
(1016, 3, 'ADVANCED', 1.0, 0),
(1017, 5, 'INTERMEDIATE', 0.5, 1),
(1017, 20, 'ADVANCED', 1.0, 0),
(1017, 4, 'BEGINNER', 1.5, 0),
(1018, 6, 'ADVANCED', 1.0, 1),
(1018, 1, 'BEGINNER', 1.5, 0),
(1018, 5, 'INTERMEDIATE', 2.0, 0),
(1019, 7, 'BEGINNER', 1.5, 1),
(1019, 2, 'INTERMEDIATE', 2.0, 0),
(1019, 6, 'ADVANCED', 2.5, 0),
(1020, 8, 'INTERMEDIATE', 2.0, 1),
(1020, 3, 'ADVANCED', 2.5, 0),
(1020, 7, 'BEGINNER', 3.0, 0),
(1021, 9, 'ADVANCED', 2.5, 1),
(1021, 4, 'BEGINNER', 3.0, 0),
(1021, 8, 'INTERMEDIATE', 3.5, 0),
(1022, 10, 'BEGINNER', 3.0, 1),
(1022, 5, 'INTERMEDIATE', 3.5, 0),
(1022, 9, 'ADVANCED', 4.0, 0),
(1023, 11, 'INTERMEDIATE', 3.5, 1),
(1023, 6, 'ADVANCED', 4.0, 0),
(1023, 10, 'BEGINNER', 0.5, 0),
(1024, 12, 'ADVANCED', 4.0, 1),
(1024, 7, 'BEGINNER', 0.5, 0),
(1024, 11, 'INTERMEDIATE', 1.0, 0),
(1025, 1, 'BEGINNER', 0.5, 1),
(1025, 8, 'INTERMEDIATE', 1.0, 0),
(1025, 12, 'ADVANCED', 1.5, 0),
(1026, 2, 'INTERMEDIATE', 1.0, 1),
(1026, 9, 'ADVANCED', 1.5, 0),
(1026, 13, 'BEGINNER', 2.0, 0),
(1027, 3, 'ADVANCED', 1.5, 1),
(1027, 10, 'BEGINNER', 2.0, 0),
(1027, 14, 'INTERMEDIATE', 2.5, 0),
(1028, 4, 'BEGINNER', 2.0, 1),
(1028, 11, 'INTERMEDIATE', 2.5, 0),
(1028, 15, 'ADVANCED', 3.0, 0),
(1029, 5, 'INTERMEDIATE', 2.5, 1),
(1029, 12, 'ADVANCED', 3.0, 0),
(1029, 16, 'BEGINNER', 3.5, 0),
(1030, 6, 'ADVANCED', 3.0, 1),
(1030, 13, 'BEGINNER', 3.5, 0),
(1030, 17, 'INTERMEDIATE', 4.0, 0),
(1031, 7, 'BEGINNER', 3.5, 1),
(1031, 14, 'INTERMEDIATE', 4.0, 0),
(1031, 18, 'ADVANCED', 0.5, 0),
(1032, 8, 'INTERMEDIATE', 4.0, 1),
(1032, 15, 'ADVANCED', 0.5, 0),
(1032, 19, 'BEGINNER', 1.0, 0),
(1033, 9, 'ADVANCED', 0.5, 1),
(1033, 16, 'BEGINNER', 1.0, 0),
(1033, 20, 'INTERMEDIATE', 1.5, 0),
(1034, 10, 'BEGINNER', 1.0, 1),
(1034, 17, 'INTERMEDIATE', 1.5, 0),
(1034, 1, 'ADVANCED', 2.0, 0),
(1035, 11, 'INTERMEDIATE', 1.5, 1),
(1035, 18, 'ADVANCED', 2.0, 0),
(1035, 2, 'BEGINNER', 2.5, 0),
(1036, 12, 'ADVANCED', 2.0, 1),
(1036, 19, 'BEGINNER', 2.5, 0),
(1036, 3, 'INTERMEDIATE', 3.0, 0),
(1037, 1, 'BEGINNER', 2.5, 1),
(1037, 20, 'INTERMEDIATE', 3.0, 0),
(1037, 4, 'ADVANCED', 3.5, 0),
(1038, 2, 'INTERMEDIATE', 3.0, 1),
(1038, 1, 'ADVANCED', 3.5, 0),
(1038, 5, 'BEGINNER', 4.0, 0),
(1039, 3, 'ADVANCED', 3.5, 1),
(1039, 2, 'BEGINNER', 4.0, 0),
(1039, 6, 'INTERMEDIATE', 0.5, 0),
(1040, 4, 'BEGINNER', 4.0, 1),
(1040, 3, 'INTERMEDIATE', 0.5, 0),
(1040, 7, 'ADVANCED', 1.0, 0),
(1041, 5, 'INTERMEDIATE', 0.5, 1),
(1041, 4, 'ADVANCED', 1.0, 0),
(1041, 8, 'BEGINNER', 1.5, 0),
(1042, 6, 'ADVANCED', 1.0, 1),
(1042, 5, 'BEGINNER', 1.5, 0),
(1042, 9, 'INTERMEDIATE', 2.0, 0),
(1043, 7, 'BEGINNER', 1.5, 1),
(1043, 6, 'INTERMEDIATE', 2.0, 0),
(1043, 10, 'ADVANCED', 2.5, 0),
(1044, 8, 'INTERMEDIATE', 2.0, 1),
(1044, 7, 'ADVANCED', 2.5, 0),
(1044, 11, 'BEGINNER', 3.0, 0),
(1045, 9, 'ADVANCED', 2.5, 1),
(1045, 8, 'BEGINNER', 3.0, 0),
(1045, 12, 'INTERMEDIATE', 3.5, 0),
(1046, 10, 'BEGINNER', 3.0, 1),
(1046, 9, 'INTERMEDIATE', 3.5, 0),
(1046, 13, 'ADVANCED', 4.0, 0),
(1047, 11, 'INTERMEDIATE', 3.5, 1),
(1047, 10, 'ADVANCED', 4.0, 0),
(1047, 14, 'BEGINNER', 0.5, 0),
(1048, 12, 'ADVANCED', 4.0, 1),
(1048, 11, 'BEGINNER', 0.5, 0),
(1048, 15, 'INTERMEDIATE', 1.0, 0),
(1049, 1, 'BEGINNER', 0.5, 1),
(1049, 12, 'INTERMEDIATE', 1.0, 0),
(1049, 16, 'ADVANCED', 1.5, 0),
(1050, 2, 'INTERMEDIATE', 1.0, 1),
(1050, 13, 'ADVANCED', 1.5, 0),
(1050, 17, 'BEGINNER', 2.0, 0);

INSERT INTO hr_source_db.candidate_certifications VALUES
(5001, 1001, 'AWS Certified Cloud Practitioner', 'Amazon Web Services', '2023-01-10', NULL, 'CRED-1001-1'),
(5002, 1003, 'Databricks Data Engineer Associate', 'Databricks', '2024-02-10', NULL, 'CRED-1003-2'),
(5003, 1005, 'Google Associate Cloud Engineer', 'Google Cloud', '2025-03-10', NULL, 'CRED-1005-3'),
(5004, 1007, 'Microsoft Azure Fundamentals', 'Microsoft', '2023-04-10', NULL, 'CRED-1007-4'),
(5005, 1009, 'Oracle Java SE Certification', 'Oracle', '2024-05-10', NULL, 'CRED-1009-5'),
(5006, 1011, 'AWS Certified Cloud Practitioner', 'Amazon Web Services', '2025-06-10', NULL, 'CRED-1011-6'),
(5007, 1013, 'Databricks Data Engineer Associate', 'Databricks', '2023-07-10', NULL, 'CRED-1013-7'),
(5008, 1015, 'Google Associate Cloud Engineer', 'Google Cloud', '2024-08-10', NULL, 'CRED-1015-8'),
(5009, 1017, 'Microsoft Azure Fundamentals', 'Microsoft', '2025-09-10', NULL, 'CRED-1017-9'),
(5010, 1019, 'Oracle Java SE Certification', 'Oracle', '2023-10-10', NULL, 'CRED-1019-10'),
(5011, 1021, 'AWS Certified Cloud Practitioner', 'Amazon Web Services', '2024-11-10', NULL, 'CRED-1021-11'),
(5012, 1023, 'Databricks Data Engineer Associate', 'Databricks', '2025-12-10', NULL, 'CRED-1023-12'),
(5013, 1025, 'Google Associate Cloud Engineer', 'Google Cloud', '2023-01-10', NULL, 'CRED-1025-13'),
(5014, 1027, 'Microsoft Azure Fundamentals', 'Microsoft', '2024-02-10', NULL, 'CRED-1027-14'),
(5015, 1029, 'Oracle Java SE Certification', 'Oracle', '2025-03-10', NULL, 'CRED-1029-15'),
(5016, 1031, 'AWS Certified Cloud Practitioner', 'Amazon Web Services', '2023-04-10', NULL, 'CRED-1031-16'),
(5017, 1033, 'Databricks Data Engineer Associate', 'Databricks', '2024-05-10', NULL, 'CRED-1033-17'),
(5018, 1035, 'Google Associate Cloud Engineer', 'Google Cloud', '2025-06-10', NULL, 'CRED-1035-18'),
(5019, 1037, 'Microsoft Azure Fundamentals', 'Microsoft', '2023-07-10', NULL, 'CRED-1037-19'),
(5020, 1039, 'Oracle Java SE Certification', 'Oracle', '2024-08-10', NULL, 'CRED-1039-20');

INSERT INTO hr_source_db.candidate_projects VALUES
(6001, 1001, 'Customer 360 Data Platform', 'Banking', 'Data Engineer', 'Python, SQL, PySpark, AWS', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6002, 1002, 'Payments Modernization', 'FinTech', 'Software Engineer', 'Java, Spring Boot, Kafka', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6003, 1003, 'Cloud Migration', 'Cloud', 'Senior Data Engineer', 'Databricks, Spark, Airflow', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6004, 1004, 'Recruitment Analytics', 'HR Tech', 'Backend Developer', 'Python, SQL, Snowflake', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6005, 1005, 'E-commerce Data Lake', 'Retail', 'Cloud Engineer', 'AWS, Terraform, Docker', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6006, 1006, 'Customer 360 Data Platform', 'Banking', 'QA Automation Engineer', 'Python, SQL, PySpark, AWS', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6007, 1007, 'Payments Modernization', 'FinTech', 'DevOps Engineer', 'Java, Spring Boot, Kafka', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6008, 1008, 'Cloud Migration', 'Cloud', 'Data Analyst', 'Databricks, Spark, Airflow', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6009, 1009, 'Recruitment Analytics', 'HR Tech', 'Data Engineer', 'Python, SQL, Snowflake', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6010, 1010, 'E-commerce Data Lake', 'Retail', 'Software Engineer', 'AWS, Terraform, Docker', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6011, 1011, 'Customer 360 Data Platform', 'Banking', 'Senior Data Engineer', 'Python, SQL, PySpark, AWS', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6012, 1012, 'Payments Modernization', 'FinTech', 'Backend Developer', 'Java, Spring Boot, Kafka', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6013, 1013, 'Cloud Migration', 'Cloud', 'Cloud Engineer', 'Databricks, Spark, Airflow', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6014, 1014, 'Recruitment Analytics', 'HR Tech', 'QA Automation Engineer', 'Python, SQL, Snowflake', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6015, 1015, 'E-commerce Data Lake', 'Retail', 'DevOps Engineer', 'AWS, Terraform, Docker', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6016, 1016, 'Customer 360 Data Platform', 'Banking', 'Data Analyst', 'Python, SQL, PySpark, AWS', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6017, 1017, 'Payments Modernization', 'FinTech', 'Data Engineer', 'Java, Spring Boot, Kafka', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6018, 1018, 'Cloud Migration', 'Cloud', 'Software Engineer', 'Databricks, Spark, Airflow', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6019, 1019, 'Recruitment Analytics', 'HR Tech', 'Senior Data Engineer', 'Python, SQL, Snowflake', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6020, 1020, 'E-commerce Data Lake', 'Retail', 'Backend Developer', 'AWS, Terraform, Docker', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6021, 1021, 'Customer 360 Data Platform', 'Banking', 'Cloud Engineer', 'Python, SQL, PySpark, AWS', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6022, 1022, 'Payments Modernization', 'FinTech', 'QA Automation Engineer', 'Java, Spring Boot, Kafka', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6023, 1023, 'Cloud Migration', 'Cloud', 'DevOps Engineer', 'Databricks, Spark, Airflow', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6024, 1024, 'Recruitment Analytics', 'HR Tech', 'Data Analyst', 'Python, SQL, Snowflake', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6025, 1025, 'E-commerce Data Lake', 'Retail', 'Data Engineer', 'AWS, Terraform, Docker', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6026, 1026, 'Customer 360 Data Platform', 'Banking', 'Software Engineer', 'Python, SQL, PySpark, AWS', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6027, 1027, 'Payments Modernization', 'FinTech', 'Senior Data Engineer', 'Java, Spring Boot, Kafka', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6028, 1028, 'Cloud Migration', 'Cloud', 'Backend Developer', 'Databricks, Spark, Airflow', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6029, 1029, 'Recruitment Analytics', 'HR Tech', 'Cloud Engineer', 'Python, SQL, Snowflake', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6030, 1030, 'E-commerce Data Lake', 'Retail', 'QA Automation Engineer', 'AWS, Terraform, Docker', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6031, 1031, 'Customer 360 Data Platform', 'Banking', 'DevOps Engineer', 'Python, SQL, PySpark, AWS', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6032, 1032, 'Payments Modernization', 'FinTech', 'Data Analyst', 'Java, Spring Boot, Kafka', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.'),
(6033, 1033, 'Cloud Migration', 'Cloud', 'Data Engineer', 'Databricks, Spark, Airflow', '2024-01-01', '2025-06-30', 'Contributed to design, development, testing and production support.'),
(6034, 1034, 'Recruitment Analytics', 'HR Tech', 'Software Engineer', 'Python, SQL, Snowflake', '2022-01-01', '2023-06-30', 'Contributed to design, development, testing and production support.'),
(6035, 1035, 'E-commerce Data Lake', 'Retail', 'Senior Data Engineer', 'AWS, Terraform, Docker', '2023-01-01', '2024-06-30', 'Contributed to design, development, testing and production support.');

INSERT INTO hr_source_db.recruiters VALUES
(701, 'Ananya Rao', 'ananya.rao@talent-example.com', '+91-9000000001', 'Technology Hiring', 1),
(702, 'Rahul Menon', 'rahul.menon@talent-example.com', '+91-9000000002', 'Cloud & Data Hiring', 1),
(703, 'Priya Shah', 'priya.shah@talent-example.com', '+91-9000000003', 'Engineering Hiring', 1);

INSERT INTO hr_source_db.jobs VALUES
(801, 'Senior Data Engineer', 'Data Engineering', 'Hyderabad', 'FULL_TIME', 4, 8, 1800000, 3000000, 'OPEN', '2025-10-01', 702),
(802, 'Python Backend Engineer', 'Engineering', 'Bengaluru', 'FULL_TIME', 3, 6, 1400000, 2400000, 'OPEN', '2025-10-05', 703),
(803, 'Cloud Data Engineer', 'Cloud Platform', 'Pune', 'FULL_TIME', 2, 5, 1200000, 2200000, 'OPEN', '2025-10-10', 702),
(804, 'QA Automation Engineer', 'Quality Engineering', 'Chennai', 'FULL_TIME', 2, 6, 900000, 1800000, 'OPEN', '2025-10-12', 703),
(805, 'Data Analyst', 'Analytics', 'Hyderabad', 'FULL_TIME', 1, 4, 700000, 1400000, 'CLOSED', '2025-09-15', 701);

INSERT INTO hr_source_db.job_applications VALUES
(9001, 1001, 801, 701, '2025-10-15', 'APPLIED', 'CV-1001-v1', 'LinkedIn'),
(9002, 1002, 802, 702, '2025-10-16', 'SCREENING', 'CV-1002-v1', 'Naukri'),
(9003, 1003, 803, 703, '2025-10-17', 'TECHNICAL', 'CV-1003-v1', 'Employee Referral'),
(9004, 1004, 804, 701, '2025-10-18', 'REJECTED', 'CV-1004-v1', 'Company Website'),
(9005, 1005, 805, 702, '2025-10-19', 'OFFERED', 'CV-1005-v1', 'Recruitment Agency'),
(9006, 1006, 801, 703, '2025-10-20', 'APPLIED', 'CV-1006-v1', 'LinkedIn'),
(9007, 1007, 802, 701, '2025-10-21', 'SCREENING', 'CV-1007-v1', 'Naukri'),
(9008, 1008, 803, 702, '2025-10-22', 'TECHNICAL', 'CV-1008-v1', 'Employee Referral'),
(9009, 1009, 804, 703, '2025-10-23', 'REJECTED', 'CV-1009-v1', 'Company Website'),
(9010, 1010, 805, 701, '2025-10-24', 'OFFERED', 'CV-1010-v1', 'Recruitment Agency'),
(9011, 1011, 801, 702, '2025-10-25', 'APPLIED', 'CV-1011-v1', 'LinkedIn'),
(9012, 1012, 802, 703, '2025-10-26', 'SCREENING', 'CV-1012-v1', 'Naukri'),
(9013, 1013, 803, 701, '2025-10-27', 'TECHNICAL', 'CV-1013-v1', 'Employee Referral'),
(9014, 1014, 804, 702, '2025-10-28', 'REJECTED', 'CV-1014-v1', 'Company Website'),
(9015, 1015, 805, 703, '2025-10-29', 'OFFERED', 'CV-1015-v1', 'Recruitment Agency'),
(9016, 1016, 801, 701, '2025-10-30', 'APPLIED', 'CV-1016-v1', 'LinkedIn'),
(9017, 1017, 802, 702, '2025-10-31', 'SCREENING', 'CV-1017-v1', 'Naukri'),
(9018, 1018, 803, 703, '2025-11-01', 'TECHNICAL', 'CV-1018-v1', 'Employee Referral'),
(9019, 1019, 804, 701, '2025-11-02', 'REJECTED', 'CV-1019-v1', 'Company Website'),
(9020, 1020, 805, 702, '2025-11-03', 'OFFERED', 'CV-1020-v1', 'Recruitment Agency'),
(9021, 1021, 801, 703, '2025-11-04', 'APPLIED', 'CV-1021-v1', 'LinkedIn'),
(9022, 1022, 802, 701, '2025-11-05', 'SCREENING', 'CV-1022-v1', 'Naukri'),
(9023, 1023, 803, 702, '2025-11-06', 'TECHNICAL', 'CV-1023-v1', 'Employee Referral'),
(9024, 1024, 804, 703, '2025-11-07', 'REJECTED', 'CV-1024-v1', 'Company Website'),
(9025, 1025, 805, 701, '2025-11-08', 'OFFERED', 'CV-1025-v1', 'Recruitment Agency'),
(9026, 1026, 801, 702, '2025-11-09', 'APPLIED', 'CV-1026-v1', 'LinkedIn'),
(9027, 1027, 802, 703, '2025-11-10', 'SCREENING', 'CV-1027-v1', 'Naukri'),
(9028, 1028, 803, 701, '2025-11-11', 'TECHNICAL', 'CV-1028-v1', 'Employee Referral'),
(9029, 1029, 804, 702, '2025-11-12', 'REJECTED', 'CV-1029-v1', 'Company Website'),
(9030, 1030, 805, 703, '2025-11-13', 'OFFERED', 'CV-1030-v1', 'Recruitment Agency'),
(9031, 1031, 801, 701, '2025-11-14', 'APPLIED', 'CV-1031-v1', 'LinkedIn'),
(9032, 1032, 802, 702, '2025-11-15', 'SCREENING', 'CV-1032-v1', 'Naukri'),
(9033, 1033, 803, 703, '2025-11-16', 'TECHNICAL', 'CV-1033-v1', 'Employee Referral'),
(9034, 1034, 804, 701, '2025-11-17', 'REJECTED', 'CV-1034-v1', 'Company Website'),
(9035, 1035, 805, 702, '2025-11-18', 'OFFERED', 'CV-1035-v1', 'Recruitment Agency'),
(9036, 1036, 801, 703, '2025-11-19', 'APPLIED', 'CV-1036-v1', 'LinkedIn'),
(9037, 1037, 802, 701, '2025-11-20', 'SCREENING', 'CV-1037-v1', 'Naukri'),
(9038, 1038, 803, 702, '2025-11-21', 'TECHNICAL', 'CV-1038-v1', 'Employee Referral'),
(9039, 1039, 804, 703, '2025-11-22', 'REJECTED', 'CV-1039-v1', 'Company Website'),
(9040, 1040, 805, 701, '2025-11-23', 'OFFERED', 'CV-1040-v1', 'Recruitment Agency'),
(9041, 1041, 801, 702, '2025-11-24', 'APPLIED', 'CV-1041-v1', 'LinkedIn'),
(9042, 1042, 802, 703, '2025-11-25', 'SCREENING', 'CV-1042-v1', 'Naukri'),
(9043, 1043, 803, 701, '2025-11-26', 'TECHNICAL', 'CV-1043-v1', 'Employee Referral'),
(9044, 1044, 804, 702, '2025-11-27', 'REJECTED', 'CV-1044-v1', 'Company Website'),
(9045, 1045, 805, 703, '2025-11-28', 'OFFERED', 'CV-1045-v1', 'Recruitment Agency'),
(9046, 1046, 801, 701, '2025-10-15', 'APPLIED', 'CV-1046-v1', 'LinkedIn'),
(9047, 1047, 802, 702, '2025-10-16', 'SCREENING', 'CV-1047-v1', 'Naukri'),
(9048, 1048, 803, 703, '2025-10-17', 'TECHNICAL', 'CV-1048-v1', 'Employee Referral'),
(9049, 1049, 804, 701, '2025-10-18', 'REJECTED', 'CV-1049-v1', 'Company Website'),
(9050, 1050, 805, 702, '2025-10-19', 'OFFERED', 'CV-1050-v1', 'Recruitment Agency');

INSERT INTO hr_source_db.interviews VALUES
(10001, 9001, 'HR_SCREEN', 'VIDEO', '2025-11-01', 'A. Kumar 10:00:00', 'COMPLETED', 60.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10002, 9002, 'TECHNICAL_1', 'PHONE', '2025-11-02', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10003, 9003, 'TECHNICAL_2', 'IN_PERSON', '2025-11-03', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10004, 9004, 'MANAGERIAL', 'VIDEO', '2025-11-04', 'A. Kumar 10:00:00', 'COMPLETED', 63.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10005, 9005, 'HR_SCREEN', 'PHONE', '2025-11-05', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10006, 9006, 'TECHNICAL_1', 'IN_PERSON', '2025-11-06', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10007, 9007, 'TECHNICAL_2', 'VIDEO', '2025-11-07', 'A. Kumar 10:00:00', 'COMPLETED', 66.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10008, 9008, 'MANAGERIAL', 'PHONE', '2025-11-08', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10009, 9009, 'HR_SCREEN', 'IN_PERSON', '2025-11-09', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10010, 9010, 'TECHNICAL_1', 'VIDEO', '2025-11-10', 'A. Kumar 10:00:00', 'COMPLETED', 69.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10011, 9011, 'TECHNICAL_2', 'PHONE', '2025-11-11', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10012, 9012, 'MANAGERIAL', 'IN_PERSON', '2025-11-12', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10013, 9013, 'HR_SCREEN', 'VIDEO', '2025-11-13', 'A. Kumar 10:00:00', 'COMPLETED', 72.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10014, 9014, 'TECHNICAL_1', 'PHONE', '2025-11-14', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10015, 9015, 'TECHNICAL_2', 'IN_PERSON', '2025-11-15', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10016, 9016, 'MANAGERIAL', 'VIDEO', '2025-11-16', 'A. Kumar 10:00:00', 'COMPLETED', 75.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10017, 9017, 'HR_SCREEN', 'PHONE', '2025-11-17', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10018, 9018, 'TECHNICAL_1', 'IN_PERSON', '2025-11-18', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10019, 9019, 'TECHNICAL_2', 'VIDEO', '2025-11-19', 'A. Kumar 10:00:00', 'COMPLETED', 78.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10020, 9020, 'MANAGERIAL', 'PHONE', '2025-11-20', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10021, 9021, 'HR_SCREEN', 'IN_PERSON', '2025-11-21', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10022, 9022, 'TECHNICAL_1', 'VIDEO', '2025-11-22', 'A. Kumar 10:00:00', 'COMPLETED', 81.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10023, 9023, 'TECHNICAL_2', 'PHONE', '2025-11-23', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10024, 9024, 'MANAGERIAL', 'IN_PERSON', '2025-11-24', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10025, 9025, 'HR_SCREEN', 'VIDEO', '2025-11-25', 'A. Kumar 10:00:00', 'COMPLETED', 84.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10026, 9026, 'TECHNICAL_1', 'PHONE', '2025-11-26', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10027, 9027, 'TECHNICAL_2', 'IN_PERSON', '2025-11-27', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL),
(10028, 9028, 'MANAGERIAL', 'VIDEO', '2025-11-28', 'A. Kumar 10:00:00', 'COMPLETED', 87.0, 'Discussed role fit, technical fundamentals and project experience.'),
(10029, 9029, 'HR_SCREEN', 'PHONE', '2025-11-29', 'S. Iyer 10:00:00', 'SCHEDULED', NULL, NULL),
(10030, 9030, 'TECHNICAL_1', 'IN_PERSON', '2025-11-30', 'M. Reddy 10:00:00', 'CANCELLED', NULL, NULL);

INSERT INTO hr_source_db.offers VALUES
(11001, 9001, 1200000, 'INR', '2025-12-01', '2026-01-15', 'EXTENDED', 10),
(11002, 9002, 1325000, 'INR', '2025-12-02', '2026-01-16', 'ACCEPTED', 15),
(11003, 9003, 1450000, 'INR', '2025-12-03', '2026-01-17', 'DECLINED', 20),
(11004, 9004, 1575000, 'INR', '2025-12-04', '2026-01-18', 'PENDING', 10),
(11005, 9005, 1700000, 'INR', '2025-12-05', '2026-01-19', 'EXTENDED', 15),
(11006, 9006, 1825000, 'INR', '2025-12-06', '2026-01-20', 'ACCEPTED', 20),
(11007, 9007, 1950000, 'INR', '2025-12-07', '2026-01-21', 'DECLINED', 10),
(11008, 9008, 2075000, 'INR', '2025-12-08', '2026-01-22', 'PENDING', 15);

-- SOURCE-TO-TARGET LOAD
-- Load parent tables before child tables to satisfy foreign keys.
INSERT INTO hr_target_db.candidates
SELECT candidate_id, TRIM(first_name), TRIM(last_name), date_of_birth, gender,
       LOWER(TRIM(email)), phone, total_experience_years, current_ctc, expected_ctc,
       notice_period_days, UPPER(TRIM(source_channel)), UPPER(TRIM(profile_status)),
       created_at, updated_at
FROM hr_source_db.candidates;
INSERT INTO hr_target_db.candidate_addresses
SELECT address_id, candidate_id, UPPER(TRIM(address_type)), TRIM(city), TRIM(state),
       TRIM(country), postal_code, is_current
FROM hr_source_db.candidate_addresses;
INSERT INTO hr_target_db.candidate_education
SELECT education_id, candidate_id, TRIM(qualification), TRIM(specialization),
       TRIM(institution), TRIM(university), graduation_year, TRIM(grade)
FROM hr_source_db.candidate_education;
INSERT INTO hr_target_db.candidate_experience
SELECT experience_id, candidate_id, TRIM(employer_name), TRIM(job_title),
       UPPER(TRIM(employment_type)), start_date, end_date, is_current, TRIM(description)
FROM hr_source_db.candidate_experience;
INSERT INTO hr_target_db.skills
SELECT skill_id, TRIM(skill_name), TRIM(skill_category) FROM hr_source_db.skills;
INSERT INTO hr_target_db.candidate_skills
SELECT candidate_id, skill_id, UPPER(TRIM(proficiency_level)), years_experience, is_primary
FROM hr_source_db.candidate_skills;
INSERT INTO hr_target_db.candidate_certifications
SELECT certification_id, candidate_id, TRIM(certification_name), TRIM(issuing_organization),
       issue_date, expiry_date, credential_id
FROM hr_source_db.candidate_certifications;
INSERT INTO hr_target_db.candidate_projects
SELECT project_id, candidate_id, TRIM(project_name), TRIM(domain), TRIM(role_name),
       TRIM(technology_stack), start_date, end_date, TRIM(project_summary)
FROM hr_source_db.candidate_projects;
INSERT INTO hr_target_db.recruiters
SELECT recruiter_id, TRIM(recruiter_name), LOWER(TRIM(email)), phone, TRIM(team_name), is_active
FROM hr_source_db.recruiters;
INSERT INTO hr_target_db.jobs
SELECT job_id, TRIM(job_title), TRIM(department), TRIM(location), UPPER(TRIM(employment_type)),
       min_experience_years, max_experience_years, min_salary, max_salary,
       UPPER(TRIM(job_status)), opened_date, recruiter_id
FROM hr_source_db.jobs;
INSERT INTO hr_target_db.job_applications
SELECT application_id, candidate_id, job_id, recruiter_id, application_date,
       UPPER(TRIM(application_status)), resume_version, TRIM(referral_source)
FROM hr_source_db.job_applications;
INSERT INTO hr_target_db.interviews
SELECT interview_id, application_id, UPPER(TRIM(interview_round)), UPPER(TRIM(interview_type)),
       scheduled_at, TRIM(interviewer_name), UPPER(TRIM(interview_status)), score, TRIM(feedback)
FROM hr_source_db.interviews;
INSERT INTO hr_target_db.offers
SELECT offer_id, application_id, offered_ctc, UPPER(currency), offer_date, joining_date,
       UPPER(TRIM(offer_status)), variable_pay_pct
FROM hr_source_db.offers;

-- VALIDATION QUERIES
SELECT 'candidates' AS entity, (SELECT COUNT(*) FROM hr_source_db.candidates) AS source_count, (SELECT COUNT(*) FROM hr_target_db.candidates) AS target_count;
SELECT 'job_applications' AS entity, (SELECT COUNT(*) FROM hr_source_db.job_applications) AS source_count, (SELECT COUNT(*) FROM hr_target_db.job_applications) AS target_count;
SELECT 'candidate_skills' AS entity, (SELECT COUNT(*) FROM hr_source_db.candidate_skills) AS source_count, (SELECT COUNT(*) FROM hr_target_db.candidate_skills) AS target_count;
-- Check duplicate target candidate emails (expect zero rows)
SELECT email, COUNT(*) FROM hr_target_db.candidates GROUP BY email HAVING COUNT(*) > 1;
-- Check orphan applications (expect zero rows)
SELECT a.application_id
FROM hr_target_db.job_applications a
LEFT JOIN hr_target_db.candidates c ON c.candidate_id = a.candidate_id
LEFT JOIN hr_target_db.jobs j ON j.job_id = a.job_id
WHERE c.candidate_id IS NULL OR j.job_id IS NULL;
-- Example recruitment lifecycle report
SELECT c.candidate_id, CONCAT(c.first_name, ' ', c.last_name) AS candidate_name,
       j.job_title, a.application_status, COUNT(DISTINCT i.interview_id) AS interview_count,
       o.offer_status, o.offered_ctc
FROM hr_target_db.candidates c
JOIN hr_target_db.job_applications a ON a.candidate_id = c.candidate_id
JOIN hr_target_db.jobs j ON j.job_id = a.job_id
LEFT JOIN hr_target_db.interviews i ON i.application_id = a.application_id
LEFT JOIN hr_target_db.offers o ON o.application_id = a.application_id
GROUP BY c.candidate_id, candidate_name, j.job_title, a.application_status, o.offer_status, o.offered_ctc
ORDER BY c.candidate_id;

-- SOURCE-TO-TARGET MAPPING SUMMARY
-- candidates -> candidates: trim names, lowercase email, uppercase source_channel/profile_status
-- candidate_addresses -> candidate_addresses: trim address text, uppercase address_type
-- candidate_education -> candidate_education: trim qualification, institution, university, grade
-- candidate_experience -> candidate_experience: trim text, uppercase employment_type
-- skills -> skills: trim skill_name and skill_category
-- candidate_skills -> candidate_skills: uppercase proficiency_level
-- candidate_certifications -> candidate_certifications: trim certification and issuer
-- candidate_projects -> candidate_projects: trim project/domain/role/technology/summary
-- recruiters -> recruiters: lowercase email, trim recruiter/team names
-- jobs -> jobs: trim text, uppercase employment_type and job_status
-- job_applications -> job_applications: uppercase application_status, trim referral_source
-- interviews -> interviews: uppercase round/type/status, trim interviewer/feedback
-- offers -> offers: uppercase currency and offer_status
-- Note: This is a full initial load. For production incremental loads, add source_updated_at/CDC watermarks and MERGE/upsert logic.
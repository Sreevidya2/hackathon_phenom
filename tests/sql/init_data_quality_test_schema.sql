-- Isolated test schema derived from hr_candidate_recruitment_mysql.sql.
-- This script intentionally drops only data_quality_test and creates dedicated test tables.
DROP DATABASE IF EXISTS data_quality_test;
CREATE DATABASE data_quality_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE data_quality_test.source_candidates (
  candidate_id BIGINT,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  email VARCHAR(160) NOT NULL,
  profile_status VARCHAR(30) NOT NULL,
  expected_ctc DECIMAL(12,2) NULL,
  updated_at DATETIME NULL
);

CREATE TABLE data_quality_test.destination_candidates (
  candidate_id BIGINT,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  email VARCHAR(160) NOT NULL,
  profile_status VARCHAR(30) NOT NULL,
  expected_ctc DECIMAL(12,2) NULL,
  updated_at DATETIME NULL
);

CREATE TABLE data_quality_test.fresh_source (
  candidate_id BIGINT,
  updated_at DATETIME NULL
);

CREATE TABLE data_quality_test.empty_source (
  candidate_id BIGINT,
  updated_at DATETIME NULL
);

CREATE TABLE data_quality_test.stale_source (
  candidate_id BIGINT,
  updated_at DATETIME NULL
);

CREATE TABLE data_quality_test.null_source (
  candidate_id BIGINT,
  updated_at DATETIME NULL
);

CREATE TABLE data_quality_test.invalid_source (
  candidate_id BIGINT,
  updated_at VARCHAR(100) NULL
);

INSERT INTO data_quality_test.source_candidates VALUES
(1001, 'Aarav', 'Sharma', 'aarav@example.com', 'NEW', 632500.00, '2026-12-30 12:00:00'),
(1001, 'Aarav', 'Sharma', 'aarav@example.com', 'NEW', 632500.00, '2026-12-30 12:00:00'),
(1002, 'Ananya', 'Reddy', 'ananya@example.com', 'SCREENING', 792000.00, '2026-12-30 11:00:00'),
(1003, 'Rohan', 'Patel', 'rohan@example.com', 'IN_PROCESS', 962500.00, '2026-12-30 10:00:00');

INSERT INTO data_quality_test.destination_candidates VALUES
(1001, 'Aarav', 'Changed', 'aarav@example.com', 'NEW', 632500.00, '2026-12-30 12:00:00'),
(1002, 'Ananya', 'Reddy', 'ananya@example.com', 'SCREENING', 792000.00, '2026-12-30 11:00:00'),
(1004, 'Unexpected', 'Record', 'unexpected@example.com', 'NEW', 500000.00, '2026-12-30 10:00:00'),
(1004, 'Unexpected', 'Record', 'unexpected@example.com', 'NEW', 500000.00, '2026-12-30 10:00:00');

INSERT INTO data_quality_test.fresh_source VALUES
(1, '2026-12-30 12:00:00'),
(2, '2026-12-30 11:30:00');

INSERT INTO data_quality_test.stale_source VALUES
(1, '2020-01-01 00:00:00');

INSERT INTO data_quality_test.null_source VALUES
(1, NULL);

INSERT INTO data_quality_test.invalid_source VALUES
(1, 'not-a-timestamp'),
(2, NULL);

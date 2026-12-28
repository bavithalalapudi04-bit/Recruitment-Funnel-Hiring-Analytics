-- Recruitment Funnel & Hiring Analytics
-- Database: MySQL 8.0+
-- Dataset: fictional/synthetic practice data
-- Run this script in MySQL Workbench after placing the three CSV files in a local folder.

CREATE DATABASE IF NOT EXISTS recruitment_analytics;
USE recruitment_analytics;

-- 1. Create tables
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS applicants;
DROP TABLE IF EXISTS jobs;

CREATE TABLE applicants (
    applicant_id INT PRIMARY KEY,
    applicant_name VARCHAR(100),
    gender VARCHAR(30),
    location VARCHAR(100),
    source VARCHAR(50)
);

CREATE TABLE jobs (
    job_id INT PRIMARY KEY,
    job_title VARCHAR(100),
    department VARCHAR(100),
    location VARCHAR(100)
);

CREATE TABLE applications (
    application_id INT PRIMARY KEY,
    applicant_id INT NOT NULL,
    job_id INT NOT NULL,
    applied_date DATE,
    current_stage VARCHAR(50),
    status VARCHAR(30),
    offer_date DATE NULL,
    hired_date DATE NULL,
    CONSTRAINT fk_applicant FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    CONSTRAINT fk_job FOREIGN KEY (job_id) REFERENCES jobs(job_id)
);

-- 2. Import CSVs using MySQL Workbench > Table Data Import Wizard.
-- Import applicants.csv into applicants, jobs.csv into jobs, applications.csv into applications.
-- Ensure date columns are DATE and IDs are INT.

-- 3. Data quality checks
SELECT COUNT(*) AS applicant_rows FROM applicants;
SELECT COUNT(*) AS job_rows FROM jobs;
SELECT COUNT(*) AS application_rows FROM applications;

SELECT applicant_id, COUNT(*) AS duplicate_count
FROM applicants GROUP BY applicant_id HAVING COUNT(*) > 1;

SELECT application_id, COUNT(*) AS duplicate_count
FROM applications GROUP BY application_id HAVING COUNT(*) > 1;

SELECT COUNT(*) AS applications_missing_applicant
FROM applications a LEFT JOIN applicants p ON a.applicant_id = p.applicant_id
WHERE p.applicant_id IS NULL;

SELECT COUNT(*) AS applications_missing_job
FROM applications a LEFT JOIN jobs j ON a.job_id = j.job_id
WHERE j.job_id IS NULL;

SELECT
    SUM(applied_date IS NULL) AS missing_applied_dates,
    SUM(current_stage IS NULL OR current_stage = '') AS missing_stages,
    SUM(status IS NULL OR status = '') AS missing_status
FROM applications;

-- 4. Business analysis queries

-- Q1. Total unique applicants
SELECT COUNT(DISTINCT applicant_id) AS unique_applicants FROM applicants;

-- Q2. Total job openings
SELECT COUNT(*) AS total_jobs FROM jobs;

-- Q3. Total applications
SELECT COUNT(*) AS total_applications FROM applications;

-- Q4. Applications by recruitment stage
SELECT current_stage, COUNT(*) AS application_count
FROM applications
GROUP BY current_stage
ORDER BY FIELD(current_stage, 'Applied','Screening','Assessment','Interview','Offer','Hired');

-- Q5. Applications by status
SELECT status, COUNT(*) AS application_count
FROM applications GROUP BY status ORDER BY application_count DESC;

-- Q6. Applications by recruitment source
SELECT p.source, COUNT(*) AS applications
FROM applications a JOIN applicants p ON a.applicant_id = p.applicant_id
GROUP BY p.source ORDER BY applications DESC;

-- Q7. Hires by source
SELECT p.source, COUNT(*) AS hired_applications
FROM applications a JOIN applicants p ON a.applicant_id = p.applicant_id
WHERE a.status = 'Hired'
GROUP BY p.source ORDER BY hired_applications DESC;

-- Q8. Hire rate by source (hired applications / all applications from source)
SELECT p.source,
       COUNT(*) AS applications,
       SUM(a.status = 'Hired') AS hired_applications,
       ROUND(100.0 * SUM(a.status = 'Hired') / COUNT(*), 1) AS hire_rate_pct
FROM applications a JOIN applicants p ON a.applicant_id = p.applicant_id
GROUP BY p.source ORDER BY hire_rate_pct DESC;

-- Q9. Applications by department
SELECT j.department, COUNT(*) AS applications
FROM applications a JOIN jobs j ON a.job_id = j.job_id
GROUP BY j.department ORDER BY applications DESC;

-- Q10. Hires by department
SELECT j.department, COUNT(*) AS hires
FROM applications a JOIN jobs j ON a.job_id = j.job_id
WHERE a.status = 'Hired'
GROUP BY j.department ORDER BY hires DESC;

-- Q11. Application volume by job title
SELECT j.job_title, COUNT(*) AS applications
FROM applications a JOIN jobs j ON a.job_id = j.job_id
GROUP BY j.job_title ORDER BY applications DESC;

-- Q12. Monthly application trend
SELECT DATE_FORMAT(applied_date, '%Y-%m') AS application_month,
       COUNT(*) AS applications
FROM applications
GROUP BY DATE_FORMAT(applied_date, '%Y-%m')
ORDER BY application_month;

-- Q13. Average time to hire (only hired applications with both dates)
SELECT ROUND(AVG(DATEDIFF(hired_date, applied_date)), 1) AS avg_time_to_hire_days
FROM applications
WHERE status = 'Hired' AND hired_date IS NOT NULL AND applied_date IS NOT NULL;

-- Q14. Time to hire by department
SELECT j.department,
       ROUND(AVG(DATEDIFF(a.hired_date, a.applied_date)), 1) AS avg_time_to_hire_days
FROM applications a JOIN jobs j ON a.job_id = j.job_id
WHERE a.status = 'Hired' AND a.hired_date IS NOT NULL
GROUP BY j.department ORDER BY avg_time_to_hire_days;

-- Q15. Hyderabad applicant applications
SELECT p.applicant_name, p.location, j.job_title, a.applied_date, a.current_stage, a.status
FROM applications a
JOIN applicants p ON a.applicant_id = p.applicant_id
JOIN jobs j ON a.job_id = j.job_id
WHERE p.location = 'Hyderabad'
ORDER BY a.applied_date DESC;

-- Q16. Top 5 job titles by application volume
SELECT j.job_title, COUNT(*) AS applications
FROM applications a JOIN jobs j ON a.job_id = j.job_id
GROUP BY j.job_title
ORDER BY applications DESC
LIMIT 5;

-- Q17. Applicants who applied more than once
SELECT p.applicant_id, p.applicant_name, COUNT(*) AS applications_submitted
FROM applicants p JOIN applications a ON p.applicant_id = a.applicant_id
GROUP BY p.applicant_id, p.applicant_name
HAVING COUNT(*) > 1
ORDER BY applications_submitted DESC;

-- Q18. Applications with an offer but not hired
SELECT a.application_id, p.applicant_name, j.job_title, a.offer_date, a.status
FROM applications a
JOIN applicants p ON a.applicant_id = p.applicant_id
JOIN jobs j ON a.job_id = j.job_id
WHERE a.offer_date IS NOT NULL AND a.status <> 'Hired';

-- Q19. Hiring funnel counts (snapshot by current stage; not event conversion)
SELECT current_stage, COUNT(*) AS applications
FROM applications
GROUP BY current_stage
ORDER BY FIELD(current_stage, 'Applied','Screening','Assessment','Interview','Offer','Hired');

-- Q20. Department and source cross-analysis
SELECT j.department, p.source, COUNT(*) AS applications,
       SUM(a.status = 'Hired') AS hires
FROM applications a
JOIN applicants p ON a.applicant_id = p.applicant_id
JOIN jobs j ON a.job_id = j.job_id
GROUP BY j.department, p.source
ORDER BY j.department, applications DESC;

-- 5. Power BI export query: one row per application with descriptive attributes
SELECT
    a.application_id, a.applicant_id, p.applicant_name, p.gender,
    p.location AS applicant_location, p.source,
    a.job_id, j.job_title, j.department, j.location AS job_location,
    a.applied_date, a.current_stage, a.status, a.offer_date, a.hired_date,
    CASE WHEN a.status = 'Hired' AND a.hired_date IS NOT NULL
         THEN DATEDIFF(a.hired_date, a.applied_date) ELSE NULL END AS time_to_hire_days
FROM applications a
JOIN applicants p ON a.applicant_id = p.applicant_id
JOIN jobs j ON a.job_id = j.job_id;

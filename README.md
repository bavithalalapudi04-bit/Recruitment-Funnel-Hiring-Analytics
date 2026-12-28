# Recruitment Funnel & Hiring Analytics

**Portfolio project | SQL (MySQL) | Excel | Power BI**

## Business problem
A fictional recruitment team wants a clear view of application volume, current recruitment stages, hiring outcomes, sourcing channels, department demand and time to hire. This project demonstrates how a junior Data Analyst can structure, validate, query and communicate recruitment data.

## Dataset
All data is synthetic and created for practice. It does not represent a real company or real applicants.
- applicants.csv: 240 rows
- jobs.csv: 12 rows
- applications.csv: 360 rows

## Project files
- `data/applicants.csv`, `data/jobs.csv`, `data/applications.csv`: source data
- `recruitment_analytics.sql`: database creation, data-quality checks and 20 business queries plus a Power BI export query
- `Recruitment_Analytics_Excel.xlsx`: source tables, analysis summaries and charts
- `POWER_BI_GUIDE.md`: relationship model, DAX measures and dashboard layout
- `PROJECT_REPORT.md`: findings, limitations and recommendations
- `RESUME_AND_INTERVIEW.md`: honest resume bullets and interview preparation

## How to reproduce
1. Install MySQL Community Server and MySQL Workbench.
2. Create the database and tables using the SQL script.
3. Import the CSV files using MySQL Workbench's Table Data Import Wizard. Import parent tables first (`applicants`, `jobs`) and then `applications`.
4. Run the data quality checks and analysis queries in the SQL file.
5. Open the Excel workbook to inspect the data and summary charts.
6. In Power BI Desktop, import the three CSV files, create the two one-to-many relationships and follow `POWER_BI_GUIDE.md`.
7. Publish screenshots of the dashboard and include the SQL and documentation in a GitHub repository.

## Main findings from this synthetic sample
- **Dataset size:** 240 applicants, 12 job openings and 360 applications.
- **Hiring outcome:** 30 applications have Hired status (8.3% of applications).
- **Offer records:** 65 applications have an offer_date; 30 are marked Hired. This is a snapshot-based offer/hire comparison, not a cohort acceptance metric.
- **Average time to hire:** 33.5 days among hired applications with both dates.
- **Application status:** 196 applications are In Progress and 111 are Rejected.
- **Largest source by volume:** LinkedIn has the most applications (126).
- **Largest department by volume:** Analytics has the most applications (94).

## Metric definitions
- Application count: count of `application_id`, not distinct people.
- Unique applicants: distinct count of `applicant_id`.
- Hired applications: rows with `status = 'Hired'`.
- Hire rate: hired applications divided by all applications in the selected context.
- Average time to hire: average of `hired_date - applied_date` for hired rows with both dates.
- Current-stage distribution: count of applications by the single recorded `current_stage`.

## Limitations (important)
- The dataset is synthetic and relatively small.
- It is a snapshot, not a full recruitment event log. It cannot support genuine stage-to-stage conversion over time, stage duration, or historical funnel movement.
- The offer_date field is populated for rows at Offer and Hired stages; do not label `hired / offer_date count` as a verified offer acceptance rate without validating business definitions.
- The analysis is descriptive. It does not predict candidate success or claim causal impact.

## Possible future improvements
- Add an application_stage_history table with one row per stage transition and timestamp.
- Add recruiter, hiring manager, salary band, and requisition open/close dates.
- Add a proper Date dimension in Power BI.
- Add row-level validation rules and refresh automation.
"# Recruitment-Funnel-Hiring-Analytics" 

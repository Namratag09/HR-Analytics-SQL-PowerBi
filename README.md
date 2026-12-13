# HR Analytics — End-to-End SQL, Excel & Power BI Project

## Project Overview
An end-to-end HR Analytics case study analyzing workforce demographics, hiring trends, salary distribution, and employee attrition drivers across a 1,000-employee relational database. Built using **MySQL**, **MS Excel**, and **Power BI** to deliver actionable retention and compensation recommendations.

## Database Schema & Architecture
The project uses a normalized 4-table relational schema in MySQL (`hr_analytics_db`):
- **`departments`**: Department metadata (`dept_id`, `dept_name`, `location`, `budget_lakhs`)
- **`employees`**: Core workforce profile (`emp_id`, `gender`, `dob`, `hire_date`, `dept_id`, `job_role`, `education_level`, `work_mode`)
- **`compensation`**: Salary & performance metrics (`comp_id`, `emp_id`, `base_salary`, `bonus`, `salary_hike_pct`, `performance_rating`)
- **`attrition_events`**: Exit & engagement tracking (`event_id`, `emp_id`, `attrition_flag`, `termination_date`, `attrition_reason`, `overtime`, `job_satisfaction`)

A consolidated SQL view (`vw_hr_analytics_master`) feeds clean, validated data into Power BI.

## Key SQL Techniques Demonstrated
- **Data Cleaning & Validation (`03_data_cleaning.sql`)**: Standardized inconsistent casing/whitespace in `job_role`, imputed missing `education_level` values, and validated `termination_date >= hire_date` integrity.
- **Multi-Table Joins & Conditional Aggregation (`04_business_analysis_part1.sql`)**: Computed department-level headcount and attrition rates across 4 joined tables.
- **CTEs & Window Functions (`DENSE_RANK`, `LAG`, `SUM OVER`, `RANK`)**:
  - Identified top 3 highest-compensated employees per department using `DENSE_RANK() OVER (PARTITION BY dept_name ...)`.
  - Calculated Year-over-Year (YoY) hiring growth and cumulative headcount using `LAG()` and running totals.
  - Ranked exit drivers with percentage share using `RANK()` and `SUM() OVER ()`.

## Key Analytical Insights & Recommendations
1. **Overall Attrition & High-Risk Departments**: Overall attrition stands at **21.40%** (214 exits out of 1,000 employees), with **Sales & BD** and **Customer Success** showing the highest turnover rates.
2. **Overtime & Satisfaction Impact**: Employees working overtime with low job satisfaction (`1–2` rating) exhibit significantly higher attrition than non-overtime peers.
3. **Retention Recommendations**:
   - Introduce workload balancing and overtime caps in Sales & BD and Customer Success.
   - Review compensation bands for mid-tenure employees (`1–2.5 years`), where voluntary exits for *Better Compensation* and *Career Growth* peak.

## Dashboard Preview
### Page 1: Workforce & Attrition Overview
![Workforce Overview](03_PowerBI_Dashboard/page1_workforce_overview.png)

### Page 2: Attrition Drivers & Compensation Analysis
![Attrition & Compensation](03_PowerBI_Dashboard/page2_attrition_compensation.png)

USE hr_analytics_db;

-- =========================================================================
-- Q5: Compensation Gap — Active vs. Attrited Avg Salary by Department
-- =========================================================================
SELECT 
    d.dept_name,
    ROUND(AVG(CASE WHEN a.attrition_flag = 'No' THEN c.base_salary END), 0) AS avg_salary_active,
    ROUND(AVG(CASE WHEN a.attrition_flag = 'Yes' THEN c.base_salary END), 0) AS avg_salary_attrited,
    ROUND(
        AVG(CASE WHEN a.attrition_flag = 'No' THEN c.base_salary END) - 
        AVG(CASE WHEN a.attrition_flag = 'Yes' THEN c.base_salary END), 
        0
    ) AS salary_gap_inr
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
JOIN compensation c ON e.emp_id = c.emp_id
JOIN attrition_events a ON e.emp_id = a.emp_id
GROUP BY d.dept_name
ORDER BY salary_gap_inr DESC;

-- =========================================================================
-- Q6: Tenure Cohort Analysis (Using '2026-12-31' as reference cutoff date)
-- =========================================================================
WITH tenure_data AS (
    SELECT 
        e.emp_id,
        a.attrition_flag,
        ROUND(
            DATEDIFF(COALESCE(a.termination_date, '2026-12-31'), e.hire_date) / 365.25, 
            1
        ) AS tenure_years
    FROM employees e
    JOIN attrition_events a ON e.emp_id = a.emp_id
),
cohorts AS (
    SELECT 
        emp_id,
        attrition_flag,
        tenure_years,
        CASE 
            WHEN tenure_years < 1.0 THEN '1. < 1 Year (New Hires)'
            WHEN tenure_years BETWEEN 1.0 AND 2.5 THEN '2. 1 - 2.5 Years (Early)'
            WHEN tenure_years > 2.5 AND tenure_years <= 4.5 THEN '3. 2.5 - 4.5 Years (Mid)'
            ELSE '4. 4.5+ Years (Tenured)'
        END AS tenure_bracket
    FROM tenure_data
)
SELECT 
    tenure_bracket,
    COUNT(emp_id) AS total_employees,
    SUM(CASE WHEN attrition_flag = 'Yes' THEN 1 ELSE 0 END) AS attrited_count,
    ROUND(
        (SUM(CASE WHEN attrition_flag = 'Yes' THEN 1 ELSE 0 END) * 100.0) / COUNT(emp_id), 
        2
    ) AS attrition_rate_pct
FROM cohorts
GROUP BY tenure_bracket
ORDER BY tenure_bracket;

-- =========================================================================
-- Q7: Top Attrition Reasons & Percentage Share (Window Function SUM OVER)
-- =========================================================================
WITH reason_counts AS (
    SELECT 
        attrition_reason,
        COUNT(emp_id) AS exit_count
    FROM attrition_events
    WHERE attrition_flag = 'Yes'
    GROUP BY attrition_reason
)
SELECT 
    RANK() OVER (ORDER BY exit_count DESC) AS reason_rank,
    attrition_reason,
    exit_count,
    ROUND((exit_count * 100.0) / SUM(exit_count) OVER (), 2) AS pct_share
FROM reason_counts
ORDER BY reason_rank;

-- =========================================================================
-- Dashboard-Ready SQL View for Power BI & Excel Export
-- =========================================================================
CREATE OR REPLACE VIEW vw_hr_analytics_master AS
SELECT 
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS full_name,
    e.gender,
    TIMESTAMPDIFF(YEAR, e.dob, '2026-12-31') AS age,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, e.dob, '2026-12-31') < 28 THEN 'Under 28'
        WHEN TIMESTAMPDIFF(YEAR, e.dob, '2026-12-31') BETWEEN 28 AND 35 THEN '28 - 35'
        WHEN TIMESTAMPDIFF(YEAR, e.dob, '2026-12-31') BETWEEN 36 AND 45 THEN '36 - 45'
        ELSE '45+'
    END AS age_group,
    e.hire_date,
    YEAR(e.hire_date) AS hire_year,
    d.dept_id,
    d.dept_name,
    d.location,
    d.budget_lakhs,
    e.job_role,
    e.education_level,
    e.work_mode,
    c.base_salary,
    c.bonus,
    (c.base_salary + c.bonus) AS total_compensation,
    c.salary_hike_pct,
    c.performance_rating,
    a.attrition_flag,
    a.termination_date,
    YEAR(a.termination_date) AS termination_year,
    COALESCE(a.attrition_reason, 'Active Employee') AS attrition_reason,
    a.overtime,
    a.job_satisfaction,
    ROUND(
        DATEDIFF(COALESCE(a.termination_date, '2026-12-31'), e.hire_date) / 365.25, 
        1
    ) AS tenure_years
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
JOIN compensation c ON e.emp_id = c.emp_id
JOIN attrition_events a ON e.emp_id = a.emp_id;

-- Verify View Output
SELECT * FROM vw_hr_analytics_master LIMIT 10;
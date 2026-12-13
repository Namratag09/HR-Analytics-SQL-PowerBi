USE hr_analytics_db;

-- =========================================================================
-- Q1: Workforce Mix & Attrition Rate by Department (Joins & Conditional Agg)
-- =========================================================================
SELECT 
    d.dept_name,
    d.location,
    COUNT(e.emp_id) AS total_employees,
    SUM(CASE WHEN a.attrition_flag = 'No' THEN 1 ELSE 0 END) AS active_employees,
    SUM(CASE WHEN a.attrition_flag = 'Yes' THEN 1 ELSE 0 END) AS attrited_employees,
    ROUND(
        (SUM(CASE WHEN a.attrition_flag = 'Yes' THEN 1 ELSE 0 END) * 100.0) / COUNT(e.emp_id), 
        2
    ) AS attrition_rate_pct
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
LEFT JOIN attrition_events a ON e.emp_id = a.emp_id
GROUP BY d.dept_name, d.location
ORDER BY attrition_rate_pct DESC;

-- =========================================================================
-- Q2: Attrition Drivers — Overtime & Job Satisfaction Impact (CTE + Join)
-- =========================================================================
WITH engagement_summary AS (
    SELECT 
        a.overtime,
        a.job_satisfaction,
        COUNT(e.emp_id) AS emp_count,
        SUM(CASE WHEN a.attrition_flag = 'Yes' THEN 1 ELSE 0 END) AS left_count
    FROM employees e
    JOIN attrition_events a ON e.emp_id = a.emp_id
    GROUP BY a.overtime, a.job_satisfaction
)
SELECT 
    overtime,
    job_satisfaction,
    emp_count,
    left_count,
    ROUND((left_count * 100.0) / emp_count, 2) AS attrition_rate_pct
FROM engagement_summary
ORDER BY overtime DESC, job_satisfaction ASC;

-- =========================================================================
-- Q3: Top 3 Highest-Paid Employees per Department (CTE + DENSE_RANK)
-- =========================================================================
WITH ranked_salaries AS (
    SELECT 
        d.dept_name,
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.job_role,
        (c.base_salary + c.bonus) AS total_compensation,
        DENSE_RANK() OVER (
            PARTITION BY d.dept_name 
            ORDER BY (c.base_salary + c.bonus) DESC
        ) AS dept_salary_rank
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
    JOIN compensation c ON e.emp_id = c.emp_id
)
SELECT *
FROM ranked_salaries
WHERE dept_salary_rank <= 3
ORDER BY dept_name, dept_salary_rank;

-- =========================================================================
-- Q4: YoY Hiring Trend & Cumulative Growth (CTE + LAG & Running Total)
-- =========================================================================
WITH yearly_hires AS (
    SELECT 
        YEAR(hire_date) AS hire_year,
        COUNT(emp_id) AS hires_count
    FROM employees
    GROUP BY YEAR(hire_date)
)
SELECT 
    hire_year,
    hires_count,
    LAG(hires_count) OVER (ORDER BY hire_year) AS prev_year_hires,
    ROUND(
        ((hires_count - LAG(hires_count) OVER (ORDER BY hire_year)) * 100.0) / 
        NULLIF(LAG(hires_count) OVER (ORDER BY hire_year), 0), 
        2
    ) AS yoy_growth_pct,
    SUM(hires_count) OVER (ORDER BY hire_year) AS cumulative_hires
FROM yearly_hires
ORDER BY hire_year;
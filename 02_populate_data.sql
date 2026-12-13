USE hr_analytics_db;

-- 1. Departments Insert Karein (6 Core Departments)
INSERT INTO departments (dept_id, dept_name, location, budget_lakhs) VALUES
(10, 'Engineering', 'Pune', 450.00),
(20, 'Data & Analytics', 'Bengaluru', 280.00),
(30, 'Sales & BD', 'Mumbai', 320.00),
(40, 'Human Resources', 'Pune', 120.00),
(50, 'Finance & Legal', 'Hyderabad', 190.00),
(60, 'Customer Success', 'Bengaluru', 210.00);

-- 2. Recursive CTE ki madad se 1,000 Employees Generate Karein
SET SESSION cte_max_recursion_depth = 1500;

INSERT INTO employees (emp_id, first_name, last_name, gender, dob, hire_date, dept_id, job_role, education_level, work_mode)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000
)
SELECT 
    1000 + n AS emp_id,
    ELT(1 + (n % 12), 'Aarav', 'Ananya', 'Rohan', 'Priya', 'Vikram', 'Sneha', 'Aditya', 'Kavya', 'Siddharth', 'Neha', 'Karan', 'Pooja') AS first_name,
    ELT(1 + ((n * 3) % 10), 'Sharma', 'Patil', 'Kulkarni', 'Verma', 'Deshmukh', 'Nair', 'Joshi', 'Reddy', 'Mehta', 'Iyer') AS last_name,
    CASE 
        WHEN n % 11 = 0 THEN 'Other'
        WHEN n % 2 = 0 THEN 'Female'
        ELSE 'Male'
    END AS gender,
    DATE_ADD('1982-01-01', INTERVAL (n * 19) % 7300 DAY) AS dob,
    DATE_ADD('2020-01-01', INTERVAL (n * 13) % 2450 DAY) AS hire_date,
    ELT(1 + (n % 6), 10, 20, 30, 40, 50, 60) AS dept_id,
    CASE (n % 6)
        WHEN 0 THEN ELT(1 + (n % 3), 'Software Engineer', 'Senior Developer', '  devops engineer ') -- intentional messy text
        WHEN 1 THEN ELT(1 + (n % 3), 'Data Analyst', 'Senior Data Scientist', 'BI Developer')
        WHEN 2 THEN ELT(1 + (n % 3), 'Sales Executive', 'Account Manager', 'sales executive') -- intentional case mismatch
        WHEN 3 THEN ELT(1 + (n % 2), 'HR Generalist', 'Talent Acquisition')
        WHEN 4 THEN ELT(1 + (n % 2), 'Financial Analyst', 'Compliance Officer')
        ELSE ELT(1 + (n % 2), 'Support Specialist', 'Customer Success Lead')
    END AS job_role,
    CASE 
        WHEN n % 25 = 0 THEN NULL -- intentional NULLs for cleaning practice
        ELSE ELT(1 + (n % 4), 'Bachelors', 'Masters', 'MBA', 'PhD')
    END AS education_level,
    ELT(1 + (n % 3), 'On-site', 'Hybrid', 'Remote') AS work_mode
FROM seq;

-- 3. Compensation & Performance Data Populate Karein
INSERT INTO compensation (emp_id, base_salary, bonus, salary_hike_pct, performance_rating, effective_date)
SELECT 
    emp_id,
    CASE dept_id
        WHEN 10 THEN 850000 + ((emp_id * 17) % 1200000)
        WHEN 20 THEN 800000 + ((emp_id * 19) % 1000000)
        WHEN 30 THEN 550000 + ((emp_id * 23) % 900000)
        WHEN 40 THEN 500000 + ((emp_id * 13) % 600000)
        WHEN 50 THEN 700000 + ((emp_id * 11) % 850000)
        ELSE 450000 + ((emp_id * 29) % 500000)
    END AS base_salary,
    ROUND((emp_id % 15) * 10000, 2) AS bonus,
    ROUND(4.0 + ((emp_id * 7) % 16), 2) AS salary_hike_pct,
    1 + ((emp_id * 3) % 5) AS performance_rating,
    DATE_ADD(hire_date, INTERVAL 365 DAY) AS effective_date
FROM employees;

-- 4. Attrition & Engagement Events Populate Karein (~18% realistic attrition)
INSERT INTO attrition_events (emp_id, attrition_flag, termination_date, attrition_reason, overtime, job_satisfaction)
SELECT 
    e.emp_id,
    CASE 
        WHEN (e.dept_id IN (30, 60) AND e.emp_id % 4 = 0) THEN 'Yes'
        WHEN (e.emp_id % 7 = 0) THEN 'Yes'
        ELSE 'No'
    END AS attrition_flag,
    CASE 
        WHEN (e.dept_id IN (30, 60) AND e.emp_id % 4 = 0) OR (e.emp_id % 7 = 0) 
        THEN DATE_ADD(e.hire_date, INTERVAL (180 + (e.emp_id % 900)) DAY)
        ELSE NULL
    END AS termination_date,
    CASE 
        WHEN (e.dept_id IN (30, 60) AND e.emp_id % 4 = 0) OR (e.emp_id % 7 = 0)
        THEN ELT(1 + (e.emp_id % 5), 'Better Compensation', 'Work-Life Balance', 'Career Growth', 'Relocation', 'Management Issues')
        ELSE NULL
    END AS attrition_reason,
    CASE 
        WHEN (e.dept_id IN (30, 60) AND e.emp_id % 3 = 0) OR (e.emp_id % 5 = 0) THEN 'Yes'
        ELSE 'No'
    END AS overtime,
    1 + ((e.emp_id * 5) % 4) AS job_satisfaction
FROM employees e;

-- 5. Quick Verification Check
SELECT 'departments' AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'compensation', COUNT(*) FROM compensation
UNION ALL
SELECT 'attrition_events', COUNT(*) FROM attrition_events;
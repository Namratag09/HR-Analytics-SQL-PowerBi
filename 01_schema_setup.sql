-- 1. Database Create aur Select Karein
CREATE DATABASE IF NOT EXISTS hr_analytics_db;
USE hr_analytics_db;

-- 2. Table 1: Departments (Master Table)
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    location VARCHAR(50) NOT NULL,
    budget_lakhs DECIMAL(10, 2)
);

-- 3. Table 2: Employees (Core Workforce Table)
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    dob DATE NOT NULL,
    hire_date DATE NOT NULL,
    dept_id INT,
    job_role VARCHAR(60) NOT NULL,
    education_level VARCHAR(40),
    work_mode ENUM('On-site', 'Hybrid', 'Remote'),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- 4. Table 3: Compensation & Performance
CREATE TABLE compensation (
    comp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    base_salary DECIMAL(12, 2) NOT NULL,
    bonus DECIMAL(10, 2) DEFAULT 0,
    salary_hike_pct DECIMAL(5, 2),
    performance_rating INT CHECK (performance_rating BETWEEN 1 AND 5),
    effective_date DATE NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- 5. Table 4: Attrition & Engagement
CREATE TABLE attrition_events (
    event_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    attrition_flag ENUM('Yes', 'No') NOT NULL,
    termination_date DATE NULL,
    attrition_reason VARCHAR(100) NULL,
    overtime ENUM('Yes', 'No') NOT NULL,
    job_satisfaction INT CHECK (job_satisfaction BETWEEN 1 AND 4),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);











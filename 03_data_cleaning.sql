USE hr_analytics_db;
USE hr_analytics_db;

SET SQL_SAFE_UPDATES = 0;


UPDATE employees
SET job_role = CASE 
    WHEN LOWER(TRIM(job_role)) = 'devops engineer' THEN 'DevOps Engineer'
    WHEN LOWER(TRIM(job_role)) = 'sales executive' THEN 'Sales Executive'
    ELSE TRIM(job_role)
END;


UPDATE employees
SET education_level = 'Not Specified'
WHERE education_level IS NULL;

SELECT DISTINCT job_role FROM employees ORDER BY job_role;
SELECT DISTINCT education_level FROM employees ORDER BY education_level;

SET SQL_SAFE_UPDATES = 1;

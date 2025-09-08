-- ==========================================================
-- Project: HR Management (SQL Mini Project 2)
-- Created: 2025-09-06
-- Purpose: Practice JOINs, aggregation & HR data insights
-- ==========================================================

-- 1. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS hr_management_db;
USE hr_management_db;

-- 2. CREATE TABLES
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    name VARCHAR(50),
    dept_id INT NULL, -- NULL allowed for unassigned employees
    hire_date DATE,
    status VARCHAR(20), -- Active/Inactive
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE salaries (
    emp_id INT,
    salary DECIMAL(10,2),
    last_updated DATE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- 3. INSERT SAMPLE DATA
INSERT INTO departments VALUES
(1, 'Human Resources'),
(2, 'Finance'),
(3, 'IT'),
(4, 'Marketing'),
(5, 'Operations');

INSERT INTO employees VALUES
(101, 'Aditi Sharma', 1, '2022-03-15', 'Active'),
(102, 'Ravi Kumar', 2, '2021-07-10', 'Active'),
(103, 'Simran Kaur', 3, '2023-01-20', 'Inactive'),
(104, 'Mohit Gupta', 4, '2022-11-01', 'Active'),
(105, 'Neha Verma', NULL, '2023-05-12', 'Active');

INSERT INTO salaries VALUES
(101, 45000.00, '2025-08-01'),
(102, 60000.00, '2025-08-01'),
(103, 52000.00, '2025-07-25'),
(104, 40000.00, '2025-08-02');
-- Neha Verma has no salary record intentionally

-- 4. TASKS

-- Q1: Find the highest salary in each department (JOIN + GROUP BY + MAX)
SELECT departments.dept_name,
       employees.name AS employee_name,
       salaries.salary AS highest_salary
FROM departments 
JOIN employees ON departments.dept_id = employees.dept_id
JOIN salaries  ON employees.emp_id = salaries.emp_id
WHERE salaries.salary = (
    SELECT MAX(salaries.salary)
    FROM employees 
    JOIN salaries  ON employees.emp_id = salaries.emp_id
    WHERE employees.dept_id = departments.dept_id
);
My Answer:
dept_name              employee_name      highest_salary
Human Resources     	Aditi Sharma	   45000.00
Finance             	Ravi Kumar	       60000.00
IT	                    Simran Kaur        52000.00
Marketing	            Mohit Gupta	       40000.00


-- Q2: List all departments with no employees (LEFT JOIN)
SELECT departments.dept_id, departments.dept_name
FROM departments
LEFT JOIN employees
ON departments.dept_id =employees.dept_id
WHERE employees.emp_id  IS NULL;
---My Answer : Operations department with dept_id=5 has no employees.

-- Q3: Find employees without salary records (LEFT JOIN + NULL)
SELECT employees.emp_id, employees.name AS emp_name
FROM employees
LEFT JOIN salaries
ON employees.emp_id =salaries.emp_id
WHERE salaries.salary IS NULL;
---My Answer: Neha Verma with emp_id=105 has no salary records.

-- Q4: Calculate average salary for active employees only (JOIN + WHERE)
SELECT AVG(salaries.salary) AS average_active_salary
FROM employees
JOIN salaries ON employees.emp_id=salaries.emp_id 
WHERE employees.status='active';
---My Answer: The avgerage_active_salary is 48333.333333. 

-- Q5: Show total employees per department (JOIN + GROUP BY)
SELECT departments.dept_name,COUNT(employees.emp_id) AS total_employees
FROM departments
JOIN employees
ON departments.dept_id=employees.dept_id
GROUP BY departments.dept_id;
---My Answer: 
dept_name           total_employees
Human Resources      	1
Finance             	1
IT	                    1
Marketing	            1

-- Q6: Identify departments where average salary is above 50,000 (JOIN + HAVING)
SELECT departments.dept_name, AVG(salaries.salary) AS avg_salary
FROM departments
JOIN employees ON departments.dept_id=employees.dept_id
JOIN salaries ON employees.emp_id=salaries.emp_id
GROUP BY departments.dept_name
HAVING AVG(salaries.salary) > 50000 ;
---My Answer:  
dept_name            avg_salary
Finance          	60000.000000
IT	                52000.000000
-- Q7: Display all employees with their department name, show 'Unassigned' if NULL (COALESCE)
SELECT employees.emp_id,
       employees.name AS employee_name,
       COALESCE(departments.dept_name, 'Unassigned') AS department_name
FROM employees 
LEFT JOIN departments 
       ON employees.dept_id = departments.dept_id;
---My Answer:
emp_id            employee_name             department_name
101	                Aditi Sharma         	 Human Resources
102             	Ravi Kumar	             Finance
103	                Simran Kaur             	IT
104	                Mohit Gupta	             Marketing
105	                Neha Verma	             Unassigned



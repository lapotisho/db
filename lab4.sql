-- =====================================================================
-- Laboratory Work 4: SQL Queries, Functions, and Operators
-- File: lab4_sql_queries.sql
-- =====================================================================

-- ---------------------------------------------------------------------
-- Schema and sample data (from the assignment)
-- ---------------------------------------------------------------------

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    department  VARCHAR(50),
    salary      NUMERIC(10,2),
    hire_date   DATE,
    manager_id  INTEGER,
    email       VARCHAR(100)
);

CREATE TABLE projects (
    project_id   SERIAL PRIMARY KEY,
    project_name VARCHAR(100),
    budget       NUMERIC(12,2),
    start_date   DATE,
    end_date     DATE,
    status       VARCHAR(20)
);

CREATE TABLE assignments (
    assignment_id   SERIAL PRIMARY KEY,
    employee_id     INTEGER REFERENCES employees(employee_id),
    project_id      INTEGER REFERENCES projects(project_id),
    hours_worked    NUMERIC(5,1),
    assignment_date DATE
);

INSERT INTO employees (first_name, last_name, department, salary, hire_date, manager_id, email) VALUES
    ('John',    'Smith',    'IT',    75000, '2020-01-15', NULL, 'john.smith@company.com'),
    ('Sarah',   'Johnson',  'IT',    65000, '2020-03-20', 1,    'sarah.j@company.com'),
    ('Michael', 'Brown',    'Sales', 55000, '2019-06-10', NULL, 'mbrown@company.com'),
    ('Emily',   'Davis',    'HR',    60000, '2021-02-01', NULL, 'emily.davis@company.com'),
    ('Robert',  'Wilson',   'IT',    70000, '2020-08-15', 1,    NULL),
    ('Lisa',    'Anderson', 'Sales', 58000, '2021-05-20', 3,    'lisa.a@company.com');

INSERT INTO projects (project_name, budget, start_date, end_date, status) VALUES
    ('Website Redesign',   150000, '2024-01-01', '2024-06-30', 'Active'),
    ('CRM Implementation', 200000, '2024-02-15', '2024-12-31', 'Active'),
    ('Marketing Campaign',  80000, '2024-03-01', '2024-05-31', 'Completed'),
    ('Database Migration', 120000, '2024-01-10', NULL,         'Active');

INSERT INTO assignments (employee_id, project_id, hours_worked, assignment_date) VALUES
    (1, 1, 120.5, '2024-01-15'),
    (2, 1,  95.0, '2024-01-20'),
    (1, 4,  80.0, '2024-02-01'),
    (3, 3,  60.0, '2024-03-05'),
    (5, 2, 110.0, '2024-02-20'),
    (6, 3,  75.5, '2024-03-10');


-- =====================================================================
-- Part 1: Basic SELECT Queries
-- =====================================================================

-- Task 1.1: Full name, department and salary of all employees
SELECT first_name || ' ' || last_name AS full_name,
       department,
       salary
FROM employees;

-- Task 1.2: Unique departments
SELECT DISTINCT department
FROM employees;

-- Task 1.3: Projects with a budget category
SELECT project_name,
       budget,
       CASE
           WHEN budget > 150000                THEN 'Large'
           WHEN budget BETWEEN 100000 AND 150000 THEN 'Medium'
           ELSE 'Small'
       END AS budget_category
FROM projects;

-- Task 1.4: Employee names and emails (COALESCE for missing emails)
SELECT first_name || ' ' || last_name AS full_name,
       COALESCE(email, 'No email provided') AS email
FROM employees;


-- =====================================================================
-- Part 2: WHERE Clause and Comparison Operators
-- =====================================================================

-- Task 2.1: Employees hired after January 1, 2020
SELECT *
FROM employees
WHERE hire_date > '2020-01-01';

-- Task 2.2: Salary between 60000 and 70000
SELECT *
FROM employees
WHERE salary BETWEEN 60000 AND 70000;

-- Task 2.3: Last name starts with 'S' or 'J'
SELECT *
FROM employees
WHERE last_name LIKE 'S%'
   OR last_name LIKE 'J%';

-- Task 2.4: Employees who have a manager and work in IT
SELECT *
FROM employees
WHERE manager_id IS NOT NULL
  AND department = 'IT';


-- =====================================================================
-- Part 3: String and Mathematical Functions
-- =====================================================================

-- Task 3.1: Uppercase name, last name length, first 3 characters of email
SELECT UPPER(first_name || ' ' || last_name) AS name_upper,
       LENGTH(last_name)                     AS last_name_length,
       SUBSTRING(email FROM 1 FOR 3)         AS email_prefix
FROM employees;

-- Task 3.2: Annual salary, monthly salary, and a 10% raise amount
SELECT first_name || ' ' || last_name AS full_name,
       salary * 12                    AS annual_salary,
       ROUND(salary / 12, 2)          AS monthly_salary,
       salary * 0.10                  AS raise_amount
FROM employees;

-- Task 3.3: Formatted project strings
SELECT format('Project: %s - Budget: $%s - Status: %s',
              project_name, budget, status) AS project_info
FROM projects;

-- Task 3.4: Years each employee has been with the company
SELECT first_name || ' ' || last_name AS full_name,
       hire_date,
       EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS years_with_company
FROM employees;


-- =====================================================================
-- Part 4: Aggregate Functions and GROUP BY
-- =====================================================================

-- Task 4.1: Average salary per department
SELECT department,
       ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY department;

-- Task 4.2: Total hours worked on each project (with project name)
SELECT p.project_name,
       SUM(a.hours_worked) AS total_hours
FROM projects p
JOIN assignments a ON a.project_id = p.project_id
GROUP BY p.project_id, p.project_name;

-- Task 4.3: Departments with more than 1 employee
SELECT department,
       COUNT(*) AS employee_count
FROM employees
GROUP BY department
HAVING COUNT(*) > 1;

-- Task 4.4: Max and min salary, and total payroll
SELECT MAX(salary) AS max_salary,
       MIN(salary) AS min_salary,
       SUM(salary) AS total_payroll
FROM employees;


-- =====================================================================
-- Part 5: Set Operations
-- =====================================================================

-- Task 5.1: UNION - salary > 65000 OR hired after 2020-01-01
SELECT employee_id,
       first_name || ' ' || last_name AS full_name,
       salary
FROM employees
WHERE salary > 65000
UNION
SELECT employee_id,
       first_name || ' ' || last_name AS full_name,
       salary
FROM employees
WHERE hire_date > '2020-01-01';

-- Task 5.2: INTERSECT - works in IT AND salary > 65000
SELECT employee_id,
       first_name || ' ' || last_name AS full_name,
       salary
FROM employees
WHERE department = 'IT'
INTERSECT
SELECT employee_id,
       first_name || ' ' || last_name AS full_name,
       salary
FROM employees
WHERE salary > 65000;

-- Task 5.3: EXCEPT - employees NOT assigned to any project
SELECT employee_id,
       first_name || ' ' || last_name AS full_name
FROM employees
EXCEPT
SELECT e.employee_id,
       e.first_name || ' ' || e.last_name
FROM employees e
JOIN assignments a ON a.employee_id = e.employee_id;


-- =====================================================================
-- Part 6: Subqueries
-- =====================================================================

-- Task 6.1: EXISTS - employees with at least one assignment
SELECT e.employee_id,
       e.first_name || ' ' || e.last_name AS full_name
FROM employees e
WHERE EXISTS (SELECT 1
              FROM assignments a
              WHERE a.employee_id = e.employee_id);

-- Task 6.2: IN - employees working on projects with status 'Active'
SELECT employee_id,
       first_name || ' ' || last_name AS full_name
FROM employees
WHERE employee_id IN (SELECT a.employee_id
                      FROM assignments a
                      WHERE a.project_id IN (SELECT project_id
                                             FROM projects
                                             WHERE status = 'Active'));

-- Task 6.3: ANY - salary greater than ANY Sales employee's salary
SELECT employee_id,
       first_name || ' ' || last_name AS full_name,
       salary
FROM employees
WHERE salary > ANY (SELECT salary
                    FROM employees
                    WHERE department = 'Sales');


-- =====================================================================
-- Part 7: Complex Queries
-- =====================================================================

-- Task 7.1: Name, department, average hours worked, salary rank in department
-- The rank is computed with a correlated subquery (1 + number of colleagues
-- in the same department who earn more), so no window function is needed.
SELECT e.first_name || ' ' || e.last_name AS full_name,
       e.department,
       (SELECT AVG(a.hours_worked)
        FROM assignments a
        WHERE a.employee_id = e.employee_id) AS avg_hours_worked,
       (SELECT COUNT(*) + 1
        FROM employees e2
        WHERE e2.department = e.department
          AND e2.salary > e.salary) AS salary_rank_in_department
FROM employees e
ORDER BY e.department, salary_rank_in_department;

-- Task 7.2: Projects with more than 150 total hours
SELECT p.project_name,
       SUM(a.hours_worked)            AS total_hours,
       COUNT(DISTINCT a.employee_id)  AS employees_assigned
FROM projects p
JOIN assignments a ON a.project_id = p.project_id
GROUP BY p.project_id, p.project_name
HAVING SUM(a.hours_worked) > 150;

-- Task 7.3: Department report with GREATEST and LEAST
-- GREATEST/LEAST are used to keep the average salary inside a reporting
-- band of 60000 to 70000.
SELECT e.department,
       COUNT(*)                       AS total_employees,
       ROUND(AVG(e.salary), 2)        AS avg_salary,
       (SELECT e2.first_name || ' ' || e2.last_name
        FROM employees e2
        WHERE e2.department = e.department
        ORDER BY e2.salary DESC
        LIMIT 1)                      AS highest_paid_employee,
       LEAST(GREATEST(AVG(e.salary), 60000), 70000) AS avg_salary_in_band
FROM employees e
GROUP BY e.department;

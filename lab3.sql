-- =====================================================================
-- Laboratory Work #3: DML Operations
-- File: lab3_advanced_dml.sql
-- Run in psql, in sequence (it uses the \c meta-command).
-- Several tasks insert small "test rows" first so the query has
-- something to act on.
-- =====================================================================


-- =====================================================================
-- Part A: Database and Table Setup
-- =====================================================================

-- 1. Create database and tables
CREATE DATABASE advanced_lab;

\c advanced_lab

-- DEFAULT values for department and salary are added so that the
-- "use DEFAULT" tasks (3 and 10) have a real default to apply.
CREATE TABLE employees (
    emp_id     SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name  VARCHAR(50),
    department VARCHAR(50) DEFAULT 'General',
    salary     INTEGER DEFAULT 40000,
    hire_date  DATE,
    status     VARCHAR(20) DEFAULT 'Active'
);

CREATE TABLE departments (
    dept_id    SERIAL PRIMARY KEY,
    dept_name  VARCHAR(100),
    budget     INTEGER,
    manager_id INTEGER
);

CREATE TABLE projects (
    project_id   SERIAL PRIMARY KEY,
    project_name VARCHAR(100),
    dept_id      INTEGER,
    start_date   DATE,
    end_date     DATE,
    budget       INTEGER
);

-- Sample data used by the UPDATE tasks in Part C
INSERT INTO employees (first_name, last_name, department, salary, hire_date, status) VALUES
    ('John',    'Smith',    'IT',      75000, '2019-03-15', 'Active'),
    ('Sarah',   'Johnson',  'IT',      65000, '2021-07-01', 'Active'),
    ('Michael', 'Brown',    'Sales',   55000, '2018-11-20', 'Active'),
    ('Emily',   'Davis',    'HR',      60000, '2022-02-10', 'Inactive'),
    ('Robert',  'Wilson',   'IT',      90000, '2017-05-05', 'Active'),
    ('Lisa',    'Anderson', 'Sales',   45000, '2023-08-12', 'Active'),
    ('James',   'Taylor',   'HR',      70000, '2019-09-09', 'Active'),
    ('Linda',   'Moore',    'Finance', 85000, '2016-01-25', 'Active');


-- =====================================================================
-- Part B: Advanced INSERT Operations
-- =====================================================================

-- 2. INSERT with column specification (only some columns)
-- salary, hire_date and status are left out, so they take their defaults.
INSERT INTO employees (emp_id, first_name, last_name, department)
VALUES (101, 'Anna', 'Lee', 'IT'),
       (102, 'Peter', 'Kim', 'Sales');

-- The explicit emp_id values above bypass the SERIAL sequence, so move
-- the sequence forward to avoid duplicate key errors later.
SELECT setval(pg_get_serial_sequence('employees', 'emp_id'),
              (SELECT MAX(emp_id) FROM employees));

-- 3. INSERT with DEFAULT values (salary -> 40000, status -> 'Active')
INSERT INTO employees (first_name, last_name, department, salary, hire_date, status)
VALUES ('Maria', 'Garcia', 'HR', DEFAULT, '2022-05-01', DEFAULT);

-- 4. INSERT multiple rows in a single statement
INSERT INTO departments (dept_name, budget, manager_id) VALUES
    ('IT',    500000, 1),
    ('Sales', 300000, 3),
    ('HR',    200000, 4);

-- Projects for the later tasks (dept_id looked up by department name)
INSERT INTO projects (project_name, dept_id, start_date, end_date, budget) VALUES
    ('Website Redesign', (SELECT dept_id FROM departments WHERE dept_name = 'IT'),    '2024-01-01', '2024-06-30', 150000),
    ('Sales Portal',     (SELECT dept_id FROM departments WHERE dept_name = 'Sales'), '2024-02-01', '2024-09-30', 80000),
    ('HR Onboarding',    (SELECT dept_id FROM departments WHERE dept_name = 'HR'),    '2024-03-01', '2024-08-31', 40000),
    ('Legacy System',    (SELECT dept_id FROM departments WHERE dept_name = 'IT'),    '2021-01-01', '2022-06-30', 90000),
    ('Old Audit',        (SELECT dept_id FROM departments WHERE dept_name = 'HR'),    '2022-01-01', '2022-12-15', 30000);

-- 5. INSERT with expressions
-- hire_date = current date, salary = 50000 * 1.1 (= 55000)
INSERT INTO employees (first_name, last_name, department, salary, hire_date)
VALUES ('Tom', 'Hardy', 'IT', 50000 * 1.1, CURRENT_DATE);

-- 6. INSERT from SELECT (subquery)
-- Temporary table with the same structure as employees, filled with IT staff
CREATE TEMPORARY TABLE temp_employees (LIKE employees);

INSERT INTO temp_employees
SELECT * FROM employees WHERE department = 'IT';

SELECT * FROM temp_employees;


-- =====================================================================
-- Part C: Complex UPDATE Operations
-- =====================================================================

-- 7. UPDATE with arithmetic expressions: raise all salaries by 10%
UPDATE employees
SET salary = ROUND(salary * 1.10);

-- 8. UPDATE with multiple conditions
UPDATE employees
SET status = 'Senior'
WHERE salary > 60000
  AND hire_date < '2020-01-01';

-- 9. UPDATE using CASE expression
-- NOTE: this reassigns the department of EVERY employee.
UPDATE employees
SET department = CASE
                     WHEN salary > 80000              THEN 'Management'
                     WHEN salary BETWEEN 50000 AND 80000 THEN 'Senior'
                     ELSE 'Junior'
                 END;

-- 10. UPDATE with DEFAULT: department -> 'General' for inactive employees
UPDATE employees
SET department = DEFAULT
WHERE status = 'Inactive';

-- Task 9 changed every department name, so add fresh employees in the
-- IT, Sales and HR departments for the tasks that follow.
INSERT INTO employees (first_name, last_name, department, salary, hire_date, status) VALUES
    ('Alex',   'Morgan', 'IT',    72000, '2020-06-01', 'Active'),
    ('Nina',   'Patel',  'IT',    68000, '2021-01-10', 'Active'),
    ('Oscar',  'Reyes',  'IT',    61000, '2022-03-03', 'Active'),
    ('Julia',  'Stone',  'IT',    77000, '2020-09-15', 'Active'),
    ('Victor', 'Nash',   'Sales', 52000, '2021-04-04', 'Active'),
    ('Helen',  'Park',   'Sales', 58000, '2022-06-06', 'Active'),
    ('Ivan',   'Cole',   'HR',    54000, '2021-11-11', 'Active'),
    ('Rita',   'Fox',    'HR',    63000, '2020-12-12', 'Active');

-- 11. UPDATE with subquery
-- Department budget = 20% higher than the average salary of its employees
UPDATE departments d
SET budget = (SELECT ROUND(AVG(e.salary) * 1.20)
              FROM employees e
              WHERE e.department = d.dept_name)
WHERE EXISTS (SELECT 1 FROM employees e WHERE e.department = d.dept_name);

-- 12. UPDATE multiple columns in a single statement
UPDATE employees
SET salary = ROUND(salary * 1.15),
    status = 'Promoted'
WHERE department = 'Sales';


-- =====================================================================
-- Part D: Advanced DELETE Operations
-- =====================================================================

-- 13. DELETE with simple WHERE
-- test row first
INSERT INTO employees (first_name, last_name, department, salary, hire_date, status)
VALUES ('Dan', 'Gray', 'IT', 50000, '2021-01-01', 'Terminated');

DELETE FROM employees
WHERE status = 'Terminated';

-- 14. DELETE with complex WHERE
-- test row first (department is NULL)
INSERT INTO employees (first_name, last_name, department, salary, hire_date)
VALUES ('Zoe', 'Black', NULL, 35000, '2023-06-01');

DELETE FROM employees
WHERE salary < 40000
  AND hire_date > '2023-01-01'
  AND department IS NULL;

-- 15. DELETE with subquery
-- test row first: a department with no employees
INSERT INTO departments (dept_name, budget, manager_id)
VALUES ('Legal', 100000, NULL);

-- NOTE: employees.department stores the department NAME (text), while
-- departments.dept_id is an integer, so comparing dept_id with it would
-- cause a type error. We compare dept_name instead.
DELETE FROM departments
WHERE dept_name NOT IN (SELECT DISTINCT department
                        FROM employees
                        WHERE department IS NOT NULL);

-- 16. DELETE with RETURNING: remove old projects and show them
DELETE FROM projects
WHERE end_date < '2023-01-01'
RETURNING *;


-- =====================================================================
-- Part E: Operations with NULL Values
-- =====================================================================

-- 17. INSERT with NULL values
INSERT INTO employees (first_name, last_name, department, salary, hire_date)
VALUES ('Nick', 'Null', NULL, NULL, '2024-01-15');

-- 18. UPDATE NULL handling (note: use IS NULL, not = NULL)
UPDATE employees
SET department = 'Unassigned'
WHERE department IS NULL;

-- 19. DELETE with NULL conditions
-- removes the row from task 17 (its salary is still NULL)
DELETE FROM employees
WHERE salary IS NULL
   OR department IS NULL;


-- =====================================================================
-- Part F: RETURNING Clause Operations
-- =====================================================================

-- 20. INSERT with RETURNING: generated emp_id and concatenated full name
INSERT INTO employees (first_name, last_name, department, salary, hire_date)
VALUES ('Sam', 'Wright', 'IT', 66000, CURRENT_DATE)
RETURNING emp_id, first_name || ' ' || last_name AS full_name;

-- 21. UPDATE with RETURNING: emp_id, old salary and new salary
-- RETURNING shows only the new row values, so the old salary is taken
-- from a subquery in FROM that reads the table before the update.
UPDATE employees e
SET salary = e.salary + 5000
FROM (SELECT emp_id, salary AS old_salary
      FROM employees
      WHERE department = 'IT') AS prev
WHERE e.emp_id = prev.emp_id
RETURNING e.emp_id, prev.old_salary, e.salary AS new_salary;

-- 22. DELETE with RETURNING all columns
DELETE FROM employees
WHERE hire_date < '2020-01-01'
RETURNING *;


-- =====================================================================
-- Part G: Advanced DML Patterns
-- =====================================================================

-- 23. Conditional INSERT (only if the same first and last name does not exist)
-- Running this twice inserts the row only the first time.
INSERT INTO employees (first_name, last_name, department, salary, hire_date)
SELECT 'Alice', 'Cooper', 'IT', 60000, CURRENT_DATE
WHERE NOT EXISTS (SELECT 1
                  FROM employees
                  WHERE first_name = 'Alice'
                    AND last_name = 'Cooper');

-- 24. UPDATE with JOIN logic using subqueries
-- Budget of the employee's department > 100000 -> +10%, otherwise +5%
UPDATE employees e
SET salary = ROUND(e.salary *
        CASE
            WHEN (SELECT d.budget
                  FROM departments d
                  WHERE d.dept_name = e.department) > 100000 THEN 1.10
            ELSE 1.05
        END);

-- 25. Bulk operations
-- Insert 5 employees in a single statement ...
INSERT INTO employees (first_name, last_name, department, salary, hire_date) VALUES
    ('Bulk', 'One',   'Junior', 40000, CURRENT_DATE),
    ('Bulk', 'Two',   'Junior', 41000, CURRENT_DATE),
    ('Bulk', 'Three', 'Junior', 42000, CURRENT_DATE),
    ('Bulk', 'Four',  'Junior', 43000, CURRENT_DATE),
    ('Bulk', 'Five',  'Junior', 44000, CURRENT_DATE);

-- ... then raise all of their salaries by 10% in a single UPDATE
UPDATE employees
SET salary = ROUND(salary * 1.10)
WHERE first_name = 'Bulk';

-- 26. Data migration simulation
-- Create the archive table with the same structure as employees
CREATE TABLE employee_archive (LIKE employees INCLUDING ALL);

-- Move inactive employees: copy, then delete (in one transaction)
BEGIN;

INSERT INTO employee_archive
SELECT * FROM employees WHERE status = 'Inactive';

DELETE FROM employees WHERE status = 'Inactive';

COMMIT;

-- 27. Complex business logic
-- Projects with budget > 50000 whose department has more than 3 employees
-- get their end_date moved 30 days later (date + integer = days).
UPDATE projects p
SET end_date = p.end_date + 30
WHERE p.budget > 50000
  AND (SELECT COUNT(*)
       FROM employees e
       JOIN departments d ON e.department = d.dept_name
       WHERE d.dept_id = p.dept_id) > 3;

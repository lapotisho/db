-- Laboratory Work 8: SQL Indexes

-- Part 1: Database Setup
CREATE TABLE IF NOT EXISTS departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50),
    location VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100),
    dept_id INT,
    salary DECIMAL(10,2),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE IF NOT EXISTS projects (
    proj_id INT PRIMARY KEY,
    proj_name VARCHAR(100),
    budget DECIMAL(12,2),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO departments VALUES
(101, 'IT', 'Building A'),
(102, 'HR', 'Building B'),
(103, 'Operations', 'Building C')
ON CONFLICT (dept_id) DO NOTHING;

INSERT INTO employees VALUES
(1, 'John Smith', 101, 50000),
(2, 'Jane Doe', 101, 55000),
(3, 'Mike Johnson', 102, 48000),
(4, 'Sarah Williams', 102, 52000),
(5, 'Tom Brown', 103, 60000)
ON CONFLICT (emp_id) DO NOTHING;

INSERT INTO projects VALUES
(201, 'Website Redesign', 75000, 101),
(202, 'Database Migration', 120000, 101),
(203, 'HR System Upgrade', 50000, 102)
ON CONFLICT (proj_id) DO NOTHING;


-- Part 2: Creating Basic Indexes

-- Exercise 2.1: Create a Simple B-tree Index
CREATE INDEX emp_salary_idx ON employees(salary);

SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'employees';
-- Answer 2.1: 2 indexes exist on the employees table (employees_pkey created automatically for the PRIMARY KEY, and emp_salary_idx).

-- Exercise 2.2: Create an Index on a Foreign Key
CREATE INDEX emp_dept_idx ON employees(dept_id);

SELECT * FROM employees WHERE dept_id = 101;
-- Answer 2.2: Indexing foreign key columns speeds up JOIN operations with the parent table and prevents full table scans during cascading updates or deletes on the referenced table.

-- Exercise 2.3: View Index Information
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
-- Answer 2.3: Indexes listed: departments_pkey, emp_dept_idx, emp_salary_idx, employees_pkey, projects_pkey. The *_pkey indexes were created automatically by PostgreSQL for PRIMARY KEY constraints.


-- Part 3: Multicolumn Indexes

-- Exercise 3.1: Create a Multicolumn Index
CREATE INDEX emp_dept_salary_idx ON employees(dept_id, salary);

SELECT emp_name, salary
FROM employees
WHERE dept_id = 101 AND salary > 52000;
-- Answer 3.1: No, it is generally not efficient for a query filtering only by salary because B-tree multicolumn indexes are sorted by the leading column (dept_id) first. Without a condition on dept_id, PostgreSQL would typically scan the entire index or table.

-- Exercise 3.2: Understanding Column Order
CREATE INDEX emp_salary_dept_idx ON employees(salary, dept_id);

SELECT * FROM employees WHERE dept_id = 102 AND salary > 50000;
SELECT * FROM employees WHERE salary > 50000 AND dept_id = 102;
-- Answer 3.2: Yes, column order matters significantly. In a B-tree index (col1, col2), equality conditions should generally precede range conditions (e.g., (dept_id, salary) is better for dept_id = 102 AND salary > 50000 because it narrows down to an exact dept_id first and then scans a contiguous range of salaries).


-- Part 4: Unique Indexes

-- Exercise 4.1: Create a Unique Index
ALTER TABLE employees ADD COLUMN email VARCHAR(100);
UPDATE employees SET email = 'john.smith@company.com' WHERE emp_id = 1;
UPDATE employees SET email = 'jane.doe@company.com' WHERE emp_id = 2;
UPDATE employees SET email = 'mike.johnson@company.com' WHERE emp_id = 3;
UPDATE employees SET email = 'sarah.williams@company.com' WHERE emp_id = 4;
UPDATE employees SET email = 'tom.brown@company.com' WHERE emp_id = 5;

CREATE UNIQUE INDEX emp_email_unique_idx ON employees(email);

-- This should fail with a unique violation error:
INSERT INTO employees (emp_id, emp_name, dept_id, salary, email)
VALUES (6, 'New Employee', 101, 55000, 'john.smith@company.com');
-- Answer 4.1: ERROR: duplicate key value violates unique constraint "emp_email_unique_idx" DETAIL: Key (email)=(john.smith@company.com) already exists.

-- Exercise 4.2: Unique Index vs UNIQUE Constraint
ALTER TABLE employees ADD COLUMN phone VARCHAR(20) UNIQUE;

SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'employees' AND indexname LIKE '%phone%';
-- Answer 4.2: Yes, PostgreSQL automatically created a unique B-tree index named employees_phone_key.


-- Part 5: Indexes and Sorting

-- Exercise 5.1: Create an Index for Sorting
CREATE INDEX emp_salary_desc_idx ON employees(salary DESC);

SELECT emp_name, salary
FROM employees
ORDER BY salary DESC;
-- Answer 5.1: Since the index stores entries pre-sorted in descending order, PostgreSQL can read the rows directly in index order without performing an expensive in-memory or disk sort operation.

-- Exercise 5.2: Index with NULL Handling
CREATE INDEX proj_budget_nulls_first_idx ON projects(budget NULLS FIRST);

SELECT proj_name, budget
FROM projects
ORDER BY budget NULLS FIRST;


-- Part 6: Indexes on Expressions

-- Exercise 6.1: Create a Function-Based Index
CREATE INDEX emp_name_lower_idx ON employees(LOWER(emp_name));

SELECT * FROM employees WHERE LOWER(emp_name) = 'john smith';
-- Answer 6.1: Without this expression index, a standard index on emp_name cannot be used for LOWER(emp_name), so PostgreSQL would perform a Sequential Scan (Seq Scan) and evaluate LOWER() on every row.

-- Exercise 6.2: Index on Calculated Values
ALTER TABLE employees ADD COLUMN hire_date DATE;
UPDATE employees SET hire_date = '2020-01-15' WHERE emp_id = 1;
UPDATE employees SET hire_date = '2019-06-20' WHERE emp_id = 2;
UPDATE employees SET hire_date = '2021-03-10' WHERE emp_id = 3;
UPDATE employees SET hire_date = '2020-11-05' WHERE emp_id = 4;
UPDATE employees SET hire_date = '2018-08-25' WHERE emp_id = 5;

CREATE INDEX emp_hire_year_idx ON employees(EXTRACT(YEAR FROM hire_date));

SELECT emp_name, hire_date
FROM employees
WHERE EXTRACT(YEAR FROM hire_date) = 2020;


-- Part 7: Managing Indexes

-- Exercise 7.1: Rename an Index
ALTER INDEX emp_salary_idx RENAME TO employees_salary_index;

SELECT indexname FROM pg_indexes WHERE tablename = 'employees';

-- Exercise 7.2: Drop Unused Indexes
DROP INDEX emp_salary_dept_idx;
-- Answer 7.2: Unused or redundant indexes consume disk space and slow down write operations (INSERT, UPDATE, DELETE) because PostgreSQL must maintain every index on every data modification.

-- Exercise 7.3: Reindex
REINDEX INDEX employees_salary_index;


-- Part 8: Practical Scenarios

-- Exercise 8.1: Optimize a Slow Query
SELECT e.emp_name, e.salary, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > 50000
ORDER BY e.salary DESC;

CREATE INDEX emp_salary_filter_idx ON employees(salary) WHERE salary > 50000;
-- emp_dept_idx and emp_salary_desc_idx were already created in Exercises 2.2 and 5.1.

-- Exercise 8.2: Partial Index
CREATE INDEX proj_high_budget_idx ON projects(budget)
WHERE budget > 80000;

SELECT proj_name, budget
FROM projects
WHERE budget > 80000;
-- Answer 8.2: A partial index is much smaller on disk, faster to scan, and incurs zero write overhead when rows outside the WHERE predicate (budget <= 80000) are inserted or updated.

-- Exercise 8.3: Analyze Index Usage
EXPLAIN SELECT * FROM employees WHERE salary > 52000;
-- Answer 8.3: On a tiny table (5 rows), PostgreSQL's query planner chooses a "Seq Scan" because reading a single data page directly is cheaper than traversing an index and fetching heap pages. On larger tables, it uses an "Index Scan" or "Bitmap Index Scan".


-- Part 9: Index Types Comparison

-- Exercise 9.1: Create a Hash Index
CREATE INDEX dept_name_hash_idx ON departments USING HASH (dept_name);

SELECT * FROM departments WHERE dept_name = 'IT';
-- Answer 9.1: Use a HASH index only for simple equality (=) comparisons on high-cardinality columns when range queries (<, >, BETWEEN) or sorting (ORDER BY) are never needed.

-- Exercise 9.2: Compare Index Types
CREATE INDEX proj_name_btree_idx ON projects(proj_name);
CREATE INDEX proj_name_hash_idx ON projects USING HASH (proj_name);

SELECT * FROM projects WHERE proj_name = 'Website Redesign';
SELECT * FROM projects WHERE proj_name > 'Database';


-- Part 10: Cleanup and Best Practices

-- Exercise 10.1: Review All Indexes
SELECT
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexname::regclass)) as index_size
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
-- Answer 10.1: On small sample tables, all B-tree indexes have the same minimum size (typically 16 kB, consisting of a metadata page and root page), while hash indexes may be larger (e.g., 32 kB) due to initial bucket allocation.

-- Exercise 10.2: Drop Unnecessary Indexes
DROP INDEX IF EXISTS proj_name_hash_idx;

-- Exercise 10.3: Document Your Indexes
CREATE VIEW index_documentation AS
SELECT
    tablename,
    indexname,
    indexdef,
    'Improves salary-based queries' as purpose
FROM pg_indexes
WHERE schemaname = 'public'
AND indexname LIKE '%salary%';

SELECT * FROM index_documentation;


-- Summary Questions Answers:
-- 1. Default index type in PostgreSQL: B-tree.
-- 2. Three scenarios to create an index:
--    a) Columns frequently used in WHERE filter clauses.
--    b) Foreign key columns used in JOIN conditions.
--    c) Columns frequently used in ORDER BY or GROUP BY clauses.
-- 3. Two scenarios NOT to create an index:
--    a) Small tables where a sequential scan is faster.
--    b) Tables/columns with heavy write (INSERT/UPDATE/DELETE) workloads and rare reads, or columns with very low cardinality.
-- 4. When you INSERT, UPDATE, or DELETE data: PostgreSQL automatically updates all associated indexes to keep them synchronized with the table data, which adds write latency.
-- 5. Check if a query is using an index: Prefix the query with EXPLAIN or EXPLAIN ANALYZE to inspect the execution plan.


-- Additional Challenges (Optional)

-- 1. Index for finding employees hired in a specific month
CREATE INDEX emp_hire_month_idx ON employees(EXTRACT(MONTH FROM hire_date));

-- 2. Composite unique index on dept_id and email in employees table
CREATE UNIQUE INDEX emp_dept_email_unique_idx ON employees(dept_id, email);

-- 3. Use EXPLAIN ANALYZE to compare query performance
EXPLAIN ANALYZE SELECT * FROM employees WHERE salary > 52000;

-- 4. Covering index including all columns needed for a specific query
CREATE INDEX emp_dept_covering_idx ON employees(dept_id) INCLUDE (emp_name, salary);

DROP TABLE IF EXISTS order_items, orders, products_fk, categories CASCADE;
DROP TABLE IF EXISTS books, publishers, authors CASCADE;
DROP TABLE IF EXISTS employees_dept, student_courses, departments CASCADE;
DROP TABLE IF EXISTS course_enrollments, users, inventory, customers CASCADE;
DROP TABLE IF EXISTS bookings, products_catalog, employees CASCADE;
DROP SCHEMA IF EXISTS ecommerce CASCADE;

CREATE TABLE employees (
    employee_id INTEGER,
    first_name  TEXT,
    last_name   TEXT,
    age         INTEGER CHECK (age BETWEEN 18 AND 65),
    salary      NUMERIC CHECK (salary > 0)
);

CREATE TABLE products_catalog (
    product_id     INTEGER,
    product_name   TEXT,
    regular_price  NUMERIC,
    discount_price NUMERIC,
    CONSTRAINT valid_discount CHECK (
        regular_price > 0
        AND discount_price > 0
        AND discount_price < regular_price
    )
);

CREATE TABLE bookings (
    booking_id     INTEGER,
    check_in_date  DATE,
    check_out_date DATE,
    num_guests     INTEGER,
    CONSTRAINT valid_guests CHECK (num_guests BETWEEN 1 AND 10),
    CONSTRAINT valid_dates  CHECK (check_out_date > check_in_date)
);

INSERT INTO employees VALUES (1, 'Aigerim', 'Nurlan', 28, 450000.00);
INSERT INTO employees VALUES (2, 'Daniyar', 'Serik', 45, 720000.50);

INSERT INTO products_catalog VALUES (1, 'Laptop', 1000.00, 850.00);
INSERT INTO products_catalog VALUES (2, 'Headphones', 120.00, 99.99);

INSERT INTO bookings VALUES (1, '2026-11-01', '2026-11-05', 2);
INSERT INTO bookings VALUES (2, '2026-12-20', '2026-12-27', 10);

CREATE TABLE customers (
    customer_id       INTEGER NOT NULL,
    email             TEXT    NOT NULL,
    phone             TEXT,
    registration_date DATE    NOT NULL
);

CREATE TABLE inventory (
    item_id      INTEGER   NOT NULL,
    item_name    TEXT      NOT NULL,
    quantity     INTEGER   NOT NULL CHECK (quantity >= 0),
    unit_price   NUMERIC   NOT NULL CHECK (unit_price > 0),
    last_updated TIMESTAMP NOT NULL
);

INSERT INTO customers VALUES (1, 'a.nurlan@example.com', '+7-701-111-2233', '2026-01-15');
INSERT INTO customers VALUES (2, 'd.serik@example.com',  '+7-702-444-5566', '2026-02-20');
INSERT INTO inventory VALUES (1, 'Notebook', 100, 2.50, NOW());
INSERT INTO inventory VALUES (2, 'Pen',      500, 0.75, NOW());

INSERT INTO customers VALUES (5, 'no.phone@example.com', NULL, '2026-03-10');
INSERT INTO customers VALUES (6, 'also.no.phone@example.com', NULL, '2026-03-11');

CREATE TABLE users (
    user_id    INTEGER,
    username   TEXT UNIQUE,
    email      TEXT UNIQUE,
    created_at TIMESTAMP
);

INSERT INTO users VALUES (1, 'aigerim', 'aigerim@example.com', NOW());
INSERT INTO users VALUES (2, 'daniyar', 'daniyar@example.com', NOW());

CREATE TABLE course_enrollments (
    enrollment_id INTEGER,
    student_id    INTEGER,
    course_code   TEXT,
    semester      TEXT,
    UNIQUE (student_id, course_code, semester)
);

INSERT INTO course_enrollments VALUES (1, 101, 'CS101', 'Fall 2026');
INSERT INTO course_enrollments VALUES (2, 101, 'CS101', 'Spring 2027');
INSERT INTO course_enrollments VALUES (3, 102, 'CS101', 'Fall 2026');

ALTER TABLE users DROP CONSTRAINT users_username_key;
ALTER TABLE users DROP CONSTRAINT users_email_key;
ALTER TABLE users ADD CONSTRAINT unique_username UNIQUE (username);
ALTER TABLE users ADD CONSTRAINT unique_email    UNIQUE (email);

INSERT INTO users VALUES (5, NULL, NULL, NOW());
INSERT INTO users VALUES (6, NULL, NULL, NOW());

CREATE TABLE departments (
    dept_id   INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    location  TEXT
);

INSERT INTO departments VALUES (1, 'Engineering', 'Almaty');
INSERT INTO departments VALUES (2, 'Marketing',   'Astana');
INSERT INTO departments VALUES (3, 'Finance',     'Shymkent');

CREATE TABLE student_courses (
    student_id      INTEGER,
    course_id       INTEGER,
    enrollment_date DATE,
    grade           TEXT,
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO student_courses VALUES (101, 1, '2026-09-01', 'A');
INSERT INTO student_courses VALUES (101, 2, '2026-09-01', 'B+');
INSERT INTO student_courses VALUES (102, 1, '2026-09-02', 'A-');

CREATE TABLE employees_dept (
    emp_id    INTEGER PRIMARY KEY,
    emp_name  TEXT NOT NULL,
    dept_id   INTEGER REFERENCES departments,
    hire_date DATE
);

INSERT INTO employees_dept VALUES (1, 'Aigerim Nurlan', 1, '2024-03-15');
INSERT INTO employees_dept VALUES (2, 'Daniyar Serik',  2, '2023-07-01');
INSERT INTO employees_dept VALUES (3, 'Sara Omar',      3, '2025-01-10');

CREATE TABLE authors (
    author_id   INTEGER PRIMARY KEY,
    author_name TEXT NOT NULL,
    country     TEXT
);

CREATE TABLE publishers (
    publisher_id   INTEGER PRIMARY KEY,
    publisher_name TEXT NOT NULL,
    city           TEXT
);

CREATE TABLE books (
    book_id          INTEGER PRIMARY KEY,
    title            TEXT NOT NULL,
    author_id        INTEGER REFERENCES authors,
    publisher_id     INTEGER REFERENCES publishers,
    publication_year INTEGER,
    isbn             TEXT UNIQUE
);

INSERT INTO authors VALUES (1, 'Abai Kunanbayev',  'Kazakhstan');
INSERT INTO authors VALUES (2, 'George Orwell',    'United Kingdom');
INSERT INTO authors VALUES (3, 'Haruki Murakami',  'Japan');

INSERT INTO publishers VALUES (1, 'Zhazushy',       'Almaty');
INSERT INTO publishers VALUES (2, 'Penguin Books',  'London');
INSERT INTO publishers VALUES (3, 'Shinchosha',     'Tokyo');

INSERT INTO books VALUES (1, 'Book of Words', 1, 1, 1998, '978-0-00-000001-1');
INSERT INTO books VALUES (2, '1984',          2, 2, 1949, '978-0-00-000002-2');
INSERT INTO books VALUES (3, 'Animal Farm',   2, 2, 1945, '978-0-00-000003-3');
INSERT INTO books VALUES (4, 'Kafka on the Shore', 3, 3, 2002, '978-0-00-000004-4');

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL
);

CREATE TABLE products_fk (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id  INTEGER REFERENCES categories ON DELETE RESTRICT
);

CREATE TABLE orders (
    order_id   INTEGER PRIMARY KEY,
    order_date DATE NOT NULL
);

CREATE TABLE order_items (
    item_id    INTEGER PRIMARY KEY,
    order_id   INTEGER REFERENCES orders ON DELETE CASCADE,
    product_id INTEGER REFERENCES products_fk,
    quantity   INTEGER CHECK (quantity > 0)
);

INSERT INTO categories VALUES (1, 'Electronics');
INSERT INTO categories VALUES (2, 'Books');
INSERT INTO categories VALUES (3, 'Empty Category');

INSERT INTO products_fk VALUES (1, 'Laptop', 1);
INSERT INTO products_fk VALUES (2, 'Novel',  2);

INSERT INTO orders VALUES (1, '2026-10-01');
INSERT INTO orders VALUES (2, '2026-10-05');

INSERT INTO order_items VALUES (1, 1, 1, 1);
INSERT INTO order_items VALUES (2, 1, 2, 3);
INSERT INTO order_items VALUES (3, 2, 2, 2);

DELETE FROM categories WHERE category_id = 3;

SELECT * FROM order_items ORDER BY item_id;
DELETE FROM orders WHERE order_id = 1;
SELECT * FROM order_items ORDER BY item_id;

CREATE SCHEMA ecommerce;
SET search_path TO ecommerce;

CREATE TABLE customers (
    customer_id       INTEGER PRIMARY KEY,
    name              TEXT NOT NULL,
    email             TEXT NOT NULL UNIQUE,
    phone             TEXT,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE products (
    product_id     INTEGER PRIMARY KEY,
    name           TEXT NOT NULL,
    description    TEXT,
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers ON DELETE RESTRICT,
    order_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0),
    status       TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending','processing','shipped','delivered','cancelled'))
);

CREATE TABLE order_details (
    order_detail_id INTEGER PRIMARY KEY,
    order_id        INTEGER NOT NULL REFERENCES orders   ON DELETE CASCADE,
    product_id      INTEGER NOT NULL REFERENCES products ON DELETE RESTRICT,
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

INSERT INTO customers (customer_id, name, email, phone, registration_date) VALUES
(1, 'Aigerim Nurlan', 'aigerim@example.com', '+7-701-111-2233', '2026-01-10'),
(2, 'Daniyar Serik',  'daniyar@example.com', '+7-702-444-5566', '2026-02-14'),
(3, 'Sara Omar',      'sara@example.com',    NULL,              '2026-03-03'),
(4, 'Timur Askar',    'timur@example.com',   '+7-705-777-8899', '2026-04-21'),
(5, 'Madina Bek',     'madina@example.com',  '+7-707-123-4567', '2026-05-30');

INSERT INTO products (product_id, name, description, price, stock_quantity) VALUES
(1, 'Laptop',       '14-inch ultrabook',   850.00, 25),
(2, 'Headphones',   'Wireless over-ear',    99.99, 120),
(3, 'Keyboard',     'Mechanical keyboard',  75.50, 60),
(4, 'Mouse',        'Ergonomic mouse',      25.00, 200),
(5, 'USB-C Cable',  '1m braided cable',      9.99, 500);

INSERT INTO orders (order_id, customer_id, order_date, total_amount, status) VALUES
(1, 1, '2026-09-01', 949.99, 'delivered'),
(2, 2, '2026-09-10',  75.50, 'shipped'),
(3, 3, '2026-09-15',  50.00, 'processing'),
(4, 4, '2026-10-01',  19.98, 'pending'),
(5, 5, '2026-10-05',  99.99, 'cancelled');

INSERT INTO order_details (order_detail_id, order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1, 850.00),
(2, 1, 2, 1,  99.99),
(3, 2, 3, 1,  75.50),
(4, 3, 4, 2,  25.00),
(5, 4, 5, 2,   9.99),
(6, 5, 2, 1,  99.99);

SELECT * FROM order_details WHERE order_id = 4;
DELETE FROM orders WHERE order_id = 4;
SELECT * FROM order_details WHERE order_id = 4;

UPDATE products SET stock_quantity = stock_quantity - 1 WHERE product_id = 1;
UPDATE orders   SET status = 'delivered' WHERE order_id = 2;

SET search_path TO public;

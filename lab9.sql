-- ============================================================
-- Laboratory Work 9: Stored Procedures and User-Defined Functions
-- Part 1: Database Setup  (CityBike rental network)
-- ============================================================

DROP TABLE IF EXISTS rentals, bikes, members, stations CASCADE;

-- Create table: stations
CREATE TABLE stations (
    station_id   INT PRIMARY KEY,
    station_name VARCHAR(50) NOT NULL,
    city         VARCHAR(40) NOT NULL,
    capacity     INT NOT NULL
);

-- Create table: bikes
CREATE TABLE bikes (
    bike_id    INT PRIMARY KEY,
    model      VARCHAR(50) NOT NULL,
    station_id INT REFERENCES stations(station_id),
    daily_rate NUMERIC(8,2) NOT NULL
);

-- Create table: members
CREATE TABLE members (
    member_id INT PRIMARY KEY,
    full_name VARCHAR(60) NOT NULL,
    city      VARCHAR(40) NOT NULL,
    joined_on DATE NOT NULL
);

-- Create table: rentals
CREATE TABLE rentals (
    rental_id  INT PRIMARY KEY,
    member_id  INT REFERENCES members(member_id),
    bike_id    INT REFERENCES bikes(bike_id),
    start_date DATE NOT NULL,
    end_date   DATE,
    fee        NUMERIC(8,2)
);

INSERT INTO stations VALUES
 (10, 'Central Park', 'Almaty',   4),
 (20, 'Riverside',    'Almaty',   3),
 (30, 'Expo Gate',    'Astana',   5),
 (40, 'Old Town',     'Shymkent', 2),
 (50, 'Depot',        'Astana',   0);

INSERT INTO bikes VALUES
 (101, 'City Cruiser', 10,  4.50),
 (102, 'City Cruiser', 10,  4.50),
 (103, 'Mountain X',   20,  7.00),
 (104, 'Mountain X',   30,  7.00),
 (105, 'Road Sprint',  30,  9.25),
 (106, 'Folding Mini', 40,  3.75),
 (107, 'Cargo Hauler', 20, 12.00),
 (108, 'Road Sprint',  10,  9.25);

INSERT INTO members VALUES
 (1, 'Aisha Nurlanova', 'Almaty',   DATE '2023-03-14'),
 (2, 'Daniyar Serik',   'Almaty',   DATE '2023-07-02'),
 (3, 'Marta Kowalski',  'Astana',   DATE '2024-01-20'),
 (4, 'Chen Wei',        'Astana',   DATE '2024-05-11'),
 (5, 'Omar Haddad',     'Shymkent', DATE '2024-09-30'),
 (6, 'Elena Petrova',   'Almaty',   DATE '2025-02-05');

INSERT INTO rentals VALUES
 ( 1, 1, 101, DATE '2024-04-05', DATE '2024-04-08', 13.50),
 ( 2, 1, 103, DATE '2024-06-11', DATE '2024-06-16', 35.00),
 ( 3, 1, 108, DATE '2025-02-02', DATE '2025-02-04', 18.50),
 ( 4, 1, 102, DATE '2025-05-20', DATE '2025-05-27', 31.50),
 ( 5, 2, 101, DATE '2024-05-01', DATE '2024-05-02',  4.50),
 ( 6, 2, 107, DATE '2024-11-15', DATE '2024-11-19', 48.00),
 ( 7, 2, 107, DATE '2025-03-08', DATE '2025-03-14', 72.00),
 ( 8, 3, 104, DATE '2024-02-14', DATE '2024-02-18', 28.00),
 ( 9, 3, 105, DATE '2024-08-03', DATE '2024-08-06', 27.75),
 (10, 3, 104, DATE '2025-01-09', DATE '2025-01-10',  7.00),
 (11, 3, 105, DATE '2025-06-01', DATE '2025-06-09', 74.00),
 (12, 4, 104, DATE '2024-07-19', DATE '2024-07-21', 14.00),
 (13, 4, 105, DATE '2025-04-12', DATE '2025-04-15', 27.75),
 (14, 4, 103, DATE '2025-07-23', DATE '2025-07-29', 42.00),
 (15, 5, 106, DATE '2024-10-05', DATE '2024-10-12', 26.25),
 (16, 5, 106, DATE '2025-01-18', DATE '2025-01-20',  7.50),
 (17, 5, 106, DATE '2025-08-14', DATE '2025-08-21', 26.25),
 (18, 2, 102, DATE '2025-09-02', DATE '2025-09-05', 13.50),
 (19, 1, 101, DATE '2025-10-10', NULL,              NULL),
 (20, 4, 108, DATE '2024-12-28', DATE '2025-01-03', 55.50),
 (21, 3, 103, DATE '2025-02-26', DATE '2025-03-02', 28.00),
 (22, 5, 104, DATE '2025-05-05', DATE '2025-05-08', 21.00);

-- ============================================================
-- NOTE: statements marked "EXPECTED ERROR" fail on purpose
-- (Exercises 4.3, 5.3, 5.4, 6.1 and 6.3). Run the script in psql
-- WITHOUT ON_ERROR_STOP so it continues after those errors.
-- ============================================================

-- Verify the setup (should be 5, 8, 6, 22)
SELECT (SELECT COUNT(*) FROM stations) AS stations,
       (SELECT COUNT(*) FROM bikes)    AS bikes,
       (SELECT COUNT(*) FROM members)  AS members,
       (SELECT COUNT(*) FROM rentals)  AS rentals;


-- ############################################################
-- PART 2: YOUR FIRST FUNCTION
-- ############################################################

-- Worked example
CREATE OR REPLACE FUNCTION inc(val INTEGER) RETURNS INTEGER AS $$
DECLARE
    result INTEGER;
BEGIN
    result := val + 1;
    RETURN result;
END; $$
LANGUAGE plpgsql;

SELECT inc(10);                                   -- 11

-- ------------------------------------------------------------
-- Exercise 2.1: A function over one row
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION rental_days(p_rental_id INT) RETURNS INT AS $$
DECLARE
    v_days INT;
BEGIN
    SELECT end_date - start_date INTO v_days
      FROM rentals
     WHERE rental_id = p_rental_id;
    RETURN v_days;
END; $$
LANGUAGE plpgsql;

SELECT rental_days(2);                            -- 5
SELECT rental_days(11);                           -- 8
SELECT rental_days(19) AS open_rental,            -- NULL (end_date is NULL)
       rental_days(999) AS missing_rental;        -- NULL (no such row)

-- ------------------------------------------------------------
-- Exercise 2.2: A function over many rows
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION member_rental_count(p_member_id INT) RETURNS INT AS $$
DECLARE
    v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt
      FROM rentals
     WHERE member_id = p_member_id;
    RETURN v_cnt;
END; $$
LANGUAGE plpgsql;

SELECT member_rental_count(1) AS m1,
       member_rental_count(5) AS m5,
       member_rental_count(6) AS m6,
       member_rental_count(99) AS m99;

-- ------------------------------------------------------------
-- Exercise 2.3: Returning text
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION station_city(p_station_id INT) RETURNS VARCHAR AS $$
DECLARE
    v_city VARCHAR;
BEGIN
    SELECT city INTO v_city
      FROM stations
     WHERE station_id = p_station_id;
    RETURN v_city;
END; $$
LANGUAGE plpgsql;

SELECT station_city(30) AS st30, station_city(77) AS st77;

-- ------------------------------------------------------------
-- Exercise 2.4: Using a function inside a query
-- ------------------------------------------------------------
SELECT rental_id, member_id, rental_days(rental_id) AS days
  FROM rentals
 WHERE rental_days(rental_id) > 4
 ORDER BY days DESC, rental_id;


-- ############################################################
-- PART 3: PARAMETER MODES
-- ############################################################

-- ------------------------------------------------------------
-- Exercise 3.1: IN parameters
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fee_with_discount(p_fee NUMERIC, p_percent NUMERIC)
RETURNS NUMERIC AS $$
BEGIN
    RETURN ROUND(p_fee * (1 - p_percent / 100), 2);
END; $$
LANGUAGE plpgsql;

SELECT fee_with_discount(74.00, 15);              -- 62.90

-- ------------------------------------------------------------
-- Exercise 3.2: OUT parameters
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION member_stats(
    p_member_id    INT,
    OUT rental_cnt INT,
    OUT total_fee  NUMERIC,
    OUT last_start DATE)
AS $$
BEGIN
    SELECT COUNT(*), COALESCE(SUM(fee), 0), MAX(start_date)
      INTO rental_cnt, total_fee, last_start
      FROM rentals
     WHERE member_id = p_member_id;
END; $$
LANGUAGE plpgsql;

SELECT member_stats(3);
SELECT * FROM member_stats(3);
SELECT * FROM member_stats(6);                    -- member without rentals

-- ------------------------------------------------------------
-- Exercise 3.3: INOUT parameters
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION apply_late_fee(INOUT p_fee NUMERIC) AS $$
BEGIN
    p_fee := p_fee + 5.00;
END; $$
LANGUAGE plpgsql;

SELECT apply_late_fee(fee) FROM rentals WHERE rental_id = 1;   -- 13.50 -> 18.50

-- ------------------------------------------------------------
-- Exercise 3.4: VARIADIC parameters
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fee_summary(
    VARIADIC p_fees NUMERIC[],
    OUT total   NUMERIC,
    OUT average NUMERIC,
    OUT largest NUMERIC)
AS $$
BEGIN
    SELECT SUM(p_fees[i]), ROUND(AVG(p_fees[i]), 2), MAX(p_fees[i])
      INTO total, average, largest
      FROM generate_subscripts(p_fees, 1) g(i);
END; $$
LANGUAGE plpgsql;

SELECT * FROM fee_summary(13.50, 35.00, 18.50, 31.50);
SELECT * FROM fee_summary();                      -- no arguments: empty array

-- ------------------------------------------------------------
-- Exercise 3.5: Choosing a mode (written answers)
-- ------------------------------------------------------------
-- (a) id of the row to look up ........ IN      (read-only input, the default)
-- (b) running balance passed in/updated  INOUT   (caller supplies it, gets it back changed)
-- (c) list of station ids, unknown size  VARIADIC (collects any number of values into an array)
-- (d) two statistics from one pass ..... OUT x2  (one call returns both values)


-- ############################################################
-- PART 4: DEFAULT VALUES AND FUNCTION OVERLOADING
-- ############################################################

-- ------------------------------------------------------------
-- Exercise 4.1: A function with one parameter
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION total_fees(p_member_id INT) RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0) INTO v_total
      FROM rentals
     WHERE member_id = p_member_id;
    RETURN v_total;
END; $$
LANGUAGE plpgsql;

SELECT total_fees(1) AS member_1, total_fees(6) AS member_6;

-- ------------------------------------------------------------
-- Exercise 4.2: Overloading the name
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION total_fees(p_member_id INT, p_from_date DATE)
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0) INTO v_total
      FROM rentals
     WHERE member_id = p_member_id
       AND start_date >= p_from_date;
    RETURN v_total;
END; $$
LANGUAGE plpgsql;

SELECT total_fees(1, DATE '2024-01-01');
SELECT total_fees(1, DATE '2025-01-01');

-- List both versions (psql shortcut:  \df total_fees)
SELECT proname, pg_get_function_identity_arguments(oid) AS signature
  FROM pg_proc
 WHERE proname = 'total_fees'
 ORDER BY 2;

-- ------------------------------------------------------------
-- Exercise 4.3: Giving a parameter a default value
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION total_fees(p_member_id INT,
                                      p_from_date DATE DEFAULT DATE '2025-01-01')
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0) INTO v_total
      FROM rentals
     WHERE member_id = p_member_id
       AND start_date >= p_from_date;
    RETURN v_total;
END; $$
LANGUAGE plpgsql;

-- EXPECTED ERROR: function total_fees(integer) is not unique
SELECT total_fees(1);

-- ------------------------------------------------------------
-- Exercise 4.4: Resolving the ambiguity
-- ------------------------------------------------------------
DROP FUNCTION total_fees(INTEGER);
SELECT total_fees(1);                             -- now uses the DEFAULT date version

-- ------------------------------------------------------------
-- Exercise 4.5: Overloading on type, not just on count
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION total_fees(p_member_name VARCHAR) RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0) INTO v_total
      FROM rentals r
      JOIN members m ON m.member_id = r.member_id
     WHERE m.full_name = p_member_name;
    RETURN v_total;
END; $$
LANGUAGE plpgsql;

SELECT total_fees('Aisha Nurlanova');
SELECT total_fees(1);


-- ############################################################
-- PART 5: FUNCTIONS THAT RETURN A TABLE
-- ############################################################

-- ------------------------------------------------------------
-- Exercise 5.1: Search by pattern
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION find_bikes(p_pattern VARCHAR)
RETURNS TABLE (found_id INT, found_model VARCHAR, found_rate NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT bike_id, model, daily_rate
      FROM bikes
     WHERE model ILIKE p_pattern
     ORDER BY bike_id;
END; $$
LANGUAGE plpgsql;

SELECT * FROM find_bikes('%road%');
SELECT * FROM find_bikes('%Mini');
SELECT find_bikes('%road%');                      -- without FROM: one composite column

-- ------------------------------------------------------------
-- Exercise 5.2: A table from a join
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION member_history(p_member_id INT)
RETURNS TABLE (h_rental_id INT, h_model VARCHAR, h_station VARCHAR,
               h_days INT, h_fee NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT r.rental_id, b.model, s.station_name,
           r.end_date - r.start_date, r.fee
      FROM rentals r
      JOIN bikes b    ON b.bike_id = r.bike_id
      JOIN stations s ON s.station_id = b.station_id
     WHERE r.member_id = p_member_id
     ORDER BY r.start_date;
END; $$
LANGUAGE plpgsql;

SELECT * FROM member_history(3);

-- ------------------------------------------------------------
-- Exercise 5.3: When the column names collide
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (bike_id INT, model VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT bike_id, model FROM bikes WHERE station_id = p_station_id;
END; $$ LANGUAGE plpgsql;

-- EXPECTED ERROR: column reference "bike_id" is ambiguous
SELECT * FROM bike_list(10);

-- Fix 1: rename the output columns
-- (the output names cannot be changed by CREATE OR REPLACE, so drop first)
DROP FUNCTION bike_list(INT);
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (b_id INT, b_model VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT bike_id, model FROM bikes
                  WHERE station_id = p_station_id ORDER BY bike_id;
END; $$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);

-- Fix 2: keep the output names, qualify the table columns with an alias
DROP FUNCTION bike_list(INT);
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (bike_id INT, model VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT b.bike_id, b.model FROM bikes b
                  WHERE b.station_id = p_station_id ORDER BY b.bike_id;
END; $$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);

-- ------------------------------------------------------------
-- Exercise 5.4: Casting the output
-- ------------------------------------------------------------
-- Version without casts
CREATE OR REPLACE FUNCTION station_board(p_city VARCHAR)
RETURNS TABLE (s_name VARCHAR, s_bikes INT, s_free INT) AS $$
BEGIN
    RETURN QUERY
    SELECT s.station_name, COUNT(b.bike_id), s.capacity - COUNT(b.bike_id)
      FROM stations s
      LEFT JOIN bikes b ON b.station_id = s.station_id
     WHERE s.city = p_city
     GROUP BY s.station_id, s.station_name, s.capacity
     ORDER BY s.station_id;
END; $$ LANGUAGE plpgsql;

-- EXPECTED ERROR: structure of query does not match function result type
SELECT * FROM station_board('Almaty');

-- Fixed version: cast the BIGINT results to INT
CREATE OR REPLACE FUNCTION station_board(p_city VARCHAR)
RETURNS TABLE (s_name VARCHAR, s_bikes INT, s_free INT) AS $$
BEGIN
    RETURN QUERY
    SELECT s.station_name,
           COUNT(b.bike_id)::INT,
           (s.capacity - COUNT(b.bike_id))::INT
      FROM stations s
      LEFT JOIN bikes b ON b.station_id = s.station_id
     WHERE s.city = p_city
     GROUP BY s.station_id, s.station_name, s.capacity
     ORDER BY s.station_id;
END; $$ LANGUAGE plpgsql;

SELECT * FROM station_board('Almaty');
SELECT * FROM station_board('Astana');


-- ############################################################
-- PART 6: BLOCK STRUCTURE, DO BLOCKS AND SUBBLOCKS
-- ############################################################

-- ------------------------------------------------------------
-- Exercise 6.1: An anonymous block
-- ------------------------------------------------------------
DO $$
<<rental_report>>
DECLARE
    total_rentals INTEGER := 0;
BEGIN
    SELECT COUNT(*) INTO total_rentals FROM rentals;
    RAISE NOTICE 'The rentals table holds % rows.', total_rentals;
END rental_report $$;

-- EXPECTED ERROR: the end label differs from the block's label
DO $$
<<rental_report>>
DECLARE
    total_rentals INTEGER := 0;
BEGIN
    SELECT COUNT(*) INTO total_rentals FROM rentals;
    RAISE NOTICE 'The rentals table holds % rows.', total_rentals;
END wrong_label $$;

-- ------------------------------------------------------------
-- Exercise 6.2: A subblock and a hidden variable
-- ------------------------------------------------------------
DO $$
<<rental_report>>
DECLARE
    total_rentals INTEGER := 0;
    fee_total     NUMERIC;
BEGIN
    SELECT COUNT(*) INTO total_rentals FROM rentals;
    RAISE NOTICE 'The rentals table holds % rows.', total_rentals;

    SELECT SUM(fee) INTO fee_total FROM rentals;
    RAISE NOTICE '1. outer fee_total before the subblock: %', fee_total;

    <<recent>>
    DECLARE
        fee_total NUMERIC;                       -- hides the outer variable
    BEGIN
        SELECT SUM(fee) INTO fee_total
          FROM rentals
         WHERE start_date >= DATE '2025-01-01';
        RAISE NOTICE '2. subblock fee_total:                   %', fee_total;
        RAISE NOTICE '3. outer fee_total via its label:        %', rental_report.fee_total;
    END recent;

    RAISE NOTICE '4. outer fee_total after the subblock:   %', fee_total;
END rental_report $$;

-- ------------------------------------------------------------
-- Exercise 6.3: Declarations are local
-- ------------------------------------------------------------
-- EXPECTED ERROR: the second subblock cannot see the first one's variable
DO $$
BEGIN
    <<first>>
    DECLARE
        only_in_first INT := 42;
    BEGIN
        RAISE NOTICE 'first subblock sees %', only_in_first;
    END first;

    <<second>>
    BEGIN
        RAISE NOTICE 'second subblock sees %', only_in_first;
    END second;
END $$;

-- Fixed: declare the variable in the outer block, both subblocks see it
DO $$
DECLARE
    shared_value INT := 42;
BEGIN
    <<first>>
    BEGIN
        RAISE NOTICE 'first subblock sees %', shared_value;
    END first;

    <<second>>
    BEGIN
        RAISE NOTICE 'second subblock sees %', shared_value;
    END second;
END $$;

-- ------------------------------------------------------------
-- Exercise 6.4: From a block to a function
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fee_split(
    p_from_date       DATE,
    OUT before_total  NUMERIC,
    OUT after_total   NUMERIC)
AS $$
BEGIN
    SELECT COALESCE(SUM(fee) FILTER (WHERE start_date <  p_from_date), 0),
           COALESCE(SUM(fee) FILTER (WHERE start_date >= p_from_date), 0)
      INTO before_total, after_total
      FROM rentals;
END; $$
LANGUAGE plpgsql;

SELECT before_total,
       after_total,
       before_total + after_total      AS sum_of_parts,
       (SELECT SUM(fee) FROM rentals)  AS whole_table
  FROM fee_split(DATE '2025-01-01');


-- ############################################################
-- PART 7: PRACTICAL SCENARIOS
-- ############################################################

-- ------------------------------------------------------------
-- Exercise 7.1: Station occupancy
-- Decision: a station with capacity 0 returns NULL for the percentage
-- (a percentage of zero capacity is undefined; 0% or 100% would be misleading).
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION station_load(
    p_station_id       INT,
    OUT bikes_parked   INT,
    OUT capacity_pct   NUMERIC)
AS $$
DECLARE
    v_capacity INT;
BEGIN
    SELECT capacity INTO v_capacity
      FROM stations
     WHERE station_id = p_station_id;

    SELECT COUNT(*) INTO bikes_parked
      FROM bikes
     WHERE station_id = p_station_id;

    IF v_capacity IS NULL OR v_capacity = 0 THEN
        capacity_pct := NULL;
    ELSE
        capacity_pct := ROUND(100.0 * bikes_parked / v_capacity, 1);
    END IF;
END; $$
LANGUAGE plpgsql;

SELECT s.station_id, s.station_name, l.*
  FROM stations s, LATERAL station_load(s.station_id) l
 ORDER BY s.station_id;

-- ------------------------------------------------------------
-- Exercise 7.2: Top members, with a default
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION top_members(p_limit INT DEFAULT 3)
RETURNS TABLE (t_name VARCHAR, t_rentals INT, t_spent NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT m.full_name,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
      FROM members m
      LEFT JOIN rentals r ON r.member_id = m.member_id
     GROUP BY m.member_id, m.full_name
     ORDER BY COALESCE(SUM(r.fee), 0) DESC, m.full_name
     LIMIT p_limit;
END; $$
LANGUAGE plpgsql;

SELECT * FROM top_members();
SELECT * FROM top_members(6);

-- ------------------------------------------------------------
-- Exercise 7.3: An invoice for an open rental
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION rental_invoice(p_rental_id INT)
RETURNS TABLE (i_member VARCHAR, i_model VARCHAR, i_days INT,
               i_amount NUMERIC, i_status VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT m.full_name,
           b.model,
           COALESCE(r.end_date, CURRENT_DATE) - r.start_date,
           ROUND((COALESCE(r.end_date, CURRENT_DATE) - r.start_date) * b.daily_rate, 2),
           (CASE WHEN r.end_date IS NULL THEN 'OPEN' ELSE 'CLOSED' END)::VARCHAR
      FROM rentals r
      JOIN members m ON m.member_id = r.member_id
      JOIN bikes b   ON b.bike_id   = r.bike_id
     WHERE r.rental_id = p_rental_id;
END; $$
LANGUAGE plpgsql;

SELECT * FROM rental_invoice(11);
SELECT * FROM rental_invoice(19);

-- ------------------------------------------------------------
-- Exercise 7.4: A report per city (overloaded)
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR)
RETURNS TABLE (c_members INT, c_rentals INT, c_revenue NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT COUNT(DISTINCT m.member_id)::INT,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
      FROM members m
      LEFT JOIN rentals r ON r.member_id = m.member_id
     WHERE m.city = p_city;
END; $$
LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR, p_from_date DATE)
RETURNS TABLE (c_members INT, c_rentals INT, c_revenue NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT COUNT(DISTINCT m.member_id)::INT,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
      FROM members m
      LEFT JOIN rentals r ON r.member_id = m.member_id
                         AND r.start_date >= p_from_date     -- date test in ON
     WHERE m.city = p_city;
END; $$
LANGUAGE plpgsql;

SELECT * FROM city_report('Almaty');
SELECT * FROM city_report('Astana');
SELECT * FROM city_report('Shymkent');
SELECT * FROM city_report('Almaty', DATE '2025-01-01');

-- For comparison: the same date test placed in WHERE (turns the LEFT JOIN into an inner join)
SELECT COUNT(DISTINCT m.member_id) AS members_where_version,
       COUNT(r.rental_id)          AS rentals,
       COALESCE(SUM(r.fee), 0)     AS revenue
  FROM members m
  LEFT JOIN rentals r ON r.member_id = m.member_id
 WHERE m.city = 'Almaty'
   AND r.start_date >= DATE '2025-01-01';


-- ############################################################
-- LAB QUESTION 2 (example): a body that is awkward without dollar quoting
-- ############################################################
CREATE OR REPLACE FUNCTION quote_demo() RETURNS TEXT AS $$
BEGIN
    RETURN 'It''s the member''s "quoted" text';
END; $$
LANGUAGE plpgsql;

SELECT quote_demo();

-- ============================================================
-- Optional clean-up (uncomment to remove everything created above)
-- ============================================================
-- DROP FUNCTION IF EXISTS inc(INT), rental_days(INT), member_rental_count(INT),
--   station_city(INT), fee_with_discount(NUMERIC, NUMERIC), member_stats(INT),
--   apply_late_fee(NUMERIC), fee_summary(NUMERIC[]), total_fees(INT, DATE),
--   total_fees(VARCHAR), find_bikes(VARCHAR), member_history(INT), bike_list(INT),
--   station_board(VARCHAR), fee_split(DATE), station_load(INT), top_members(INT),
--   rental_invoice(INT), city_report(VARCHAR), city_report(VARCHAR, DATE), quote_demo();

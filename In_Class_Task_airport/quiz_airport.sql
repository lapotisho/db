CREATE DATABASE airport_db
WITH
    TEMPLATE template0
    ENCODING 'UTF8'
    CONNECTION LIMIT 30;
CREATE TABLE flights (
    flight_id SERIAL PRIMARY KEY,
    flight_code CHAR(6),
    origin CHAR(3),
    destination CHAR(3),
    departure TIMESTAMPTZ,
    flight_time INTERVAL,
    ticket_price DECIMAL(8,2),
    is_international BOOLEAN DEFAULT TRUE
);
CREATE TABLE passengers (
    passenger_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    birth_date DATE,
    loyalty_points BIGINT,
    notes TEXT,
    registered_at TIMESTAMP
);
ALTER TABLE flights
ALTER COLUMN flight_code TYPE VARCHAR(8);

ALTER TABLE flights
ALTER COLUMN is_international DROP DEFAULT;

ALTER TABLE flights
ADD COLUMN gate VARCHAR(5);

ALTER TABLE passengers
ALTER COLUMN loyalty_points TYPE INTEGER;

ALTER TABLE passengers
DROP COLUMN notes;

ALTER TABLE passengers
ADD COLUMN seat_class CHAR(1) DEFAULT 'E';
DROP TABLE IF EXISTS passengers;
ALTER DATABASE airport_db
CONNECTION LIMIT 100;

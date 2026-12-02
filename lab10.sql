CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    balance DECIMAL(10, 2) DEFAULT 0.00
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

INSERT INTO accounts (name, balance) VALUES
('Alice', 1000.00),
('Bob', 500.00),
('Wally', 750.00);

INSERT INTO products (shop, product, price) VALUES
('Joe''s Shop', 'Coke', 2.50),
('Joe''s Shop', 'Pepsi', 3.00);


BEGIN;

UPDATE accounts
SET balance = balance - 100
WHERE name = 'Alice';

UPDATE accounts
SET balance = balance + 100
WHERE name = 'Bob';

COMMIT;

SELECT * FROM accounts;


BEGIN;

UPDATE accounts
SET balance = balance - 500
WHERE name = 'Alice';

SELECT * FROM accounts WHERE name = 'Alice';

ROLLBACK;

SELECT * FROM accounts WHERE name = 'Alice';


BEGIN;

UPDATE accounts
SET balance = balance - 100
WHERE name = 'Alice';

SAVEPOINT my_savepoint;

UPDATE accounts
SET balance = balance + 100
WHERE name = 'Bob';

ROLLBACK TO my_savepoint;

UPDATE accounts
SET balance = balance + 100
WHERE name = 'Wally';

COMMIT;

SELECT * FROM accounts;


BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;


BEGIN;

DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);

COMMIT;


INSERT INTO products (shop, product, price) VALUES
('Joe''s Shop', 'Coke', 2.50),
('Joe''s Shop', 'Pepsi', 3.00);


BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;


BEGIN;

DELETE FROM products
WHERE shop = 'Joe''s Shop';

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);

COMMIT;


BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SELECT MAX(price), MIN(price)
FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;


BEGIN;

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Sprite', 4.00);

COMMIT;


BEGIN TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT * FROM products
WHERE shop = 'Joe''s Shop';

COMMIT;


BEGIN;

UPDATE products
SET price = 99.99
WHERE product = 'Fanta';

ROLLBACK;


SELECT * FROM products
WHERE shop = 'Joe''s Shop';


DO $$
BEGIN
    UPDATE accounts
    SET balance = balance - 200
    WHERE name = 'Bob'
    AND balance >= 200;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Insufficient funds';
    END IF;

    UPDATE accounts
    SET balance = balance + 200
    WHERE name = 'Wally';

END $$;

SELECT * FROM accounts;


BEGIN;

INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Sprite', 5.00);

SAVEPOINT first_savepoint;

UPDATE products
SET price = 6.00
WHERE product = 'Sprite';

SAVEPOINT second_savepoint;

DELETE FROM products
WHERE product = 'Sprite';

ROLLBACK TO first_savepoint;

COMMIT;

SELECT * FROM products;


SELECT * FROM accounts;

BEGIN;

SELECT balance
FROM accounts
WHERE name = 'Alice'
FOR UPDATE;

UPDATE accounts
SET balance = balance - 300
WHERE name = 'Alice'
AND balance >= 300;

COMMIT;


SELECT * FROM accounts;


CREATE TABLE sells (
    shop VARCHAR(100),
    product VARCHAR(100),
    price DECIMAL(10, 2)
);

INSERT INTO sells VALUES
('Shop A', 'Product 1', 100),
('Shop B', 'Product 2', 200);

BEGIN;

SELECT MAX(price) FROM sells;

SELECT MIN(price) FROM sells;

COMMIT;

SELECT MAX(price), MIN(price) FROM sells;

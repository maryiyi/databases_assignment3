-- Your regression cases: write executable setup and assertion queries here.
-- For each case, record its name, starting state and expected result first.
-- Name the canonical operation file, order ID and numbered steps to execute.
-- For concurrent cases, specify A/B statement order and commit/rollback points.
-- Run operation files in the SQL client; this file need not launch them.
-- Reset to equivalent clean states before original and repaired replays.
-- Keep actual results and explanations in your report.
-- Preserve all supplied constraints. Do not use stored functions/procedures.


-- Case: Reservation with insufficient stock

-- Starting state:
-- product 1: available = 5, required = 3.
-- product 2: available = 1, required = 2.
-- order 101: draft.

-- Setup SQL:
-- execute sql/reset.sql.

-- Expected result:
-- Reservation is rejected.
-- Stock quantities and order status remain unchanged.

-- Operation file / order ID / A-B steps:
-- reserve.sql / 101
-- 1. Execute the original reserve.sql.
-- 2. Run the assertions.
-- 3. Reset the database.
-- 4. Execute the repaired reserve.sql.
-- 5. Run the same assertions.

-- Assertion SQL:
SELECT available = 5 AS passed
FROM products
WHERE product_id = 1;

SELECT available = 1 AS passed
FROM products
WHERE product_id = 2;

SELECT status = 'draft' AS passed
FROM orders
WHERE order_id = 101;

-- Case: Confirmation of a draft order

-- Starting state: 
-- product 1: available = 5, required = 3.
-- product 2: available = 1, required = 2.
-- order 101: draft.

-- Setup SQL: 
-- execute sql/reset.sql.

-- Expected result:
-- Confirmation is rejected. Stock quantities and order status remain unchanged

-- Operation file / order ID / A-B steps: 
-- confirm.sql / 101
-- 1. Execute the original confirm.sql.
-- 2. Run the assertions.
-- 3. Reset the database.
-- 4. Execute the repaired confirm.sql.
-- 5. Run the same assertions.

-- Assertion SQL:

SELECT available = 5 AS passed
FROM products
WHERE product_id = 1;

SELECT available = 1 AS passed
FROM products
WHERE product_id = 2;

SELECT status = 'draft' AS passed
FROM orders
WHERE order_id = 101;


-- Case: Cencelling of a draft order

-- Starting state: 
-- product 1: available = 5, required = 3.
-- product 2: available = 1, required = 2.
-- order 101: draft.

-- Setup SQL: 
-- execute sql/cancel.sql.

-- Expected result:
-- Cancelletion is rejected. Stock quantities and order status remain unchanged

-- Operation file / order ID / A-B steps: 
-- cancell.sql / 101
-- 1. Execute the original confirm.sql.
-- 2. Run the assertions.
-- 3. Reset the database.
-- 4. Execute the repaired confirm.sql.
-- 5. Run the same assertions.

-- Assertion SQL:

SELECT available = 5 AS passed
FROM products
WHERE product_id = 1;

SELECT available = 1 AS passed
FROM products
WHERE product_id = 2;

SELECT status = 'draft' AS passed
FROM orders
WHERE order_id = 101;

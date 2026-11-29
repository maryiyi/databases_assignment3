-- Repair this operation against the published business requirements.
-- Use data-modifying CTEs (INSERT/UPDATE/DELETE inside WITH) and RETURNING
-- when a later write must depend on a write accepted by this execution.
-- Base dependent changes on returned rows, not an earlier SELECT alone.
-- A zero-row UPDATE can be a valid rejection or repeat; inspect its result.
-- A simple state-only transition may use UPDATE ... WHERE ... RETURNING
-- directly; do not add a CTE unless it serves a purpose.
-- Use ordinary SQL transactions. Do not create stored functions/procedures.
-- Find the defects and design your own before/after regression cases.
-- Input order: 101. Change every occurrence consistently for another order.
-- Supplied implementation is intentionally defective; retain an original copy.

BEGIN;

SELECT *
FROM orders
WHERE order_id = 101
FOR UPDATE;

SELECT *
FROM order_items AS i
JOIN products AS p
ON i.product_id = p.product_id
WHERE i.order_id = 101
ORDER BY p.product_id 
FOR UPDATE OF p;

WITH reserved_order AS (

  UPDATE orders AS o
  SET status = 'reserved'
  WHERE 

  NOT EXISTS(
    SELECT * 
    FROM order_items AS i
    JOIN products AS p 
    ON i.product_id = p.product_id 
    WHERE i.order_id = 101
    AND p.available < i.quantity)

  AND o.order_id = 101
  AND o.status = 'draft'
  AND EXISTS (
    SELECT *
    FROM order_items
    WHERE order_id = 101
  )
  RETURNING o.order_id)

UPDATE products AS p
SET available = p.available - i.quantity
FROM order_items AS i
JOIN reserved_order AS r
ON i.order_id = r.order_id
WHERE i.product_id = p.product_id
RETURNING p.product_id, p.available;

SELECT order_id, status
FROM orders
WHERE order_id = 101;

COMMIT;



    


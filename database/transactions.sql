USE autocare_db;

-- ACID demonstration: successful work order completion and invoice update.
START TRANSACTION;
UPDATE work_orders
SET status='completed', completed_at=NOW()
WHERE work_order_id=23;
COMMIT;

-- Demonstrate rollback without changing the database.
START TRANSACTION;
UPDATE work_orders SET status='cancelled' WHERE work_order_id=23;
SELECT work_order_id,status FROM work_orders WHERE work_order_id=23;
ROLLBACK;
SELECT work_order_id,status FROM work_orders WHERE work_order_id=23;

-- Part-consumption rollback example:
-- The AFTER trigger records a stock movement only if the insert commits.
START TRANSACTION;
INSERT INTO parts_used(work_order_id,spare_part_id,quantity,unit_price)
VALUES (23,1,1,750);
ROLLBACK;

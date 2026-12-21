-- SESSION 1
BEGIN ISOLATION LEVEL READ COMMITTED;

UPDATE inventory
SET stock = 10
WHERE item_id = 1;


-- SESSION 2

BEGIN ISOLATION LEVEL READ COMMITTED;

UPDATE inventory
SET stock = 20
WHERE item_id = 2;


-- SESSION 1: Second update

UPDATE inventory
SET stock = 10
WHERE item_id = 2;


-- SESSION 2: Second update

UPDATE inventory
SET stock = 20
WHERE item_id = 1;



ROLLBACK;




-- SESSION 1: First update

BEGIN ISOLATION LEVEL REPEATABLE READ;

UPDATE inventory
SET stock = 10
WHERE item_id = 1;


-- SESSION 2: First update

BEGIN ISOLATION LEVEL REPEATABLE READ;

UPDATE inventory
SET stock = 20
WHERE item_id = 2;


-- SESSION 1: Second update

UPDATE inventory
SET stock = 10
WHERE item_id = 2;


-- SESSION 2: Second update

UPDATE inventory
SET stock = 20
WHERE item_id = 1;



-- SESSION 1

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT item_id, stock
FROM inventory
WHERE item_id = 900001;


-- SESSION 2

BEGIN;

UPDATE inventory
SET stock = stock + 5
WHERE item_id = 900001;

COMMIT;


-- SESSION 1

SELECT item_id, stock
FROM inventory
WHERE item_id = 900001;

COMMIT;



-- SESSION 3 

BEGIN;

UPDATE inventory
SET stock = 10
WHERE item_id = 900001;

COMMIT;


-- SESSION 1: First read

BEGIN ISOLATION LEVEL REPEATABLE READ;

SELECT item_id, stock
FROM inventory
WHERE item_id = 900001;


-- SESSION 2: Modify and commit the row

BEGIN;

UPDATE inventory
SET stock = stock + 5
WHERE item_id = 900001;

COMMIT;


-- SESSION 1: Read the same row again.
-- Under REPEATABLE READ, the original value should remain visible.

SELECT item_id, stock
FROM inventory
WHERE item_id = 900001;

COMMIT;


-- ============================================================
-- SECTION 4: PHANTOM READ EXPERIMENT
-- ============================================================

-- ------------------------------------------------------------
-- EXPERIMENT 4A: READ COMMITTED
-- ------------------------------------------------------------

-- SESSION 3: Ensure the phantom test row does not exist.

DELETE FROM inventory
WHERE item_id = 900002;


-- SESSION 1: First query
-- Initially, no rows satisfy this condition.

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT item_id, stock
FROM inventory
WHERE item_id BETWEEN 900000 AND 900099
  AND stock >= 50
ORDER BY item_id;


-- SESSION 2: Insert a new row satisfying the condition.

BEGIN;

INSERT INTO inventory (item_id, stock)
VALUES (900002, 60);

COMMIT;


-- SESSION 1: Execute the same query again.
-- Under READ COMMITTED, the newly inserted row should appear.

SELECT item_id, stock
FROM inventory
WHERE item_id BETWEEN 900000 AND 900099
  AND stock >= 50
ORDER BY item_id;

COMMIT;


-- ------------------------------------------------------------
-- EXPERIMENT 4B: REPEATABLE READ
-- ------------------------------------------------------------

-- SESSION 3: Remove the inserted row before repeating the test.

DELETE FROM inventory
WHERE item_id = 900002;


-- SESSION 1: First query
-- Establishes the transaction snapshot.

BEGIN ISOLATION LEVEL REPEATABLE READ;

SELECT item_id, stock
FROM inventory
WHERE item_id BETWEEN 900000 AND 900099
  AND stock >= 50
ORDER BY item_id;


-- SESSION 2: Insert a new row and commit.

BEGIN;

INSERT INTO inventory (item_id, stock)
VALUES (900002, 60);

COMMIT;


-- SESSION 1: Execute the same query again.
-- Under REPEATABLE READ, the newly inserted row should NOT appear.

SELECT item_id, stock
FROM inventory
WHERE item_id BETWEEN 900000 AND 900099
  AND stock >= 50
ORDER BY item_id;

COMMIT;



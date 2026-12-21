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


-- SESSION 1

UPDATE inventory
SET stock = 10
WHERE item_id = 2;


-- SESSION 2

UPDATE inventory
SET stock = 20
WHERE item_id = 1;


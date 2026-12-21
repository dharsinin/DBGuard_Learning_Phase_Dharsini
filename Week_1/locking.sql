
-- SESSION 1

BEGIN;

UPDATE inventory
SET stock = stock - 1
WHERE item_id = 1;


-- SESSION 2

BEGIN;

UPDATE inventory
SET stock = stock - 1
WHERE item_id = 1;


-- SESSION 3

SELECT
    blocked.pid AS waiting_pid,
    blocked.query AS waiting_query,
    blocking.pid AS blocking_pid,
    blocking.query AS blocking_query,
    blocked.wait_event_type,
    blocked.wait_event
FROM pg_stat_activity AS blocked
CROSS JOIN LATERAL
    unnest(pg_blocking_pids(blocked.pid))
    AS bp(blocking_pid)
JOIN pg_stat_activity AS blocking
    ON blocking.pid = bp.blocking_pid
WHERE blocked.datname = current_database();


-- SESSION 3

SELECT
    a.pid,
    l.locktype,
    l.mode,
    l.granted,
    l.relation::regclass AS relation,
    l.transactionid,
    a.query
FROM pg_locks AS l
JOIN pg_stat_activity AS a
    ON l.pid = a.pid
WHERE a.datname = current_database()
ORDER BY a.pid, l.granted, l.locktype;

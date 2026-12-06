-- Terminal A
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT estimate FROM tasks WHERE id = 1;
UPDATE tasks SET estimate = 13 WHERE id = 1;
COMMIT;

-- Terminal B
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT estimate FROM tasks WHERE id = 1;
UPDATE tasks SET estimate = 12 WHERE id = 1;

ROLLBACK;

-- Retry in a fresh transaction
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT estimate FROM tasks WHERE id = 1;
UPDATE tasks SET estimate = estimate + 2 WHERE id = 1;
COMMIT;
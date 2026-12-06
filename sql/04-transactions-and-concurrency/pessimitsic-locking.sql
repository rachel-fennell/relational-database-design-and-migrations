UPDATE tasks SET estimate = 10 WHERE id = 1;

-- Terminal A
BEGIN;
SELECT estimate FROM tasks WHERE id = 1 FOR UPDATE;
UPDATE tasks SET estimate = 13 WHERE id = 1;
COMMIT;

-- Terminal B
BEGIN;
SELECT estimate FROM tasks WHERE id = 1 FOR UPDATE;
UPDATE tasks SET estimate = 15 WHERE id = 1;
COMMIT;
-- Reset estimate to 10 first
UPDATE tasks SET estimate = 10 WHERE id = 1;

-- Terminal A
BEGIN;
UPDATE tasks SET estimate = estimate + 3 WHERE id = 1;
COMMIT;

-- Terminal B
BEGIN;
UPDATE tasks SET estimate = estimate + 2 WHERE id = 1;
COMMIT;


SELECT id, estimate FROM tasks WHERE id = 1;
-- Terminal A
BEGIN;
SELECT estimate FROM tasks WHERE id = 1;
UPDATE tasks SET estimate = 13 WHERE id = 1;
COMMIT;

-- Terminal B
BEGIN;
SELECT estimate FROM tasks WHERE id = 1;
UPDATE tasks SET estimate = 12 WHERE id = 1;
COMMIT;

SELECT id, estimate FROM tasks WHERE id = 1;
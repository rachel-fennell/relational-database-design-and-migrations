UPDATE tasks
SET estimate = 10, version = 0
WHERE id = 1;

SELECT estimate, version FROM tasks WHERE id = 1;

-- Terminal A
UPDATE tasks
SET estimate = 13, version = version + 1
WHERE id = 1 AND version = 0;

-- Terminal B: stale update, expected UPDATE 0
UPDATE tasks
SET estimate = 12, version = version + 1
WHERE id = 1 AND version = 0;

-- Terminal B: read fresh version
SELECT estimate, version FROM tasks WHERE id = 1;

-- Retry using version 1
UPDATE tasks
SET estimate = 15, version = version + 1
WHERE id = 1 AND version = 1;

SELECT id, estimate, version FROM tasks WHERE id = 1;
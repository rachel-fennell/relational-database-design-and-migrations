-- Terminal A
BEGIN;
SELECT id FROM tasks WHERE id = 1 FOR UPDATE;

-- Terminal B
BEGIN;
SELECT id FROM tasks WHERE id = 2 FOR UPDATE;

-- Terminal A: waits
SELECT id FROM tasks WHERE id = 2 FOR UPDATE;

-- Terminal B: creates deadlock
SELECT id FROM tasks WHERE id = 1 FOR UPDATE;

-- Roll back both sessions after the error.

-- Terminal A
BEGIN;
SELECT id FROM tasks
WHERE id IN (1, 2)
ORDER BY id
FOR UPDATE;

-- Terminal B: waits for Terminal A
BEGIN;
SELECT id FROM tasks
WHERE id IN (1, 2)
ORDER BY id
FOR UPDATE;

-- Commit Terminal A, then Terminal B.
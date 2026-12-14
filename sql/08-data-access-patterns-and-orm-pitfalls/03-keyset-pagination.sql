-- Page 1 (no cursor needed)
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
ORDER BY due_date, id
LIMIT 20;

-- Page 100 (continue after row 1,980)
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
WHERE (due_date, id) > ('2026-10-15', 4489513)
ORDER BY due_date, id
LIMIT 20;

-- Page 5,000 (continue after row 99,980)
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
WHERE (due_date, id) > ('2026-10-27', 4513015)
ORDER BY due_date, id
LIMIT 20;

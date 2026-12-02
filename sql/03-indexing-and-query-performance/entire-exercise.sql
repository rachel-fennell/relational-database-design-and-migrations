
-- 1. Analyse tables after creating and populating them

ANALYZE projects;
ANALYZE users;
ANALYZE tasks;


-- 2. Check the number of records in each table

SELECT COUNT(*) FROM projects;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM tasks;


-- 3. Examine query performance BEFORE adding an index

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, title, due_date
FROM tasks
WHERE project_id = 42
  AND status = 'OPEN'
ORDER BY due_date
LIMIT 20;


-- 4. Create a composite index to improve query performance

CREATE INDEX ix_tasks_project_status_due
ON tasks (project_id, status, due_date);


-- 5. Examine query performance AFTER adding the index

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, title, due_date
FROM tasks
WHERE project_id = 42
  AND status = 'OPEN'
ORDER BY due_date
LIMIT 20;


-- 6. Examine another query involving filtering and sorting

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, title, due_date
FROM tasks
WHERE status <> 'DONE'
  AND due_date < CURRENT_DATE
ORDER BY due_date;


-- 7. Retrieve tasks belonging to project 42

SELECT id, title
FROM tasks
WHERE project_id = 42;


-- 8. Retrieve task owners using separate queries

SELECT first_name, last_name
FROM users
WHERE id = 17;

SELECT first_name, last_name
FROM users
WHERE id = 23;

SELECT first_name, last_name
FROM users
WHERE id = 31;


-- 9. Retrieve tasks and their owners using a JOIN

SELECT
    t.id,
    t.title,
    u.first_name,
    u.last_name
FROM tasks t
JOIN users u ON u.id = t.owner_id
WHERE t.project_id = 42;

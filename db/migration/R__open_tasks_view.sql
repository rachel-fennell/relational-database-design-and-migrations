
CREATE OR REPLACE VIEW open_tasks_view AS
SELECT
    t.id,
    t.title,
    t.status,
    t.due_date,
    p.name AS project_name,
    t.created_at
FROM tasks t
JOIN projects p ON p.id = t.project_id
WHERE t.status = 'OPEN';

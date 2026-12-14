
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_tasks_due_date_id
ON tasks (due_date, id);

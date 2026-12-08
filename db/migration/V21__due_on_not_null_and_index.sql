ALTER TABLE tasks
ADD CONSTRAINT ck_tasks_due_on_not_null
CHECK (due_on IS NOT NULL) NOT VALID;

ALTER TABLE tasks
VALIDATE CONSTRAINT ck_tasks_due_on_not_null;

ALTER TABLE tasks
ALTER COLUMN due_on SET NOT NULL;

ALTER TABLE tasks
DROP CONSTRAINT ck_tasks_due_on_not_null;
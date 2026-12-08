drop trigger trg_tasks_sync_due on tasks;
drop function tasks_sync_due();
alter table tasks drop column due_date;


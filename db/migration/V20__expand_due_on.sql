alter table tasks add column due_on date;

create or replace function tasks_sync_due() returns trigger language plpgsql as $$
begin
  if tg_op = 'INSERT' then
    new.due_on   := coalesce(new.due_on, new.due_date);
    new.due_date := coalesce(new.due_date, new.due_on);
  elsif new.due_date is distinct from old.due_date then
    new.due_on := new.due_date;
  elsif new.due_on is distinct from old.due_on then
    new.due_date := new.due_on;
  end if;
  return new;
end $$;

create trigger trg_tasks_sync_due before insert or update on tasks
for each row execute function tasks_sync_due();
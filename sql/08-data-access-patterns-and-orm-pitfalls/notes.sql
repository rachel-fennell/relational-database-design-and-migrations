insert into projects (name)
values
    ('Project 1'),
    ('Project 2'),
    ('Project 3');

insert into users (first_name, last_name, email)
select 'User ' || g,
       'Last ' || g,
       'user' || g || '@example.com'
from generate_series(1, 30) g;


insert into tasks (project_id, owner_id, title, status, due_date, created_at)
select (random() * 2 + 1)::int,
       (random() * 29 + 1)::int,
       'Task ' || g,
       (array['OPEN','IN_PROGRESS','DONE'])[1 + (random() * 2)::int],
       current_date + ((random() * 120) - 60)::int,
       now() - (random() * interval '365 days')
from generate_series(501, 1000) g;
CREATE TABLE task_import (
    task_id BIGINT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    project VARCHAR(100) NOT NULL,
    project_owner VARCHAR(255) NOT NULL,
    assignee_email VARCHAR(255) NOT NULL,
    assignee_name VARCHAR(255) NOT NULL,
    labels TEXT
);

INSERT INTO task_import (
    task_id,
    title,
    project,
    project_owner,
    assignee_email,
    assignee_name,
    labels
)
VALUES
    (1, 'Write docs', 'Website', 'alice@example.com', 'bob@example.com', 'Bob Smith', 'docs, urgent'),
    (2, 'Fix login', 'Website', 'alice@example.com', 'carol@example.com', 'Carol Diaz', 'bug'),
    (3, 'Design icons', 'Mobile', 'dan@example.com', 'bob@example.com', 'Bob Smyth', 'design'),
    (4, 'Build API', 'Website', 'alice@example.com', 'carol@example.com', 'Carol Diaz', 'backend, feature'),
    (5, 'Update branding', 'Mobile', 'erin@example.com', 'bob@example.com', 'Bob Smith', 'design, review'),
    (6, 'Write tests', 'Website', 'alice@example.com', 'frank@example.com', 'Frank Jones', 'testing'),
    (7, 'Create wireframes', 'Mobile', 'erin@example.com', 'carol@example.com', 'Carol Diaz', 'design, urgent'),
    (8, 'Review requirements', 'Website', 'alice@example.com', 'frank@example.com', 'Frank Jones', '');




CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE projects (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL,
    owner_id BIGINT NOT NULL,
    CONSTRAINT fk_project_owner
        FOREIGN KEY (owner_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,
    open_task_count integer not null DEFAULT 0
);

CREATE TABLE tasks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL,
    assignee_id BIGINT,
    title VARCHAR(255) NOT NULL,
    CONSTRAINT fk_task_project
        FOREIGN KEY (project_id)
        REFERENCES projects(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_task_assignee
        FOREIGN KEY (assignee_id)
        REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE TABLE labels (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE task_labels (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    task_id BIGINT NOT NULL,
    label_id BIGINT NOT NULL,
    CONSTRAINT fk_task_label_task
        FOREIGN KEY (task_id)
        REFERENCES tasks(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_task_label_label
        FOREIGN KEY (label_id)
        REFERENCES labels(id)
        ON DELETE RESTRICT,
    CONSTRAINT unique_task_label
        UNIQUE (task_id, label_id)
);

insert into users (full_name, email)
select distinct on (email)
    full_name,
    email
from (
    select 
assignee_name as full_name, assignee_email as email,
task_id,
1 as priority
from task_import

union all

select 
    initcap(split_part(project_owner, '@', 1)) as full_name,
    project_owner as email,
    task_id,
    2 as priority
from task_import
) as all_users
order by email, task_id, priority
on conflict (email) do nothing;

insert into projects (name, owner_id)
select distinct on (project)
    project,
    users.id
from task_import
join users on users.email = task_import.project_owner
order by project, task_import.task_id DESC;

insert into tasks (project_id, assignee_id, title)
select
    projects.id,
    users.id,
    title
from task_import
join projects on projects.name = task_import.project
join users on users.email = task_import.assignee_email;

insert into labels (name)
select distinct trim(label)
from task_import
cross join lateral string_to_table(labels, ',') as label
where trim(label) <> ''
on conflict (name) do nothing;

insert into task_labels (task_id, label_id)
select distinct 
tasks.id, 
labels.id
from task_import
cross join lateral string_to_table(labels, ',') as label
join projects on projects.name = task_import.project
join tasks on tasks.title = task_import.title and tasks.project_id = projects.id
join labels on labels.name = trim(label)
where trim(label) <> '';

update projects
set open_task_count = (
    select count(*)
    from tasks
    where tasks.project_id = projects.id
);


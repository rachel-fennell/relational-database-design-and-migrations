
-- PROJECTS
CREATE TABLE projects (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL
);

-- USERS
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL
);

-- TASKS
CREATE TABLE tasks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL,
    owner_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    status VARCHAR(50),
    due_date DATE,
    created_at timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT fk_task_project
        FOREIGN KEY (project_id)
        REFERENCES projects(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_task_owner
        FOREIGN KEY (owner_id)
        REFERENCES users(id)
        ON DELETE RESTRICT
);

-- LABELS
CREATE TABLE labels (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL
);

-- TASK_LABELS (JUNCTION TABLE)
CREATE TABLE task_labels (
    task_id  BIGINT NOT NULL REFERENCES tasks (id) ON DELETE CASCADE,
    label_id BIGINT NOT NULL REFERENCES labels (id) ON DELETE CASCADE,
    PRIMARY KEY (task_id, label_id)
);


INSERT INTO projects (name)
SELECT 'Project ' || g
FROM generate_series(1, 200) g;

INSERT INTO users (first_name, last_name, email)
SELECT
    'User',
    g::text,
    'user' || g || '@example.com'
FROM generate_series(1, 1000) g;




insert into tasks (project_id, owner_id, title, status, due_date, created_at)
select (random() * 199 + 1)::int,
       (random() * 999 + 1)::int,
       'Task ' || g,
       (array['OPEN','IN_PROGRESS','DONE'])[1 + (random() * 2)::int],
       current_date + ((random() * 120) - 60)::int,
       now() - (random() * interval '365 days')
from generate_series(1, 1000000) g;

analyze tasks;


create table projects (
    id   bigint generated always as identity primary key,
    name varchar(120) not null unique
);

create table users (
    id         bigint generated always as identity primary key,
    first_name varchar(100) not null,
    last_name  varchar(100) not null,
    email      varchar(255) not null unique
);

create table tasks (
    id         bigint generated always as identity primary key,
    project_id bigint       not null references projects (id),
    owner_id   bigint       references users (id),
    title      varchar(200) not null,
    status     varchar(20)  not null default 'OPEN'
               check (status in ('OPEN', 'IN_PROGRESS', 'DONE')),
    due_date   date,
        created_at   timestamptz  not null default current_timestamp,
    completed_at timestamptz,
    constraint uq_tasks_project_title unique (project_id, title)
);

create table comments (
    id         bigint generated always as identity primary key,
    task_id    bigint      not null references tasks (id),
    author_id  bigint      not null references users (id),
    body       text        not null,
    created_at timestamptz not null default current_timestamp
);
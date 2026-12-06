-- V1__create_projects_and_tasks.sql
create table projects (
    id   bigint generated always as identity primary key,
    name varchar(120) not null unique
);

create table tasks (
    id         bigint generated always as identity primary key,
    project_id bigint       not null references projects (id),
    title      varchar(200) not null,
    status     varchar(20)  not null default 'OPEN'
               check (status in ('OPEN', 'IN_PROGRESS', 'DONE')),
    due_date   date,
    constraint uq_tasks_project_title unique (project_id, title)
);

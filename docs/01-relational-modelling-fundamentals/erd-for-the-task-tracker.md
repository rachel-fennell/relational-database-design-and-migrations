## ERD for task tracker

## Goal
List entities and attributes, decide keys and relationships with on delete rules, draw a Mermaid erDiagram, review it (with a partner if you have one), then write and run create table statements for users, projects, labels, tasks and task_labels in dependency order. 

## Steps taken

1. Made a list for projects, tasks, users, comments, labels and one more entity the tracker needs. List each entity's attributes, types and required fields.
2. Chose surrogate primary keys and unique constraints for natural keys along with deciding cardinality and on delete behaviour
3. Created a mermaid erDiagram for the database
4. Created a schema for the database in dependency order
5. Ran the schema in a local postgres:18 container to create the tables

## Commands
erDiagram
    PROJECTS ||--o{ TASKS : has
    USERS ||--o{ TASKS : owns
    USERS }o--o| TASKS : assigns
    USERS ||--o{ COMMENTS : authors
    TASKS ||--o{ COMMENTS : has
    TASKS }o--|| PROJECTS : belongsTo
    COMMENTS }o--|| TASKS : belongsTo
    COMMENTS }o--|| USERS : authoredBy
    TASKS }o--o{ LABELS : hasTags
    LABELS }o--o{ TASKS : taggedOn

    PROJECTS {
        bigint id PK
        varchar name UK "unique, not null"
    }

    USERS {
        bigint id PK
        text first_name "not null"
        text last_name "not null"
        text email UK "unique, not null"
    }

    TASKS {
        bigint id PK
        bigint project_id FK "on delete cascade"
        bigint owner_id FK "on delete cascade"
        bigint assignee_id FK "on delete restrict"
        varchar title "not null"
        varchar status
        date due_date
    }

    COMMENTS {
        bigint id PK
        bigint task_id FK "on delete cascade"
        bigint author_id FK "on delete restrict"
        text body "not null"
        timestamptz created_at "not null"
    }

    LABELS {
        bigint id PK
        varchar name UK "unique, not null"
    }

    TASK_LABELS {
        bigint id PK
        bigint task_id FK "on delete cascade"
        bigint label_id FK "on delete restrict"
    }

docker run --name task-tracker-db \
  -e POSTGRES_PASSWORD=password \
  -p 5432:5432 \
  -d postgres:18

docker ps
docker start task-tracker-db
docker exec -it task-tracker-db psql -U postgres
docker exec -i task-tracker-db psql -U postgres < sql/01-relational-modelling-fundamentals/schema.sql
docker exec -it task-tracker-db psql -U postgres
\dt

    

## Results
projects    
id              bigint      pk
name            varchar     uk      unique, not null

tasks
id              bigint      pk
project_id      bigint      fk (links to projects)      on delete cascade
owner_id        bigint      fk (links to users)         on delete restrict
assignee_id     bigint      fk (links to users)         on delete set null
title           varchar             not null
status          varchar
due_date        date

users
id              bigint      pk
first_name      text                not null
last_name       text                not null
email           text        uk      unique, not null 

comments
id              bigint      pk
task_id         bigint      fk (links to tasks)         on delete cascase
author_id       bigint      fk (links to users)         on delete restrict
body            text                not null
created_at      timestamptz         not null

labels
id              bigint      pk
name            varchar     uk      unique, not null

task_labels (new one added)
id              bigint      pk
task_id         bigint      fk (links to tasks)         on delete cascade
label_id        bigint      fk (links to labels)        on delete restrict

projects has many tasks                 one to many
task has one project                    many to one
tasks has many comments                 one to many
tasks has many labels                   many to many
labels has many tasks                   many to many
tasks has many comments                 one to many
comments has one task                   many to one    
owner has many tasks                    one to many
tasks has one owner                     many to one
assigned user has many tasks            one to many
tasks has one or zero asigneed user     many to one (optional? zero or one)
user has many comments (author_id)      one to many
comment has one user (author_id)        many to one

rachel@Mac relational-database-design-and-migrations % docker exec -i task-tracker-db psql -U postgres < sql/01-relational-modelling-fundamentals/schema.sql
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE

postgres=# \dt
             List of tables
 Schema |    Name     | Type  |  Owner
--------+-------------+-------+----------
 public | labels      | table | postgres
 public | projects    | table | postgres
 public | task_labels | table | postgres
 public | tasks       | table | postgres
 public | users       | table | postgres
(5 rows)


## Observations



# Rename a Column Without Downtime

## Goal

On a million-row table managed by Flyway, add due_on with a sync trigger, prove old and new writes stay in sync, backfill in batches, enforce NOT NULL via a validated check constraint, build the index concurrently, and write the deferred contract migration. 

## Steps taken

1. Loaded one million tasks into flyway database
2. Applied V20 and tested it and then ran the backfill
3. Ran V21 and V22
4. Created V23 but deferred it


## Commands
postgres=# SELECT
    COUNT(*) AS total_tasks,
    COUNT(due_date) AS tasks_with_due_date,
    COUNT(*) FILTER (WHERE due_date IS NULL) AS missing_due_dates
FROM tasks;

flyway migrate
SELECT version, description, success
FROM flyway_schema_history
ORDER BY installed_rank;

docker exec -it task-tracker-db psql -U tasks -d tasks
\d tasks

docker run --rm \
  -v "$PWD/db/migration:/flyway/sql" \
  flyway/flyway \
  -url=jdbc:postgresql://host.docker.internal:5434/tasks \
  -user=tasks \
  -password=tasks \
  -postgresql.transactional.lock=false \
  migrate




## Results
 total_tasks | tasks_with_due_date | missing_due_dates
-------------+---------------------+-------------------
     1000000 |             1000000 |                 0
(1 row)

 version |        description        | success
---------+---------------------------+---------
 1       | create projects and tasks | t
 2       | create users and comments | t
         | open tasks view           | t
         | open tasks view           | t
 20      | expand due on             | t
(5 rows)

                                    Table "public.tasks"
   Column   |           Type           | Collation | Nullable |           Default
------------+--------------------------+-----------+----------+------------------------------
 id         | bigint                   |           | not null | generated always as identity
 project_id | bigint                   |           | not null |
 title      | character varying(200)   |           | not null |
 status     | character varying(20)    |           | not null | 'OPEN'::character varying
 due_date   | date                     |           |          |
 owner_id   | bigint                   |           |          |
 created_at | timestamp with time zone |           | not null | CURRENT_TIMESTAMP
 due_on     | date


Current version of schema "public": 20
Migrating schema "public" to version "21 - due on not null and index"
Successfully applied 1 migration to schema "public", now at version v21 (execution time 00:00.051s)

                                    Table "public.tasks"
   Column   |           Type           | Collation | Nullable |           Default
------------+--------------------------+-----------+----------+------------------------------
 id         | bigint                   |           | not null | generated always as identity
 project_id | bigint                   |           | not null |
 title      | character varying(200)   |           | not null |
 status     | character varying(20)    |           | not null | 'OPEN'::character varying
 due_date   | date                     |           |          |
 owner_id   | bigint                   |           |          |
 created_at | timestamp with time zone |           | not null | CURRENT_TIMESTAMP
 due_on     | date                     |           | not null |

Current version of schema "public": 21
Migrating schema "public" to version "22 - index due on" [non-transactional]
Successfully applied 1 migration to schema "public", now at version v22 (execution time 00:00.272s)

Indexes:
    "ix_tasks_due_on" btree (due_on)

## Observations
V23 is deferred as future module tasks need the due_date column. Removing it now would break future tasks.


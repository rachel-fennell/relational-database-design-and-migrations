# Migrate the Task Schema with Flyway

## Goal
Write V1 and V2 migrations and a repeatable view, apply them with the Flyway Docker image, inspect the history table, trigger and read a checksum validation error, re-run the repeatable migration, and integrate the scripts with Spring Boot. 

## Steps taken
1. 


## Commands
docker run --rm --network host -v "$PWD/db/migration:/flyway/sql" flyway/flyway \
  -url=jdbc:postgresql://localhost:5432/tasks -user=tasks -password=tasks info

docker run --rm --network host -v "$PWD/db/migration:/flyway/sql" flyway/flyway \
  -url=jdbc:postgresql://localhost:5432/tasks -user=tasks -password=tasks migrate

SELECT
    version,
    description,
    checksum,
    success
FROM flyway_schema_history;

## Results
Schema version: << Empty Schema >>

+-----------+---------+---------------------------+------+--------------+---------+----------+
| Category  | Version | Description               | Type | Installed On | State   | Undoable |
+-----------+---------+---------------------------+------+--------------+---------+----------+
| Versioned | 1       | create projects and tasks | SQL  |              | Pending | No       |
+-----------+---------+---------------------------+------+--------------+---------+----------+

Successfully validated 1 migration
Creating Schema History table "public"."flyway_schema_history" ...
Migrating schema "public" to version "1 - create projects and tasks"
Successfully applied 1 migration to schema "public", now at version v1

 version |        description        |  checksum  | success
---------+---------------------------+------------+---------
 1       | create projects and tasks | -882285634 | t
(1 row)

Successfully validated 3 migrations (execution time 00:00.015s)
Current version of schema "public": 1
Migrating schema "public" to version "2 - create users and comments"
Migrating schema "public" with repeatable migration "open tasks view"
Successfully applied 2 migrations to schema "public", now at version v2 (execution time 00:00.017s)

Schema version: 2

+------------+---------+---------------------------+------+---------------------+---------+----------+
| Category   | Version | Description               | Type | Installed On        | State   | Undoable |
+------------+---------+---------------------------+------+---------------------+---------+----------+
| Versioned  | 1       | create projects and tasks | SQL  | 2026-12-06 23:27:24 | Success | No       |
| Versioned  | 2       | create users and comments | SQL  | 2026-12-06 23:31:37 | Success | No       |
| Repeatable |         | open tasks view           | SQL  | 2026-12-06 23:31:37 | Success |          |
+------------+---------+---------------------------+------+---------------------+---------+----------+

ERROR: Validate failed: Migrations have failed validation
Migration checksum mismatch for migration version 1
-> Applied to database : -882285634
-> Resolved locally    : 700701596
Either revert the changes to the migration, or run repair to update the schema history.

Successfully validated 4 migrations (execution time 00:00.020s)
Current version of schema "public": 2
Migrating schema "public" with repeatable migration "open tasks view"

--------------
 id
 title
 status
 due_date
 project_name
 created_at
(6 rows)

## Observations



# Normalise a Flat Spreadsheet

## Goal
Load the export into task_import, find one of each anomaly, design and diagram a 3NF schema, populate it with insert-select statements splitting labels, resolve the conflicting user name, and add a documented denormalised count column.

## Steps taken

1. Loaded the export table into task_import with five additional rows, including a task with no labels and a project with an owner change
2. identify one update, one insert and one delete anomaly in your data
3. Draw the 3NF schema as an erDiagram
4. Wrote the insert..select statements for the migrate.sql and resolve the name conflict for bob smith
5. Wrote an update that keeps count when a task is completed and mention risks involved with this
6. Ran the migrate.sql file 

## Commands
DROP TABLE IF EXISTS task_labels CASCADE;
DROP TABLE IF EXISTS labels CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS task_import CASCADE;

docker exec -it task-tracker-db psql -U postgres
docker compose exec db psql -U scheduler -d scheduler -v ON_ERROR_STOP=1 -f /sql/02-normalisation-and-when-to-denormalise/migrate.sql

SELECT COUNT(*) FROM task_import;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM projects;
SELECT COUNT(*) FROM tasks;
SELECT COUNT(*) FROM labels;
SELECT COUNT(*) FROM task_labels;

SELECT
    projects.name,
    users.full_name AS owner,
    projects.open_task_count
FROM projects
JOIN users ON users.id = projects.owner_id;

## Results
DROP TABLE
DROP TABLE
DROP TABLE
DROP TABLE
DROP TABLE
DROP TABLE

CREATE TABLE
INSERT 0 8
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
INSERT 0 6
INSERT 0 2
INSERT 0 8
INSERT 0 8
INSERT 0 11
UPDATE 2

postgres=# \dt
             List of tables
 Schema |    Name     | Type  |  Owner
--------+-------------+-------+----------
 public | labels      | table | postgres
 public | projects    | table | postgres
 public | task_import | table | postgres
 public | task_labels | table | postgres
 public | tasks       | table | postgres
 public | users       | table | postgres
(6 rows)

 count
-------
     8
(1 row)

 count
-------
     6
(1 row)

 count
-------
     2
(1 row)

 count
-------
     8
(1 row)

 count
-------
     8
(1 row)

 count
-------
    11
(1 row)

  name   | owner | open_task_count
---------+-------+-----------------
 Mobile  | Erin  |               3
 Website | Alice |               5
(2 rows)


## Observations
1. Update anomaly
Bob's name is recorded differently against the same email address: bob@example.com appears as both Bob Smith and Bob Smyth. If Bob's name changes or needs correcting, you would have to update multiple task records
2. Insert anomaly
If you wanted to add a new project called Desktop App and its owner before any tasks had been created, you couldn't easily do so because project information is stored alongside task information. You would have to create a task just to record the project
3. Delete anomaly
If you deleted the only task associated with a project, you could also lose the only record of that project's owner. For example, deleting task 3 would remove the original record showing Dan as the owner of Mobile, even though the project itself might still exist

Risks of adding in project.open_task_count:
risk of inconsistent data if the count is not updated whenever tasks are added, completed or deleted. additional logic would need to be implemented to ensure the count remains accurate.

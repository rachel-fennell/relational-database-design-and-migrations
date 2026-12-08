# Write and Review a Production Data-Fix Script

## Goal
Investigate the duplicate comments read-only, write the fix script with stop-on-error, timeouts, a pre-check, a backup table, a row_number based delete, post-checks and a final rollback, dry-run it, get it reviewed (by a partner, or by yourself the next day if studying alone), then commit and record the result in a GitHub issue. 

## Steps taken

1. Seeded the database and wrote the sql file
2. Dry ran the sql file to check for duplicates, deleted duplicates then rollbacked
3. Ran the sql file and committed it at the end
4. Created an issue on github with a comment and recommended a product fix for duplicate comments

Created github issue #1 and closed it with recommended fix

## Commands
tasks=> INSERT INTO users (first_name, last_name, email)
VALUES ('Test', 'Author', 'test.author530@example.com')
RETURNING id;

tasks=> INSERT INTO tasks (project_id, title, owner_id, due_on)
VALUES (200, 'TT-530 Duplicate Comment Test', 1002, CURRENT_DATE)
RETURNING id;

tasks=> INSERT INTO comments (task_id, author_id, body, created_at)
VALUES
(3000003, 1002, 'I have completed this task.', NOW() - INTERVAL '10 seconds'),
(3000003, 1002, 'I have completed this task.', NOW() - INTERVAL '9.5 seconds'),
(3000003, 1002, 'I have completed this task.', NOW() - INTERVAL '4 seconds'),
(3000003, 1002, 'This is an unrelated comment.', NOW() - INTERVAL '2 seconds');

docker exec -i task-tracker-db psql -U tasks -d tasks < sql/07-working-safely-with-production-databases/fix-TT-530-remove-duplicate-comments.sql

SELECT id, task_id, author_id, body
FROM audit_fix_tt_530;

## Results
 id | task_id | author_id |             body              |          created_at
----+---------+-----------+-------------------------------+-------------------------------
  5 | 3000003 |      1002 | I have completed this task.   | 2026-12-08 17:11:51.286441+00
  6 | 3000003 |      1002 | I have completed this task.   | 2026-12-08 17:11:51.786441+00
  7 | 3000003 |      1002 | I have completed this task.   | 2026-12-08 17:11:57.286441+00
  8 | 3000003 |      1002 | This is an unrelated comment. | 2026-12-08 17:11:59.286441+00
(4 rows)

Rollback:
SET
SET
BEGIN
 id | task_id | author_id |            body             |          created_at           |       first_created_at
----+---------+-----------+-----------------------------+-------------------------------+-------------------------------
  6 | 3000003 |      1002 | I have completed this task. | 2026-12-08 17:11:51.786441+00 | 2026-12-08 17:11:51.286441+00
(1 row)

DO
SELECT 1
DO
DELETE 1
 id | task_id |             body
----+---------+-------------------------------
  5 | 3000003 | I have completed this task.
  7 | 3000003 | I have completed this task.
  8 | 3000003 | This is an unrelated comment.
(3 rows)

DO
DO
ROLLBACK

commit:
SET
SET
BEGIN
 id | task_id | author_id |            body             |          created_at           |       first_created_at
----+---------+-----------+-----------------------------+-------------------------------+-------------------------------
  6 | 3000003 |      1002 | I have completed this task. | 2026-12-08 17:11:51.786441+00 | 2026-12-08 17:11:51.286441+00
(1 row)

DO
SELECT 1
DO
DELETE 1
 id | task_id |             body
----+---------+-------------------------------
  5 | 3000003 | I have completed this task.
  7 | 3000003 | I have completed this task.
  8 | 3000003 | This is an unrelated comment.
(3 rows)

DO
DO
COMMIT


backup table:
 id | task_id | author_id |            body
----+---------+-----------+-----------------------------
  6 | 3000003 |      1002 | I have completed this task.
(1 row)

## Observations



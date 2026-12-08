# Rescue After a Mistake

## Goal
On a scratch database, delete rows with a deliberately too-broad WHERE clause and commit. Restore them using the backup table approach if you created one, and otherwise by restoring a snapshot or dump into a separate database and copying the rows back. 

## Steps taken

1. Created a separate task_tracker_scratch database using a copy of the original tasks database
2. Created comments_backup_before_delete containing all comments before deletion
3. Deleted all comments using an overly broad WHERE task_id IS NOT NULL condition and committed the transaction
4. Restored the deleted comments from the backup table
5. Verified that all three comments were restored 

## Commands
CREATE DATABASE task_tracker_scratch
WITH TEMPLATE tasks;
\c task_tracker_scratch

docker exec -i task-tracker-db psql -U postgres -d task_tracker_scratch -v ON_ERROR_STOP=1 < sql/07-working-safely-with-production-databases/01-backup-and-delete.sql

docker exec -i task-tracker-db psql -U postgres -d task_tracker_scratch -v ON_ERROR_STOP=1 < sql/07-working-safely-with-production-databases/02-restore-deleted-rows.sql

## Results
SELECT 3
 backup_count
--------------
            3
(1 row)

BEGIN
DELETE 3
COMMIT
 remaining_comments
--------------------
                  0
(1 row)


BEGIN
INSERT 0 3
COMMIT
 id | task_id |             body
----+---------+-------------------------------
  5 | 3000003 | I have completed this task.
  7 | 3000003 | I have completed this task.
  8 | 3000003 | This is an unrelated comment.
(3 rows)

 restored_comments
-------------------
                 3
(1 row)

## Observations


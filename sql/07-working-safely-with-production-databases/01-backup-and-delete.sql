CREATE TABLE comments_backup_before_delete AS
SELECT *
FROM comments;


SELECT COUNT(*) AS backup_count
FROM comments_backup_before_delete;


BEGIN;

DELETE FROM comments
WHERE task_id IS NOT NULL;

COMMIT;


SELECT COUNT(*) AS remaining_comments
FROM comments;
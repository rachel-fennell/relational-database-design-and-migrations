
BEGIN;

INSERT INTO comments (
    id,
    task_id,
    author_id,
    body,
    created_at
)
OVERRIDING SYSTEM VALUE
SELECT
    b.id,
    b.task_id,
    b.author_id,
    b.body,
    b.created_at
FROM comments_backup_before_delete b
WHERE NOT EXISTS (
    SELECT 1
    FROM comments c
    WHERE c.id = b.id
);

COMMIT;

SELECT id, task_id, body
FROM comments
WHERE id IN (5, 7, 8)
ORDER BY id;


SELECT COUNT(*) AS restored_comments
FROM comments;
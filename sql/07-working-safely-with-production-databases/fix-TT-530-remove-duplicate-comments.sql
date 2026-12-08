
-- fix-TT-530-remove-duplicate-comments.sql
-- Ticket: TT-530
-- Purpose: Remove duplicate comments posted within one second.

\set ON_ERROR_STOP on

SET lock_timeout = '5s';
SET statement_timeout = '60s';

BEGIN;

-- 1. Identify duplicate comments
WITH ranked_comments AS (
    SELECT
        id,
        task_id,
        author_id,
        body,
        created_at,
        FIRST_VALUE(created_at) OVER (
            PARTITION BY task_id, author_id, body
            ORDER BY created_at, id
        ) AS first_created_at
    FROM comments
)
SELECT *
FROM ranked_comments
WHERE created_at > first_created_at
  AND created_at <= first_created_at + INTERVAL '1 second'
ORDER BY created_at, id;

-- 2. Pre-check: confirm exactly one duplicate exists
DO $$
DECLARE
    duplicate_count INT;
BEGIN
    WITH ranked_comments AS (
        SELECT
            id, 
            created_at,
            FIRST_VALUE(created_at) OVER (
                PARTITION BY task_id, author_id, body
                ORDER BY created_at, id
            ) AS first_created_at
        FROM comments
    )
    SELECT COUNT(*) INTO duplicate_count
    FROM ranked_comments
    WHERE created_at > first_created_at
      AND created_at <= first_created_at + INTERVAL '1 second';

    IF duplicate_count <> 1 THEN
        RAISE EXCEPTION 'Expected 1 duplicate, found %', duplicate_count;
    END IF;
END $$;

-- 3. Back up the comments that will be deleted
CREATE TABLE audit_fix_tt_530 AS
WITH ranked_comments AS (
    SELECT
        id,
        task_id,
        author_id,
        body,
        created_at,
        FIRST_VALUE(created_at) OVER (
            PARTITION BY task_id, author_id, body
            ORDER BY created_at, id
        ) AS first_created_at
    FROM comments
)
SELECT *
FROM ranked_comments
WHERE created_at > first_created_at
  AND created_at <= first_created_at + INTERVAL '1 second';

-- 4. Confirm the backup contains exactly one record
DO $$
DECLARE
    backup_count INT;
BEGIN
    SELECT COUNT(*) INTO backup_count
    FROM audit_fix_tt_530;

    IF backup_count <> 1 THEN
        RAISE EXCEPTION 'Expected 1 backup record, found %', backup_count;
    END IF;
END $$;

-- 5. Delete duplicate comments, keeping the earliest
WITH ranked_comments AS (
    SELECT
        id,
        created_at,
        FIRST_VALUE(created_at) OVER (
            PARTITION BY task_id, author_id, body
            ORDER BY created_at, id
        ) AS first_created_at
    FROM comments
)
DELETE FROM comments
WHERE id IN (
    SELECT id
    FROM ranked_comments
    WHERE created_at > first_created_at
      AND created_at <= first_created_at + INTERVAL '1 second'
);

-- 6. Check the remaining comments
SELECT id, task_id, body
FROM comments
WHERE task_id = 3000003
ORDER BY created_at, id;

-- 7. Confirm comment ID 6 was deleted
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM comments
        WHERE id = 6
    ) THEN
        RAISE EXCEPTION 'Duplicate comment ID 6 was not deleted';
    END IF;
END $$;

-- 8. Confirm the backup contains the expected comment
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM audit_fix_tt_530
        WHERE id = 6
    ) THEN
        RAISE EXCEPTION 'Expected duplicate comment ID 6 in backup';
    END IF;
END $$;

-- 9. Dry run: undo all changes
commit;

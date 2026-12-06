# Reproduce and Fix a Lost Update

## Goal
Reproduce a lost update with read-modify-write, fix it with an atomic update, with select for update and with a version column, observe the serialization failure at repeatable read, and create then prevent a deadlock. 

## Steps taken
1. Created two PostgreSQL sessions that read the same estimate of 10 and updated it. The final value was 12 instead of the expected 15
2. Reset the estimate to 10 and used estimate = estimate + n in both sessions. Both increments produced a final value of 15
3. Used SELECT FOR UPDATE to lock a task row in Terminal A while Terminal B attempted to access it. Terminal B waited until Terminal A committed before reading the updated value and completing its update
4. Added a version column and used conditional updates to detect conflicting changes. Terminal B's stale update returned UPDATE 0, so it retrieved the latest version and successfully retried
5. Started two transactions using Repeatable Read isolation and updated the same task in both sessions. Terminal B received a 40001 serialization error, rolled back and successfully retried 
6. Locked two task rows in opposite orders across two sessions. PostgreSQL detected the wait and aborted one transaction with a deadlock error

## Commands

(see all in sql files in 04)

## Results

ALTER TABLE tasks
ADD COLUMN IF NOT EXISTS estimate INTEGER NOT NULL DEFAULT 0;
ALTER TABLE
postgres=# SELECT id, title, estimate
FROM tasks
LIMIT 5;
 id | title | estimate
----+-------+----------
(0 rows)

part 1 results:
 estimate
----------
       10
(1 row)

 id | title  | estimate
----+--------+----------
  1 | Task 1 |       12
(1 row)

part 2 results:
 id | title  | estimate
----+--------+----------
  1 | Task 1 |       15
(1 row)

part 3 results:
postgres=# BEGIN;

SELECT estimate
FROM tasks
WHERE id = 1
FOR UPDATE;
BEGIN
 estimate
----------
       13
(1 row)

postgres=*# UPDATE tasks
SET estimate = 15
WHERE id = 1;

COMMIT;
UPDATE 1
COMMIT
postgres=# SELECT id, estimate
FROM tasks
WHERE id = 1;
 id | estimate
----+----------
  1 |       15
(1 row)

part 4 results:
 id | estimate | version
----+----------+---------
  1 |       10 |       0
(1 row)

UPDATE 1
UPDATE 0

 estimate | version
----------+---------
       13 |       1
(1 row)

 id | estimate | version
----+----------+---------
  1 |       15 |       2
(1 row)

part 5 results:
ERROR:  could not serialize access due to concurrent update
postgres=!# ROLLBACK;
ROLLBACK

part 6 results:
ERROR:  deadlock detected
DETAIL:  Process 1168 waits for ShareLock on transaction 888; blocked by process 1160.
Process 1160 waits for ShareLock on transaction 889; blocked by process 1168.
HINT:  See server log for query details.
CONTEXT:  while locking tuple (11363,65) in relation "tasks"

## Observations



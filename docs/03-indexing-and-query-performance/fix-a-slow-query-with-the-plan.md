# Fix a Slow Query with the Plan

## Goal
Generate a million tasks, analyse the open-tasks-by-project query plan, add a composite index and compare, design a partial index for overdue tasks, find an N+1 pattern with pg_stat_statements and replace it with a join, and review index usage. 

## Steps taken

1. Inserted projects and users, check the ID ranges above, then generate one million tasks and run analyze tasks
2. Ran the plan for the first 20 open tasks for project 42, ordered by due date. Recorded the baseline plan and time
3. Created a composite index and rerun the query script. Compared both outputs
4. Designed a partial index for overdue, not-done tasks across all projects
5. Ran N+1 loop and recorded its call counts from pg_stat_statements. Then replaced separate lookups with a join and reran call counts


## Commands
postgres=# DROP TABLE IF EXISTS task_labels CASCADE;
DROP TABLE IF EXISTS labels CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS task_import CASCADE;

postgres=# \dt

docker exec -i task-tracker-db psql -U postgres -v ON_ERROR_STOP=1 < sql/03-indexing-and-query-performance/schema.sql
docker exec -it task-tracker-db psql -U postgres

SELECT COUNT(*) FROM projects;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM tasks;

explain (analyze, buffers)
select id, title, due_date
from tasks
where project_id = 42 and status = 'OPEN'
order by due_date
limit 20;

create index ix_tasks_project_status_due on tasks (project_id, status, due_date);

create index ix_tasks_open_due on tasks (due_date) where status <> 'DONE';
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, title, due_date
FROM tasks
WHERE status <> 'DONE'
AND due_date < CURRENT_DATE
ORDER BY due_date;

CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SELECT id, title FROM tasks WHERE project_id = 42;
SELECT first_name, last_name FROM users WHERE id = 17;
SELECT first_name, last_name FROM users WHERE id = 23;
SELECT first_name, last_name FROM users WHERE id = 31;

SELECT
    calls,
    total_exec_time,
    mean_exec_time,
    rows,
    query
FROM pg_stat_statements
ORDER BY calls DESC
LIMIT 20;

SELECT t.id, t.title, u.first_name, u.last_name
FROM tasks t
JOIN users u ON u.id = t.owner_id
WHERE t.project_id = 42;



## Results

CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
INSERT 0 200
INSERT 0 1000

INSERT 0 1000000
ANALYZE

count
-------
   200
(1 row)

 count
-------
  1000
(1 row)

  count
---------
 1000000
(1 row)

Before index:
Limit  (cost=18096.78..18099.11 rows=20 width=23) (actual time=28.811..31.194 rows=20.00 loops=1)
   Buffers: shared hit=10909
   ->  Gather Merge  (cost=18096.78..18241.32 rows=1241 width=23) (actual time=28.808..31.190 rows=20.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=10909
         ->  Sort  (cost=17096.76..17098.05 rows=517 width=23) (actual time=24.693..24.694 rows=15.33 loops=3)
               Sort Key: due_date
               Sort Method: top-N heapsort  Memory: 27kB
               Buffers: shared hit=10909
               Worker 0:  Sort Method: top-N heapsort  Memory: 27kB
               Worker 1:  Sort Method: top-N heapsort  Memory: 27kB
               ->  Parallel Seq Scan on tasks  (cost=0.00..17083.00 rows=517 width=23) (actual time=0.056..24.508 rows=398.67 loops=3)
                     Filter: ((project_id = 42) AND ((status)::text = 'OPEN'::text))
                     Rows Removed by Filter: 332935
                     Buffers: shared hit=10833
 Planning:
   Buffers: shared hit=51 dirtied=1
 Planning Time: 0.473 ms
 Execution Time: 31.258 ms
(20 rows)

after index:
 Limit  (cost=0.42..76.63 rows=20 width=23) (actual time=0.164..0.270 rows=20.00 loops=1)
   Buffers: shared hit=23 read=3
   ->  Index Scan using ix_tasks_project_status_due on tasks  (cost=0.42..4729.24 rows=1241 width=23) (actual time=0.162..0.264 rows=20.00 loops=1)
         Index Cond: ((project_id = 42) AND ((status)::text = 'OPEN'::text))
         Index Searches: 1
         Buffers: shared hit=23 read=3
 Planning:
   Buffers: shared hit=26 read=1
 Planning Time: 1.382 ms
 Execution Time: 0.357 ms
(10 rows)


 Sort  (cost=67412.28..68332.78 rows=368199 width=23) (actual time=126.355..143.157 rows=371227.00 loops=1)
   Sort Key: due_date
   Sort Method: external merge  Disk: 12368kB
   Buffers: shared hit=11040 read=1206, temp read=1546 written=1551
   ->  Bitmap Heap Scan on tasks  (cost=6378.29..25819.05 rows=368199 width=23) (actual time=46.426..87.139 rows=371227.00 loops=1)
         Recheck Cond: (due_date < CURRENT_DATE)
         Filter: ((status)::text <> 'DONE'::text)
         Rows Removed by Filter: 124389
         Heap Blocks: exact=10833
         Buffers: shared hit=11040 read=1206
         ->  Bitmap Index Scan on ix_tasks_project_status_due  (cost=0.00..6286.24 rows=491872 width=0) (actual time=45.187..45.188 rows=495616.00 loops=1)
               Index Cond: (due_date < CURRENT_DATE)
               Index Searches: 102
               Buffers: shared hit=207 read=1206
 Planning:
   Buffers: shared hit=2
 Planning Time: 0.233 ms
 Execution Time: 151.368 ms
(18 rows)


 calls |   total_exec_time   |   mean_exec_time    | rows |                         query
-------+---------------------+---------------------+------+-------------------------------------------------------
     3 | 0.16741699999999998 | 0.05580566666666667 |    3 | SELECT first_name, last_name FROM users WHERE id = $1
     2 |           28.337916 |           14.168958 |    0 | CREATE EXTENSION IF NOT EXISTS pg_stat_statements
     1 |             0.00875 |             0.00875 |    0 | SHOW shared_preload_libraries
     1 |           34.734792 |           34.734792 | 5028 | SELECT id, title FROM tasks WHERE project_id = $1
(4 rows)

 calls |   total_exec_time   |   mean_exec_time    | rows |                         query
-------+---------------------+---------------------+------+-------------------------------------------------------
     3 | 0.16741699999999998 | 0.05580566666666667 |    3 | SELECT first_name, last_name FROM users WHERE id = $1
     2 |           28.337916 |           14.168958 |    0 | CREATE EXTENSION IF NOT EXISTS pg_stat_statements
     1 |            0.166417 |            0.166417 |    4 | SELECT                                               +
       |                     |                     |      |     calls,                                           +
       |                     |                     |      |     total_exec_time,                                 +
       |                     |                     |      |     mean_exec_time,                                  +
       |                     |                     |      |     rows,                                            +
       |                     |                     |      |     query                                            +
       |                     |                     |      | FROM pg_stat_statements                              +
       |                     |                     |      | ORDER BY calls DESC                                  +
       |                     |                     |      | LIMIT $1
     1 |              16.308 |              16.308 | 5028 | SELECT t.id, t.title, u.first_name, u.last_name      +
       |                     |                     |      | FROM tasks t                                         +
       |                     |                     |      | JOIN users u ON u.id = t.owner_id                    +
       |                     |                     |      | WHERE t.project_id = $1
     1 |             0.00875 |             0.00875 |    0 | SHOW shared_preload_libraries
     1 |           34.734792 |           34.734792 | 5028 | SELECT id, title FROM tasks WHERE project_id = $1
(6 rows)


## Observations
Adding in the index helped postgres to run the query faster. This was because the index finds the matching rows directly, already in order of due_date, and lets postgres avoid doing the sort.

Adding in N+1 index sped up the time from 34.734792 to 16.308

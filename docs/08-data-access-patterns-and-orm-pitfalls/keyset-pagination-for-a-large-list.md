# Keyset Pagination for a Large List

## Goal
On the million-row tasks table, measure page 1, 100 and 5,000 with OFFSET, then implement keyset pagination on (due_date, id) with a supporting index and measure the same pages. 

## Steps taken

1. On the million-row tasks table, time pages 1, 100 and 5,000 using LIMIT and OFFSET
2. Add an index on (due_date, id) and implement the keyset query using the last seen pair
3. Time the same pages using the preceding page's last key as the cursor. Record timings and propose the API's cursor parameters

## Commands
 insert into tasks (project_id, owner_id, title, status, due_date, created_at)
select (random() * 2 + 1)::int,
       (random() * 29 + 1)::int,
       'Task ' || g,
       (array['OPEN','IN_PROGRESS','DONE'])[1 + (random() * 2)::int],
       current_date + ((random() * 120) - 60)::int,
       now() - (random() * interval '365 days')
from generate_series(1001, 1000000) g;


EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
ORDER BY due_date, id
LIMIT 20 OFFSET 0;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
ORDER BY due_date, id
LIMIT 20 OFFSET 1980;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
ORDER BY due_date, id
LIMIT 20 OFFSET 99980;


CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_tasks_due_date_id
ON tasks (due_date, id);

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
ORDER BY due_date, id
LIMIT 20;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
WHERE (due_date, id) > ('2026-10-15', 4489513)
ORDER BY due_date, id
LIMIT 20;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, due_date
FROM tasks
WHERE (due_date, id) > ('2026-10-27', 4513015)
ORDER BY due_date, id
LIMIT 20;



## Results
                                                                 QUERY PLAN
---------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=28076.05..28078.38 rows=20 width=12) (actual time=39.235..40.652 rows=20.00 loops=1)
   Buffers: shared hit=11914
   ->  Gather Merge  (cost=28076.05..144542.64 rows=1000001 width=12) (actual time=39.233..40.650 rows=20.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=11914
         ->  Sort  (cost=27076.03..28117.69 rows=416667 width=12) (actual time=37.768..37.769 rows=20.00 loops=3)
               Sort Key: due_date, id
               Sort Method: top-N heapsort  Memory: 26kB
               Buffers: shared hit=11914
               Worker 0:  Sort Method: top-N heapsort  Memory: 26kB
               Worker 1:  Sort Method: top-N heapsort  Memory: 26kB
               ->  Parallel Seq Scan on tasks  (cost=0.00..15988.67 rows=416667 width=12) (actual time=0.007..19.236 rows=333333.33 loops=3)
                     Buffers: shared hit=11822
 Planning:
   Buffers: shared hit=119
 Planning Time: 0.276 ms
 Execution Time: 40.687 ms
(18 rows)

                                                                 QUERY PLAN
---------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=42148.03..42150.36 rows=20 width=12) (actual time=63.812..65.531 rows=20.00 loops=1)
   Buffers: shared hit=11914
   ->  Gather Merge  (cost=41917.43..158384.02 rows=1000001 width=12) (actual time=63.557..65.482 rows=2000.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=11914
         ->  Sort  (cost=40917.40..41959.07 rows=416667 width=12) (actual time=59.174..59.228 rows=1590.00 loops=3)
               Sort Key: due_date, id
               Sort Method: top-N heapsort  Memory: 229kB
               Buffers: shared hit=11914
               Worker 0:  Sort Method: top-N heapsort  Memory: 229kB
               Worker 1:  Sort Method: top-N heapsort  Memory: 229kB
               ->  Parallel Seq Scan on tasks  (cost=0.00..15988.67 rows=416667 width=12) (actual time=0.016..27.506 rows=333333.33 loops=3)
                     Buffers: shared hit=11822
 Planning Time: 0.127 ms
 Execution Time: 65.596 ms
(16 rows)

                                                                 QUERY PLAN
---------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=65319.79..65322.12 rows=20 width=12) (actual time=136.285..139.227 rows=20.00 loops=1)
   Buffers: shared hit=11914, temp read=1359 written=2720
   ->  Gather Merge  (cost=53675.47..170142.07 rows=1000001 width=12) (actual time=125.387..137.144 rows=100000.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=11914, temp read=1359 written=2720
         ->  Sort  (cost=52675.45..53717.11 rows=416667 width=12) (actual time=118.241..120.088 rows=34225.67 loops=3)
               Sort Key: due_date, id
               Sort Method: external merge  Disk: 7616kB
               Buffers: shared hit=11914, temp read=1359 written=2720
               Worker 0:  Sort Method: external merge  Disk: 7024kB
               Worker 1:  Sort Method: external merge  Disk: 7000kB
               ->  Parallel Seq Scan on tasks  (cost=0.00..15988.67 rows=416667 width=12) (actual time=0.021..23.894 rows=333333.33 loops=3)
                     Buffers: shared hit=11822
 Planning Time: 0.131 ms
 Execution Time: 139.770 ms
(16 rows)


CREATE INDEX

tasks=> SELECT id, due_date
FROM tasks
ORDER BY due_date, id
OFFSET 1979 LIMIT 1;
   id    |  due_date
---------+------------
 4489513 | 2026-10-15
(1 row)

tasks=> SELECT id, due_date
FROM tasks
ORDER BY due_date, id
OFFSET 99979 LIMIT 1;
   id    |  due_date
---------+------------
 4513015 | 2026-10-27
(1 row)

                                                                      QUERY PLAN
------------------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=0.42..1.03 rows=20 width=12) (actual time=0.039..0.044 rows=20.00 loops=1)
   Buffers: shared hit=4
   ->  Index Only Scan using ix_tasks_due_date_id on tasks  (cost=0.42..30412.42 rows=1000000 width=12) (actual time=0.038..0.041 rows=20.00 loops=1)
         Heap Fetches: 0
         Index Searches: 1
         Buffers: shared hit=4
 Planning Time: 0.118 ms
 Execution Time: 0.071 ms
(8 rows)

                                                                     QUERY PLAN
-----------------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=0.42..1.08 rows=20 width=12) (actual time=0.022..0.030 rows=20.00 loops=1)
   Buffers: shared hit=4
   ->  Index Only Scan using ix_tasks_due_date_id on tasks  (cost=0.42..32619.22 rows=991017 width=12) (actual time=0.021..0.025 rows=20.00 loops=1)
         Index Cond: (ROW(due_date, id) > ROW('2026-10-15'::date, 4489513))
         Heap Fetches: 0
         Index Searches: 1
         Buffers: shared hit=4
 Planning:
   Buffers: shared hit=4
 Planning Time: 0.227 ms
 Execution Time: 0.100 ms
(11 rows)

                                                                     QUERY PLAN
-----------------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=0.42..1.08 rows=20 width=12) (actual time=0.060..0.067 rows=20.00 loops=1)
   Buffers: shared hit=4
   ->  Index Only Scan using ix_tasks_due_date_id on tasks  (cost=0.42..29603.75 rows=899390 width=12) (actual time=0.058..0.062 rows=20.00 loops=1)
         Index Cond: (ROW(due_date, id) > ROW('2026-10-27'::date, 4513015))
         Heap Fetches: 0
         Index Searches: 1
         Buffers: shared hit=4
 Planning Time: 0.162 ms
 Execution Time: 0.105 ms
(9 rows)

## Observations
Page 1      Offset 0     Execution time 40.687 ms
Page 100      Offset 1,980     Execution time 65.596 ms
Page 5,000      Offset 99,980     Execution time 139.770 ms

Index Only Scans
Page 1      Execution time 0.071 ms
Page 100      Execution time 0.100 ms
Page 5,000      Execution time 0.105 ms

Cursor parameters are values that tell your API where to continue from when requesting the next page of results
Cursor parameters are just the information your API needs to remember where the previous page ended, so it can retrieve the next page without having to skip thousands of rows

For an API returning tasks in pages, I would use:

limit: Number of tasks to return
cursorDueDate: Due date of the last task returned
cursorId: ID of the last task returned

For the first request, no cursor would be required
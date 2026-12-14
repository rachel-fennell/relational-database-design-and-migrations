# Find and Fix N+1 in the Task API

## Goal
Enable SQL logging and statistics, measure queries for the tasks-with-owners endpoint, add a failing query-count test, fix it with an entity graph, batch fetching and a DTO projection, fix the in-memory pagination warning, enable batching with sequence IDs, and rewrite the statistics report with JdbcClient. 

## Steps taken

1. Enable SQL logging and Hibernate statistics
2. Create 200 tasks across 20 owners and measure N+1
3. Write a failing query-count repository test
4. Test @EntityGraph, batch fetching and DTO projection
5. Fix pagination with collection join fetch
6. Switch to sequence IDs and enable JDBC batching
7. Rewrite project statistics using JdbcClient

## Commands


## Results
|owner_id|count|
|--------|-----|
|29      |29   |
|4       |35   |
|10      |27   |
|7       |31   |
|9       |32   |
|15      |38   |
|6       |38   |
|26      |40   |
|12      |38   |
|24      |31   |
|19      |26   |
|25      |43   |
|30      |15   |
|21      |49   |
|14      |32   |
|3       |40   |
|17      |30   |
|28      |41   |
|20      |27   |
|22      |40   |
|13      |38   |
|1       |26   |
|5       |35   |
|18      |31   |
|2       |28   |
|16      |27   |
|27      |32   |
|23      |41   |
|11      |29   |
|8       |32   |


rachel@BEL-MC-260924B task-api % curl http://localhost:8080/api/tasks
[{"completedAt":null,"dueDate":"2027-01-22","id":1,"status":"IN_PROGRESS","title":"Task 0"},{"completedAt":null,"dueDate":"2026-12-28","id":2,"status":"DONE","title":"Task 1"},{"completedAt":null,"dueDate":"2026-12-21","id":3,"status":"OPEN","title":"Task 2"},{"completedAt":null,"dueDate":"2026-12-18",


## Observations



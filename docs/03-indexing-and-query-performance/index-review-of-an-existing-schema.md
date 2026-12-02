# Index Review of an Existing Schema

## Goal
Below are the ten most frequent queries against the Task API's tasks table (columns id, project_id, assignee_id, title, status, due_date, created_at; 5 million rows), the current indexes and their usage. Decide which indexes to add, change or drop, and justify each decision. Produce one recommendation table covering every query and every index. 

#	Query	Calls per day
1	select * from tasks where id = $1	2,100,000
2	... where project_id = $1 and status = 'OPEN' order by due_date limit 20	900,000
3	... where assignee_id = $1 and status <> 'DONE' order by due_date	600,000
4	update tasks set status = $2 where id = $1	400,000
5	... where project_id = $1 order by created_at desc limit 50	300,000
6	select status, count(*) from tasks where project_id = $1 group by status	200,000
7	... where project_id = $1 and lower(title) like 'abc%'	50,000
8	... where created_at >= $1 (reporting)	100
9	... where status = 'OPEN' and due_date < current_date (overdue job)	24
10	delete from tasks where project_id = $1	10

Index	Definition	idx_scan in the last 30 days
tasks_pkey	(id)	75,000,000
idx_tasks_project	(project_id)	3,400
idx_tasks_project_status	(project_id, status)	36,000,000
idx_tasks_status	(status)	12
idx_tasks_title	(title)	0
idx_tasks_created_at	(created_at)	2,900

## Steps taken
1. Mapped each of the ten queries supplied in the exercise to an existing index, or record that none fits
2. Used the supplied usage counts to flag unused and duplicate indexes
3. Recommended what to add, change or drop in the evidence file and justified each decision

## Commands


## Results
Query recommendations:

Queries with suitable existing indexes
1. Query 1 – Lookup by ID: Keep tasks_pkey (id) – heavily used primary key.
2. Query 4 – Update by ID: Keep tasks_pkey (id) – quickly locates the row.
3. Query 6 – Group by project and status: Keep (project_id, status) – supports filtering and grouping.
4. Query 8 – Created date reporting: Keep idx_tasks_created_at – supports date filtering.
5. Query 10 – Delete by project: Keep idx_tasks_project – helps locate project tasks.

Queries with no suitable existing index:

1. Query 2 – Project, status and due date: None fits – existing index doesn't cover due date ordering.
2. Query 3 – Assignee and unfinished tasks: None fits – no index on assignee_id.
3. Query 5 – Project and created date: None fits – no composite index supports project filtering and newest-first sorting.
4. Query 7 – Title prefix search: None fits – existing title index doesn't support lower(title).
5. Query 9 – Overdue OPEN tasks: None fits – no suitable index for status and due date filtering.

New indexes to add:

- Query 2: (project_id, status, due_date) – supports filtering and sorting.
- Query 3: Partial (assignee_id, due_date) WHERE status <> 'DONE' – targets unfinished tasks.
- Query 5: (project_id, created_at DESC) – supports newest-first sorting.
- Query 7: (project_id, lower(title) text_pattern_ops) – supports case-insensitive prefix searches.
- Query 9: Partial (due_date) WHERE status = 'OPEN' – targets overdue OPEN tasks.

Existing index recommendations:
- tasks_pkey (id) – Keep: Essential and heavily used.
- idx_tasks_project – Keep: Supports project-based deletion.
- idx_tasks_project_status – Keep: Supports grouping and filtering.
- idx_tasks_status – Drop: Almost unused (12 scans).
- idx_tasks_title – Drop: Completely unused (0 scans).
- idx_tasks_created_at – Keep: Supports reporting despite lower usage.

## Observations


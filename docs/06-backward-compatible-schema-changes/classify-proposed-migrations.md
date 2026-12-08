# Classify Proposed Migrations

## Goal
Review the eight proposed migrations below against a tasks table with 50 million rows on PostgreSQL 18, deployed with rolling updates (old and new application versions run side by side). For each, decide whether it is safe in one step; for unsafe ones, outline the safe sequence.

alter table tasks add column priority smallint;
alter table tasks drop column legacy_ref;
alter table tasks alter column title type text; (currently varchar(200))
alter table tasks add constraint uq_tasks_project_title unique (project_id, title);
create index idx_tasks_due on tasks (due_date);
alter table tasks alter column due_date set not null;
alter table tasks add column archived boolean not null default false;
alter table tasks rename column assignee_id to owner_id;

Base each answer on the lock taken, whether the table is rewritten or scanned, and whether the old application version keeps working.

## Steps taken

1. Classified each change as safe or unsafe
2. Wrote the safe sequence for each unsafe change
3. Noted the rollback option for each step

## Commands

## Results
1. alter table tasks add column priority smallint;
safe in one step

2. alter table tasks drop column legacy_ref;
unsafe 
- deploy new code that doesnt use legacy_ref
- wait until old app instances have been removed
- drop column 

3. alter table tasks alter column title type text; (currently varchar(200))
safe

4. alter table tasks add constraint uq_tasks_project_title unique (project_id, title);
unsafe 
- check for existing dups and resolve them
- build unique index concurrently

5. create index idx_tasks_due on tasks (due_date);
unsafe
- use index concuurrently instead
- put in its own flyway migration file

6. alter table tasks alter column due_date set not null;
unsafe
- add a check constraint 
- validate existing rows
- apply not null
- remove the check constraint

7. alter table tasks add column archived boolean not null default false;
safe in one step

8. alter table tasks rename column assignee_id to owner_id;
unsafe
- add new column that is nullable
- run code that supports both columns
- backfill existing records in batches
- switch application reads to owner_id 
- remove old column 


## Observations


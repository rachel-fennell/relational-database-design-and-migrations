# Liquibase Changeset with Rollback

## Goal
Write a changelog that adds an estimate_hours column to tasks with a rollback block, preview it with update-sql, apply it with update, verify, and roll it back with rollback-count 1. 

## Steps taken

1. Create db.changelog-master.yaml and previewed it with liquibase update-sql
2. Apply db.changelog-master.yaml with liquibase update on a separate database and verify the column exists
3. Roll back the change from db.changelog-master.yaml with liquibase rollback-count 1. Record the column check and the DATABASECHANGELOG entries before and after rollback


## Commands
brew install liquidbase-community
 brew install --cask liquibase-community
liquibase update-sql
liquibase init project
liquibase init start-h2
liquibase update-sql --changelog-file=task-api/src/main/resources/db/changelog/db.changelog-master.yaml
liquibase update
liquibase update --changelog-file=task-api/src/main/resources/db/changelog/db.changelog-master.yaml
liquibase rollback-count 1 --changelog-file=task-api/src/main/resources/db/changelog/db.changelog-master.yaml

## Results
Setting up new Liquibase project in '/Users/rachel/relational-database-design-and-migrations/.'...

Created example changelog file '/Users/rachel/relational-database-design-and-migrations/example-changelog.sql'
Created example defaults file '/Users/rachel/relational-database-design-and-migrations/liquibase.properties'


-- Create Database Lock Table
CREATE TABLE PUBLIC.DATABASECHANGELOGLOCK (ID INT NOT NULL, LOCKED BOOLEAN NOT NULL, LOCKGRANTED TIMESTAMP, LOCKEDBY VARCHAR(255), CONSTRAINT PK_DATABASECHANGELOGLOCK PRIMARY KEY (ID));

-- Initialize Database Lock Table
DELETE FROM PUBLIC.DATABASECHANGELOGLOCK;

INSERT INTO PUBLIC.DATABASECHANGELOGLOCK (ID, LOCKED) VALUES (1, FALSE);

-- Lock Database
UPDATE PUBLIC.DATABASECHANGELOGLOCK SET LOCKED = TRUE, LOCKEDBY = 'BEL-MC-260924B.local (192.168.0.34)', LOCKGRANTED = NOW() WHERE ID = 1 AND LOCKED = FALSE;

-- Create Database Change Log Table
CREATE TABLE PUBLIC.DATABASECHANGELOG (ID VARCHAR(255) NOT NULL, AUTHOR VARCHAR(255) NOT NULL, FILENAME VARCHAR(255) NOT NULL, DATEEXECUTED TIMESTAMP NOT NULL, ORDEREXECUTED INT NOT NULL, EXECTYPE VARCHAR(10) NOT NULL, MD5SUM VARCHAR(35), DESCRIPTION VARCHAR(255), COMMENTS VARCHAR(255), TAG VARCHAR(255), LIQUIBASE VARCHAR(20), CONTEXTS VARCHAR(255), LABELS VARCHAR(255), DEPLOYMENT_ID VARCHAR(10));

-- *********************************************************************
-- Update Database Script
-- *********************************************************************
-- Change Log: example-changelog.sql
-- Ran at: 07/12/2026, 13:00
-- Against: DBUSER@jdbc:h2:tcp://localhost:9090/mem:dev
-- Changeset example-changelog.sql::1::your.name
-- example comment
create table person (
    id int primary key auto_increment not null,
    name varchar(50) not null,
    address1 varchar(50),
    address2 varchar(50),
    city varchar(30)
);
Liquibase command 'update-sql' was executed successfully.



Running Changeset: example-changelog.sql::1::your.name
Running Changeset: example-changelog.sql::2::your.name
Running Changeset: example-changelog.sql::3::other.dev

UPDATE SUMMARY
Run:                          3
Previously run:               0
Filtered out:                 0
-------------------------------
Total change sets:            3
Liquibase: Update has been successful. Rows affected: 0
Liquibase command 'update' was executed successfully.


Rolling Back Changeset: task-api/src/main/resources/db/changelog/db.changelog-master.yaml::2::tasks-team
Liquibase command 'rollback-count' was executed successfully.


## Observations
There was an error when parsing the data in the changelog files during this task. There should have been "" around a variable. Once this was corrected, it all ran as expected.


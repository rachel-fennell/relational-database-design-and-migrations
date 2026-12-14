# Relational Database Design and Migrations

## Technologies
- PostgreSQL 18
- Docker and Docker Compose
- Java 25
- Kotlin DSL for Gradle configuration
- Spring Boot
- Spring Data JPA / Hibernate
- Flyway
- Liquibase
- Git and GitHub

## Prerequisites
Install the following before running the project:

- Docker Desktop
- Java 25
- A terminal capable of running shell commands

Docker Compose runs the PostgreSQL database and application in containers

## Getting Started
### 1. Clone the repository

```bash
git clone https://github.com/rachel-fennell/relational-database-design-and-migrations.git

cd relational-database-design-and-migrations
```

### 2. Start the database and application
Build and start the services:

```bash
docker compose up --build
```

This starts:
| PostgreSQL | `localhost:5436` |
| Task API | `http://localhost:8080` |

The database uses the following development credentials:
| Database | `tasks` |
| Username | `tasks` |
| Password | `password` |

### 3. Connect to PostgreSQL
To open a PostgreSQL terminal inside the database container:

```bash
docker compose exec db psql -U tasks -d tasks
```

### 4. Run SQL scripts
SQL exercises are organised by module under the `sql/` directory.

For example, to run a SQL script:

```bash
docker compose exec -it db psql -U tasks -d tasks < sql/01-relational-modelling-fundamentals/example.sql
```

Replace the example filename with the SQL script you want to run

## Running and Testing the Application
The Spring Boot application is located in `task-api/` and uses Gradle.


### Run using Docker Compose

From the repository root:
```bash
docker compose up --build
```

To stop the services:
```bash
docker compose down
```

To stop the services and delete the development database volume:
```bash
docker compose down -v
```

## Learning Modules

Each module has its own documentation folder under `docs/`. The corresponding Git tag identifies the repository state for that module:

Module 01 | Relational Modelling Fundamentals | [docs/01](docs/01-relational-modelling-fundamentals/) | [module-01]
Module 02 | Normalisation and When to Denormalise | [docs/02](docs/02-normalisation-and-when-to-denormalise/) | [module-02]
Module 03 | Indexing and Query Performance | [docs/03](docs/03-indexing-and-query-performance/) | [module-03]
Module 04 | Transactions and Concurrency | [docs/04](docs/04-transactions-and-concurrency/) | [module-04]
Module 05 | Versioned Migrations with Flyway and Liquibase | [docs/05](docs/05-versioned-migrations-with-flyway-and-liquibase/) | [module-05]
Module 06 | Backward-Compatible Schema Changes | [docs/06](docs/06-backward-compatible-schema-changes/) | [module-06]
Module 07 | Working Safely with Production Databases | [docs/07](docs/07-working-safely-with-production-databases/) | [module-07]
Module 08 | Data Access Patterns and ORM Pitfalls | [docs/08](docs/08-data-access-patterns-and-orm-pitfalls/) | [module-08]


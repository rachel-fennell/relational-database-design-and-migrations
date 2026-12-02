erDiagram
	direction TB
	PROJECTS {
		bigint id PK ""  
		varchar name UK "unique, not null"  
        bigint owner_id FK ""
	}

	TASKS {
		bigint id PK ""  
		bigint project_id FK "on delete cascade"  
		bigint assignee_id FK "on delete restrict"  
		varchar title  "not null"  
	}

	USERS {
		bigint id PK ""  
		varchar full_name  "not null"  
		varchar email UK "unique, not null"  
	}

	LABELS {
		bigint id PK ""  
		varchar name "unique, not null"  
	}

	TASK_LABELS {
		bigint id PK ""  
		bigint task_id FK "on delete cascade"  
		bigint label_id FK ""  
	}

	PROJECTS}o--||USERS:"owns"
    USERS|o--o{TASKS:"assigned to"
    PROJECTS||--o{TASKS:"contains"    
    TASKS||--o{TASK_LABELS:"has"
    TASK_LABELS}o--||LABELS:"applied in"
    
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE projects (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL,
    owner_id BIGINT NOT NULL,
    CONSTRAINT fk_project_owner
        FOREIGN KEY (owner_id)
        REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE TABLE tasks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL,
    assignee_id BIGINT,
    title VARCHAR(255) NOT NULL,
    CONSTRAINT fk_task_project
        FOREIGN KEY (project_id)
        REFERENCES projects(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_task_assignee
        FOREIGN KEY (assignee_id)
        REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE TABLE labels (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE task_labels (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    task_id BIGINT NOT NULL,
    label_id BIGINT NOT NULL,
    CONSTRAINT fk_task_label_task
        FOREIGN KEY (task_id)
        REFERENCES tasks(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_task_label_label
        FOREIGN KEY (label_id)
        REFERENCES labels(id)
        ON DELETE RESTRICT,
    CONSTRAINT unique_task_label
        UNIQUE (task_id, label_id)
);
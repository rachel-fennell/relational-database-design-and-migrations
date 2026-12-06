# Design an Idempotent Create

## Goal
Design the table, request header and transaction steps that make POST /api/tasks idempotent with an Idempotency-Key, including caller-and-operation scoping, request fingerprints, rollback before reading a concurrent winner's response, and how long keys are kept. 

## Steps taken

1. Created the idempotency_keys table in the schema
2. Describe how POST /api/tasks uses Idempotency-Key to store the completed response and task in one transa
3. Explain in the design file what happens on failure, a changed payload or a concurrent duplicate

## Commands
CREATE TABLE idempotency_keys (
    caller_id BIGINT NOT NULL,
    operation VARCHAR(100) NOT NULL,
    key VARCHAR(100) NOT NULL,
    request_hash TEXT NOT NULL,
    response JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    PRIMARY KEY (caller_id, operation, key)
);

The composite primary key scopes keys to each caller and operation, preventing callers from accessing each other's responses

## Results
The client sends POST /api/tasks with an Idempotency-Key header and task details.
1. Validate the request and calculate its fingerprint.
2. Begin a transaction and insert the idempotency key.
3. If the key exists, compare fingerprints.
4. If they match, return the stored response; if not, return 409 Conflict.
5. If new, create the task and store the response.
6. Commit both changes together.

Edge cases
- Failures: Roll back the transaction so the client can retry
- Changed payload: Return 409 Conflict if the same key is used with different data
- Concurrent requests: The unique constraint prevents duplicates. The losing transaction must roll back before reading the winner's response in a new transaction
- Caller isolation: Keys are unique per caller and operation
- Key expiry: Keep keys for 24 hours, then delete them. Reusing an expired key may create a new task

## Observations


# JSONB or Columns?

## Goal
For six proposed attributes (task priority, customer-specific custom fields, a webhook payload, due date, estimated hours, UI layout preferences), decide whether each should be a typed column, a related table or JSONB, and justify each. 

## Steps taken

1. Decided whether each should be a typed column, a related table or JSONB and justified each
2. For each attribute, noted whether every row has it, whether you filter or join on it and what constraints apply

## Commands


## Results
1. task priority: typed column
- every task should have a priority
- no joins required, frequently filtered and sorted by priority
- should be not null 

2. customer-specific custom fields: related tables
- not present on every row, depends on customer
- may require joins for filtering on customer specific items
- 

3. a webhook payload: jsonb
- only present if a webhook is received
- usually retrived as a complete payload so no regular joins required
- must contain valid json structure

4. due date: typed column
- some tasks may not have a due date
- filtered frequently but no joins required
- must be valid date

5. estimated hours: typed column
- some tasks may not have estimate
- can be filtered/sorted for reporting, no joins required
- must be numeric 

6. UI layout preferences: jsonb
- preferences may vary between users so not present on every row
- retrieved together for relevent user so would not need joins or filtering
- must be valid json

## Observations



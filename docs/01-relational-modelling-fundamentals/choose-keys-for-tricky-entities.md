# Choosing keys for tricky entities

## Goal

For countries, invoices, user sessions created by mobile clients offline, and audit log entries, choose the primary key type and any unique constraints, and justify each in one sentence. 

## Steps taken

1. Analysed the four entities (countries, invoices, user sessions and audit log entries), considering their stability, size and identifier requirements
2. Selected an appropriate primary key type for each entity: natural key, BIGINT identity or UUID
3. Identified additional unique constraints where necessary to protect data integrity

## Commands


## Results

Entity	            Primary key	                            Additional unique constraints
Countries	        country_code CHAR(2) (natural key)	    country_code UNIQUE
Invoices	        id BIGINT GENERATED ALWAYS AS IDENTITY	invoice_number UNIQUE
User sessions	    id UUID (client-generated)	            None required
Audit log entries	id BIGINT GENERATED ALWAYS AS IDENTITY	None required

## Observations
Natural keys are useful when an entity already has a stable, meaningful identifier, while surrogate keys and UUIDs provide flexibility when identifiers need to be generated internally or independently by offline clients
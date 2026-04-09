-- Orbis: Create isolated databases for each microservice
-- Runs on first PostgreSQL container startup only

CREATE DATABASE db_auth;
CREATE DATABASE db_orders;
CREATE DATABASE db_payments;
CREATE DATABASE db_inventory;
CREATE DATABASE db_notifications;

-- Grant full access to the orbis user on each database
GRANT ALL PRIVILEGES ON DATABASE db_auth TO orbis;
GRANT ALL PRIVILEGES ON DATABASE db_orders TO orbis;
GRANT ALL PRIVILEGES ON DATABASE db_payments TO orbis;
GRANT ALL PRIVILEGES ON DATABASE db_inventory TO orbis;
GRANT ALL PRIVILEGES ON DATABASE db_notifications TO orbis;

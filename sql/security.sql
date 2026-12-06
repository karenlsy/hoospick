-- Database-level access control for HooEats (MySQL 8.4 / Cloud SQL)
-- Separates developer/admin DDL access from the runtime web app account.

CREATE USER IF NOT EXISTS 'hooeats_app'@'%' IDENTIFIED BY 'cs4750_app';

GRANT SELECT, INSERT, UPDATE, DELETE ON hooeats.* TO 'hooeats_app'@'%';

-- App never deletes account identity rows directly
REVOKE DELETE ON hooeats.Account FROM 'hooeats_app'@'%';
REVOKE DELETE ON hooeats.UVAEmails FROM 'hooeats_app'@'%';

FLUSH PRIVILEGES;

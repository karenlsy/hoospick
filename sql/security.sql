-- Database-level access control for HooEats (MySQL 8.4 / Cloud SQL)
-- Separates developer/admin DDL access from the runtime web app account.

CREATE USER IF NOT EXISTS 'hooeats_app'@'%' IDENTIFIED BY 'cs4750_app';

GRANT SELECT, INSERT, UPDATE ON hoospick.* TO 'hooeats_app'@'%';

-- App never deletes account identity rows directly (no DELETE on Account and UVAEmails tables), grant DELETE for other tables
GRANT DELETE ON hoospick.Review TO 'hooeats_app'@'%';
GRANT DELETE ON hoospick.RecommendedItem TO 'hooeats_app'@'%';
GRANT DELETE ON hoospick.Writes TO 'hooeats_app'@'%';
GRANT DELETE ON hoospick.AccountPhone TO 'hooeats_app'@'%';
GRANT DELETE ON hoospick.MenuItem TO 'hooeats_app'@'%';
GRANT DELETE ON hoospick.EateryBestSellers TO 'hooeats_app'@'%';
GRANT DELETE ON hoospick.EateryWaysToOrder TO 'hooeats_app'@'%';

-- grant EXECUTE for stored procedures
GRANT EXECUTE ON PROCEDURE hoospick.GetAllEateryReviews TO 'hooeats_app'@'%';

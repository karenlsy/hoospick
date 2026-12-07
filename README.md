# HooEats

CS 4750 Database project — web app for UVA students to search, filter, sort, and review eateries around Grounds, and for restaurant owners to manage their eateries and menus.

# Google Cloud Run URL: https://hooeats.cloud.run/

## Stack

- **Frontend:** Vanilla HTML/CSS/JS (`index.html`, `style.css`, `app.js`)
- **Backend:** PHP 8.4 + PDO (`API/*.php`)
- **Database:** MySQL 8.4 / Google Cloud SQL (`schema.sql`, `sql/security.sql`)
- **Hosting:** Docker + Apache on Google Cloud Run (`Dockerfile`)

## Setup for GCP

Cloud SQL:
1. Navigate to Cloud SQL > Instances and create a new instance
2. Within newly created instance, navigate to Databases tab and create a new database named hoospick
3. Navigate back to the Overview tab and import sql/tablessetup.sql within github.com/karenlsy/hoospick to set up and populate tables with example datasets.
4. (Setting up the environment for Google Cloud Run later):
Open Cloud Shell and run the queries in sql/storedprocedures.sql and sql/security.sql (in order) within github.com/karenlsy/hoospick

Cloud Run:
1. Navigate to Cloud Run > Overview and deploy a web service using Connect Repository
2. Use Cloud Build and Set Up with Cloud Build
   1. Set up source repository with repository provider as GitHub and the repository as karenlsy/hoospick (or a repository with the same files)
   2. Set up build configuration with branch as ^main$ and build type as Dockerfile with source location /Dockerfile
3. Within the new Cloud Run service, navigate to the Containers tab and under Variables and Secrets, add the following variables:
   1. Name: INSTANCE_CONNECTION_NAME, Value: hoospick:us-east4:hoospick (or the instance connection name of your Cloud SQL instance)
   2. Name: DB_NAME, Value: hoospick (or the name of the database you created within your Cloud SQL instance)
   3. Name: DB_USER, Value: hooeats_app (or the name of the user you created using sql/security.sql)
   4. Name: DB_PASSWORD, Value: cs4750_app (or the password associated with the user you created using sql/security.sql)
4. Also within the Containers tab, scroll down to Cloud SQL connections and add the connection of your Cloud SQL instance (e.g. hoospick:us-east4:hoospick)
5. Redeploy changes. The deployed website should be accessible through the URL listed at the top of the page. 

## General Database setup

1. Load the 11 normalized tables into MySQL / Cloud SQL:
   ```sh
   mysql -u root -p hoospick < schema.sql
   ```
2. Apply database-level privileges:
   ```sh
   mysql -u root -p hoospick < sql/security.sql
   ```

## Run locally

1. Copy `config/env.example.php` to `config/env.php` and fill in your MySQL or Cloud SQL Auth Proxy credentials.
2. Start PHP's built-in web server from the repo root:
   ```sh
   php -S localhost:8000
   ```
3. Open [http://localhost:8000](http://localhost:8000).

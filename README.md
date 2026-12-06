# HooEats

CS 4750 Database project — web app for UVA students to search, filter, sort, and review eateries around Grounds, and for restaurant owners to manage their eateries and menus.

## Stack

- **Frontend:** Vanilla HTML/CSS/JS (`index.html`, `style.css`, `app.js`)
- **Backend:** PHP 8.4 + PDO (`API/*.php`)
- **Database:** MySQL 8.4 / Google Cloud SQL (`schema.sql`, `sql/security.sql`)
- **Hosting:** Docker + Apache on Google Cloud Run (`Dockerfile`)

## Database setup

1. Load the 11 normalized tables into MySQL / Cloud SQL:
   ```sh
   mysql -u root -p hooeats < schema.sql
   ```
2. Apply database-level privileges:
   ```sh
   mysql -u root -p hooeats < sql/security.sql
   ```

## Run locally

1. Copy `config/env.example.php` to `config/env.php` and fill in your MySQL or Cloud SQL Auth Proxy credentials.
2. Start PHP's built-in web server from the repo root:
   ```sh
   php -S localhost:8000
   ```
3. Open [http://localhost:8000](http://localhost:8000).

## TODO (remaining)

- Integrate and test `GetEateryReviews` stored procedure in Cloud SQL and `API/reviews.php`.
- Add final Cloud Run / Cloud SQL deployment steps and live URL notes for the final report.

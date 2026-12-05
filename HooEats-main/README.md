# HooEats frontend prototype

## Run locally

Run this command from the project folder.

```sh
python3 -m http.server 8000
```

Open [http://localhost:8000](http://localhost:8000). No package installation
required.

## About the prototype

This is a standalone UI prototype, not a complete database application. It uses
browser localStorage for sample eateries, demo accounts, reviews and owner
edits, and sessionStorage for the selected demo account. Demo login
intentionally has no password and is not authentication. Do not enter real
personal information. The sample names, addresses, and available phone numbers
and hours come from the proposal’s OpenStreetMap extract. Price tiers,
distances, and ordering options are illustrative. No real ratings are preloaded.
The menus are empty until a demo owner adds one. It does not connect to UVA
MySQL, synchronize devices, verify UVA email, or implement actual server-side
security.

## Try it

- Create a demo account with a fictional @virginia.edu address.
- Explore eateries and change filters/sorting.
- Open an eatery, write a review, edit it and delete it.
- Create another account and see public reviews in the same browser.
- Manage: add a fictional eatery with menu items, price and ordering options;
  review it and recommend items.
- Profile: edit demo contact information and view review history.

## Backend integration

Replace local state reads/writes in app.js with fetch calls to PHP JSON
endpoints. Never expose MySQL credentials to JavaScript. Implement PHP sessions,
password_hash/password_verify, CSRF, PDO prepared statements, input validation,
ownership checks, and database transactions. Use the existing 11-table schema;
review identity is (eatery_ID, reviewer), not a review ID. Return public review
fields with anonymous usernames masked server-side. The owner dashboard must use
Manages on the server, not browser state. Use GetEateryReviews and the rating
CHECK constraint after verifying they exist. Retrieve menus, best sellers and
ordering options from their actual tables. The frontend's demo object shape is
not a substitute for the SQL schema.

### Suggested endpoints

| Method | Path                   | Operations             |
| ------ | ---------------------- | ---------------------- |
| GET    | `/api/eateries.php`    |                        |
| GET    | `/api/eatery.php?id=…` |                        |
| POST   | `/api/register.php`    |                        |
| POST   | `/api/login.php`       |                        |
| POST   | `/api/logout.php`      |                        |
| GET    | `/api/profile.php`     |                        |
| POST   | `/api/review.php`      | Create, update, delete |
| POST   | `/api/manage.php`      |                        |

Implement these endpoints separately from the frontend.

## Files

- `index.html` — page shell
- `style.css` — responsive design
- `app.js` — routing, demo state and UI

Test status: JavaScript syntax checked with Node. Browser interactions and
database integration have not been independently end-to-end tested.
# HooEats

# RoadReady

RoadReady is a vehicle maintenance dashboard. Users create an account, add their vehicles, schedule upcoming maintenance, review service history, and read short guides on why each service matters.

**Stack:** Node.js + Express 5 (REST/JSON API, session cookies) · MySQL 8 (`mysql2`) · bcrypt password hashing (`bcryptjs`) · vanilla JavaScript front-end using `fetch()` + Bootstrap 5.

---

## 1. Project Overview

| Page | What it does | API used |
|---|---|---|
| Register / Login / Logout (`/forms/*`) | Account creation, sign-in, sign-out | `/api/auth/*` |
| Dashboard | Current vehicle, next service, yearly service count/cost, status, upcoming + recent maintenance | `GET /api/dashboard` |
| My Vehicle | Lists the user's vehicles, shows details and an estimated value, **imports vehicles from a CSV file** | `GET /api/vehicle`, `POST /api/vehicle/import`, `GET /api/vehicle/:id/value` |
| Maintenance | Per-vehicle schedule and history; **add, complete, and delete scheduled items** | `GET/POST/PATCH/DELETE /api/maintenance` |
| Reminders | Due-soon / overdue view of the scheduled maintenance for a vehicle | `GET /api/maintenance` |
| Maintenance Guide | Articles loaded from the database | `GET /api/maintenance-guide` |
| Profile | Shows account info, **changes password** | `GET /api/auth/me`, `POST /api/auth/change-password` |

Pages other than login/register require an authenticated session. Unauthenticated page requests are redirected to the login page; unauthenticated API requests receive `401` JSON.

---

## 2. Setup Instructions

### Prerequisites
- Node.js 18 or newer (tested on Node 22)
- MySQL 8+ or MariaDB 10.4.32+ (the included fresh-install SQL targets MariaDB 10.4.32 / MySQL 8+)

### Demo Login Accounts

The `setup.sql` file includes five demo accounts with valid bcrypt password hashes. After importing the database, you can use any of the following accounts to log in:

| Email | Password |
|---|---|
| sam.rivera@example.com | `MapleRoad!47` |
| jamie.chen@example.com | `SilverTire!83` |
| alicia.gomez@example.com | `CedarDrive!26` |
| marcus.webb@example.com | `AmberWrench!59` |
| priya.patel@example.com | `RiverTrail!72` |

These accounts are provided for local development and testing. You can log in using an existing demo account or register a new account through the registration page.

**Note:** These demo accounts and their associated sample vehicles are inserted when you run `setup.sql`.

### Steps

1. **Clone and install dependencies**
   ```bash
   git clone https://github.com/Etown-CS310/RoadReady.git
   cd RoadReady
   npm install
   ```

2. **Create the database** (MySQL shell or phpMyAdmin)
   ```sql
   CREATE DATABASE roadready;
   ```

3. **Load the schema and sample data**
   ```bash
   mysql -u <your_user> -p roadready < setup.sql
   ```
   (Or import `setup.sql` in phpMyAdmin with the `roadready` database selected.) This is a **fresh-install script** intended for an empty database. Run it once; it inserts sample rows with fixed IDs and is not an idempotent migration.

4. **Configure environment variables** – copy the template and fill it in:
   ```bash
   cp .env.example .env
   ```

   | Variable | Required | Description |
   |---|---|---|
   | `DB_HOST` | yes | Database host, e.g. `localhost` |
   | `DB_PORT` | yes | Database port, usually `3306` |
   | `DB_USER` | yes | Database user |
   | `DB_PASSWORD` | yes | Database password (blank is fine for default XAMPP root) |
   | `DB_NAME` | yes | `roadready` |
   | `PORT` | no | Web server port (default `3000`) |
   | `SESSION_SECRET` | recommended | Long random string used to sign session cookies |
   | `AUTODEV_API_KEY` | no | Auto.dev key for the "Estimated Value" card; without it that card shows "Unavailable" |

   `.env` is git-ignored. **Never commit it.**

5. **Run the app**
   ```bash
   npm start        # node server/server.js
   # or, for auto-reload during development:
   npm run dev      # nodemon server/server.js
   ```

6. Open **http://localhost:3000** (or your `PORT`) → you will be sent to the login page.

7. **Optional: configure Google Sign-In**
   Add these values to your private `.env` file:
   ```dotenv
    GOOGLE_CLIENT_ID=4191886243-pumumj152bigv5crvf6l623qtauimcd2.apps.googleusercontent.com
    GOOGLE_CLIENT_SECRET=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
    GOOGLE_CALLBACK_URL=http://localhost:3000/api/auth/google/callback
   ```
   In Google Cloud Console, register the exact callback URL as an authorized redirect URI. The current callback token exchange in `server/routes/auth.js` also hard-codes the localhost callback URL, so Google Sign-In is currently configured for local development; update that code before deploying under a different domain.

8. **Try it out:** You can either log in using one of the demo accounts listed in the **Demo Login Accounts** section above or click **Register** to create a new account.

   If you register a new account, it will start without any vehicles. Navigate to **My Vehicle → Import CSV** and upload the included `sample-vehicles.csv` file.

   The CSV requires the following columns: `make`, `model`, `model_year`, and `current_mileage`.

   Optional columns include: `vin`, `nickname`, `trim`, `engine`, `transmission`, `body_type`, and `image_url`.

   Once you have added vehicles, visit the **Maintenance** page to add maintenance schedule items and explore the other features.

   > **Demo accounts:** The sample users included in `setup.sql` have valid bcrypt password hashes and can log in using the email addresses and passwords listed in the **Demo Login Accounts** section. They are provided for local development and testing.

   **Quick connectivity check:** `GET /api/test-db` returns a JSON response confirming the database connection:

   ```json
   {
     "success": true,
     "message": "Connected to MySQL"
   }

---

## 3. Database Design

### Entity Relationship Diagram (ERD)

The RoadReady database contains ten tables and three views. The schema supports user accounts, vehicle ownership and sharing, maintenance scheduling, service history, maintenance guides, vehicle photos, and both standard and custom reminders.

```mermaid
erDiagram
    users ||--o{ user_vehicles : "has access to"
    vehicles ||--o{ user_vehicles : "shared with"

    vehicles ||--o{ vehicle_maintenance_schedule : "has scheduled maintenance"
    vehicles ||--o{ maintenance_history : "has service history"
    vehicles ||--o{ vehicle_photos : "has photos"

    maintenance_types ||--o{ vehicle_maintenance_schedule : "classifies"
    maintenance_types ||--o{ maintenance_history : "classifies"
    maintenance_types ||--o| maintenance_guide_articles : "has guide"

    users ||--o{ reminders : "owns"
    vehicle_maintenance_schedule ||--o{ reminders : "triggers"

    user_vehicles ||--o{ custom_reminders : "has custom reminders"

    users {
        int id PK
        varchar email UK
        varchar password_hash
        varchar full_name
        varchar avatar_url
        timestamp created_at
        timestamp updated_at
    }

    vehicles {
        int id PK
        varchar vin UK
        varchar nickname
        varchar make
        varchar model
        smallint model_year
        varchar trim
        varchar engine
        varchar transmission
        varchar body_type
        int current_mileage
        varchar image_url
        decimal estimated_value
        timestamp created_at
        timestamp updated_at
    }

    user_vehicles {
        int user_id PK, FK
        int vehicle_id PK, FK
        varchar role
        timestamp created_at
    }

    maintenance_types {
        int id PK
        varchar name UK
        int default_interval_miles
        int default_interval_months
        timestamp created_at
    }

    maintenance_guide_articles {
        int id PK
        int maintenance_type_id FK, UK
        varchar title
        varchar summary
        text body_markdown
        text risks_if_skipped
        timestamp updated_at
    }

    vehicle_maintenance_schedule {
        int id PK
        int vehicle_id FK
        int maintenance_type_id FK
        int due_mileage
        date due_date
        varchar status
        varchar notes
        timestamp created_at
        timestamp updated_at
    }

    maintenance_history {
        int id PK
        int vehicle_id FK
        int maintenance_type_id FK
        date service_date
        int mileage_at_service
        int cost_cents
        varchar shop_name
        varchar notes
        timestamp created_at
    }

    reminders {
        int id PK
        int user_id FK
        int schedule_id FK
        int lead_time_miles
        int lead_time_days
        varchar channel
        timestamp sent_at
        timestamp created_at
    }

    vehicle_photos {
        int id PK
        int vehicle_id FK
        varchar image_url
        timestamp created_at
    }

    custom_reminders {
        int id PK
        int user_id FK
        int vehicle_id FK
        varchar name
        date due_date
        int due_mileage
        varchar notes
        timestamp completed_at
        timestamp created_at
        timestamp updated_at
    }
```

### Database Tables

| Table | Purpose |
|---|---|
| `users` | Stores user accounts, including email addresses, bcrypt password hashes, names, and profile images. |
| `vehicles` | Stores vehicle information, including VIN, make, model, year, trim, engine, transmission, mileage, photos' primary image URL, and estimated value. |
| `user_vehicles` | Connects users to vehicles through a many-to-many relationship. Stores each user's access role for a vehicle. |
| `maintenance_types` | Stores the maintenance service catalog, including default mileage and time intervals. |
| `maintenance_guide_articles` | Stores maintenance guide articles associated with maintenance types. Each maintenance type can have one guide article. |
| `vehicle_maintenance_schedule` | Stores upcoming maintenance tasks for vehicles, including due mileage, due dates, status, and notes. |
| `maintenance_history` | Records completed maintenance services, including service date, mileage, cost, repair shop, and notes. |
| `reminders` | Stores standard reminders associated with users and scheduled maintenance items, including notification lead times and delivery channel. |
| `vehicle_photos` | Stores additional photo URLs associated with vehicles. |
| `custom_reminders` | Stores user-created reminders for vehicles, including custom names, due dates, due mileage, notes, and completion timestamps. |

### Database Views

The database also defines three views used to summarize vehicle maintenance information:

| View | Purpose |
|---|---|
| `vehicle_next_service` | Returns the next scheduled maintenance mileage for each vehicle that has an incomplete maintenance item. |
| `vehicle_maintenance_this_year` | Summarizes the number of completed maintenance services and total service costs for each vehicle during the current year. |
| `vehicle_status` | Calculates an overall maintenance status for each vehicle based on its incomplete scheduled maintenance items (`overdue`, `soon`, or `good`). |

### Relationships and Data Integrity

- **Users and vehicles:** The `user_vehicles` table connects users and vehicles, allowing multiple users to have access to vehicles and users to manage multiple vehicles.
- **Vehicle maintenance:** Each vehicle can have multiple scheduled maintenance items and maintenance history records.
- **Maintenance types:** Scheduled maintenance and service history records reference the maintenance type catalog.
- **Maintenance guides:** Each guide article belongs to one maintenance type. The unique constraint on `maintenance_type_id` prevents multiple guide articles for the same type.
- **Vehicle photos:** Each vehicle can have multiple associated photo records.
- **Standard reminders:** Each reminder belongs to a user and references a scheduled maintenance item.
- **Custom reminders:** Each custom reminder references a user-vehicle relationship through the composite foreign key (`user_id`, `vehicle_id`). This ensures that a custom reminder is associated with a vehicle the user has access to.

Foreign keys use `ON DELETE CASCADE` where appropriate so that dependent records are removed when their parent records are deleted. For example, deleting a vehicle removes its associated user access records, maintenance schedule, maintenance history, vehicle photos, and custom reminders.

---

## 4. API Documentation

All endpoints are JSON. Authentication uses a session cookie set by `POST /api/auth/login` (the front-end sends it with `credentials: "include"`). Every error response has the shape:

```json
{ "success": false, "message": "Human-readable explanation." }
```

### Status codes used

| Code | Meaning in this app |
|---|---|
| 200 OK | Successful read/update/delete/login |
| 201 Created | Resource created (register, add maintenance, import vehicles) |
| 400 Bad Request | Missing/invalid field, malformed JSON |
| 401 Unauthorized | Not logged in, wrong credentials, wrong current password |
| 403 Forbidden | Logged in but the vehicle is not yours (`POST /api/maintenance/:vehicleId`) |
| 404 Not Found | Record doesn't exist or isn't yours; unknown `/api/...` route |
| 409 Conflict | Duplicate email or duplicate VIN |
| 500 Internal Server Error | Unexpected server/database error |

### Authentication

#### `POST /api/auth/register`
Create an account. Validates required fields, email format, password length (8–72 bytes), and rejects duplicate emails. Password is hashed with bcrypt before storage.

Body:
```json
{ "fullName": "Test User", "email": "t@example.com", "password": "password123" }
```
Response `201`:
```json
{ "success": true, "message": "Account created successfully.", "userId": 6 }
```
Errors: `400` (missing/invalid field, short password), `409` (email already registered), `500`.

#### `POST /api/auth/login`
Verify credentials and start a session.

Body: `{ "email": "t@example.com", "password": "password123" }`

Response `200`:
```json
{ "success": true, "user": { "id": 6, "email": "t@example.com", "fullName": "Test User", "avatarUrl": null } }
```
Errors: `400` (missing fields), `401` (`"Invalid email or password."`), `500`.

#### `POST /api/auth/logout`
Destroys the session. Response `200`: `{ "success": true }`. Error: `500`.

#### `GET /api/auth/me`
Returns the logged-in user. `200`: `{ "success": true, "user": { ... } }`. `401`: `{ "success": false, "user": null }`.

#### `POST /api/auth/change-password` 🔒
Body: `{ "currentPassword": "...", "newPassword": "..." }`
Response `200`: `{ "success": true, "message": "Password updated successfully." }`
Errors: `400` (invalid/same password), `401` (not logged in or current password wrong), `404`, `500`.

### Vehicles

#### `GET /api/vehicle` 🔒
Returns the user's vehicles (read from DB).
```json
{
  "success": true,
  "user": { "id": 6, "email": "t@example.com", "fullName": "Test User", "avatarUrl": null },
  "vehicles": [
    { "id": 6, "vin": "1HGCM82633A004352", "nickname": null, "make": "Honda", "model": "Accord",
      "model_year": 2018, "trim": null, "engine": null, "transmission": null, "body_type": null,
      "current_mileage": 61200, "image_url": null, "role": "owner" }
  ]
}
```
Status: `200`, `401`, `500`.

#### `POST /api/vehicle/import` 🔒
Create vehicles from parsed CSV rows (all-or-nothing database transaction; each vehicle is linked to the user as `owner`). Max 500 rows.

Body:
```json
{ "vehicles": [ { "make": "Honda", "model": "Accord", "model_year": "2018", "current_mileage": "61,200", "vin": "1HGCM82633A004352" } ] }
```
Response `201`: `{ "success": true, "message": "1 vehicles imported successfully.", "imported": 1 }`
Errors: `400` (empty list, >500 rows, missing make/model, bad year/mileage, duplicate VINs inside the file), `401`, `409` (`"One or more VINs already exist in the database."`), `500`.

#### `GET /api/vehicle/:id/value` 🔒
Estimated value for one of the user's vehicles. Uses the stored `estimated_value`; if empty, fetches an average from Auto.dev (needs `AUTODEV_API_KEY`) and caches it in the database.
```json
{ "success": true, "value": 18500, "low": 17020, "high": 19980, "updated": "2026-11-11", "source": "Database" }
```
Status: `200`, `401`, `404` (vehicle not yours / no valuation data), `500` (e.g., API key missing).

### Maintenance

#### `GET /api/maintenance` 🔒
Returns the user's vehicles, open schedule items, and service history.
```json
{
  "success": true,
  "user": { "id": 6, "email": "t@example.com", "fullName": "Test User", "avatarUrl": null },
  "vehicles": [ { "id": 6, "make": "Honda", "model": "Accord", "model_year": 2018, "current_mileage": 61200 } ],
  "maintenance": [
    { "id": 10, "vehicle_id": 6, "maintenance_type_id": 1, "due_mileage": 65000,
      "due_date": "2026-12-01", "status": "good", "notes": "synthetic", "maintenance_name": "Oil Change" }
  ],
  "history": []
}
```
Status: `200`, `401`, `500`.

#### `POST /api/maintenance/:vehicleId` 🔒
Add a scheduled item. Body:
```json
{ "maintenanceType": "Oil Change", "dueMileage": 65000, "dueDate": "2026-12-01", "notes": "synthetic" }
```
- `maintenanceType` required (string ≤ 100). If it is `"Other"`, `customMaintenanceType` is required and becomes a new maintenance type.
- `dueMileage` optional non-negative integer; `dueDate` optional real `YYYY-MM-DD` date; `notes` optional ≤ 255 chars.

Response `201`:
```json
{ "success": true, "maintenance": { "id": 10, "vehicle_id": 6, "maintenance_type_id": 1,
  "maintenance_name": "Oil Change", "due_mileage": 65000, "due_date": "2026-12-01", "status": "good", "notes": "synthetic" } }
```
Errors: `400` (invalid ID/field), `401`, `403` (not your vehicle), `500`.

#### `PATCH /api/maintenance/:id` 🔒
Update a scheduled item. Body may contain any of `status` (`good|soon|overdue|completed`), `dueMileage`, `dueDate`, `notes` (use `null` to clear). Setting `status` to `completed` also inserts a row in `maintenance_history` (today's date, vehicle's current mileage) in the same transaction.

Response `200`: `{ "success": true, "maintenance": { ...updated item... } }`
Errors: `400` (invalid ID/field, or no fields supplied), `401`, `404` (not found or not yours), `500`.

#### `DELETE /api/maintenance/:id` 🔒
Delete a scheduled item. Response `200`: `{ "success": true, "message": "Maintenance item deleted." }`
Errors: `400`, `401`, `404`, `500`.

### Dashboard & Guide

#### `GET /api/dashboard` 🔒
Returns the user's first vehicle plus `nextService`, `maintenanceThisYear` (`services_completed`, `total_cost_cents`), `vehicleStatus`, `upcomingMaintenance` (≤5) and `history` (≤5). If the user has no vehicle, `vehicle` is `null` and the lists are empty. Status: `200`, `401`, `500`.

#### `GET /api/maintenance-guide` 🔒
Returns `{ "success": true, "user": {...}, "guides": [ { "id", "maintenance_type_id", "category", "title", "summary", "body_markdown", "risks_if_skipped", "updated_at" } ] }`. Status: `200`, `401`, `500`.

### Reminders & Vehicle Photos

The current source also implements these authenticated routes:

- `GET /api/reminders` — list the signed-in user's reminders.
- `POST /api/reminders` — create a custom reminder.
- `PATCH /api/reminders/:id` — update a reminder.
- `DELETE /api/reminders/:id` — delete a reminder.
- `GET /api/vehicle-photos` and `POST /api/vehicle-photos` — list and upload vehicle photos (multipart upload).

Vehicle photo uploads are stored locally under `server/uploads/vehicle-photos/` by the current implementation.

### Utility

#### `GET /api/test-db`
Runs `SELECT 1` to confirm database connectivity. `200` on success, `500` if the database is unreachable.

🔒 = requires a logged-in session.

### Testing with curl

```bash
# register, log in (saves cookie), then call a protected endpoint
curl -X POST localhost:3000/api/auth/register -H "Content-Type: application/json" \
  -d '{"fullName":"Test User","email":"t@example.com","password":"password123"}'
curl -c cookies.txt -X POST localhost:3000/api/auth/login -H "Content-Type: application/json" \
  -d '{"email":"t@example.com","password":"password123"}'
curl -b cookies.txt localhost:3000/api/vehicle
# error example: no cookie -> 401
curl -i localhost:3000/api/maintenance
```

---

## 5. Project Structure

```
server/
  server.js              Express app, sessions, page protection, static files
  db.js                  MySQL connection pool (settings from .env)
  middleware/auth.js     requireLogin / requirePageLogin
  routes/                auth, dashboard, maintenance, maintenance-guide, vehicle,
                         reminders, vehicle photos, vehicle registration
  uploads/               created at runtime for uploaded vehicle photos
client/
  components/            shared navbar + footer
  css/styles.css
  js/                    app.js (shared), reminders.js, auth/*, pages/*
web/                     protected pages (dashboard, maintenance, vehicle, reminders, guide)
forms/                   login, register, logout, profile
sql/                     various old sql scripts for database updates  
setup.sql                fresh-install schema, views, and sample data
sample-vehicles.csv      example file for the CSV import
.env.example             environment variable template
```

---

## 6. Known Limitations

- The Reminders page uses the reminders API and database-backed custom reminders; browser `localStorage` is also used for selected-vehicle state and migration of older local reminder data.
- There is no UI yet for logging a past service directly into `maintenance_history` or for editing a vehicle's mileage.
- Estimated value requires an Auto.dev API key.
- Sessions use the default in-memory store, so users are signed out when the server restarts. Use a persistent session store for production or multi-instance deployment.
- Vehicle photos are currently written to the server's local `server/uploads` directory. That storage is not durable on ephemeral or multi-instance cloud deployments; use a persistent object store (such as Google Cloud Storage) before relying on photo uploads in production.
- The included `app.yaml` is a starting point for Google App Engine Standard. Configure database connectivity and environment variables in the deployment environment; do not put secrets in `app.yaml`.

---

## 7. Team Contributions

| Team member | Contributions |
|---|---|
| Sam Vossen | Auth APIs, bcrypt hashing, session middleware, database schema |
| Connor Price | Maintenance API, CSV import, vehicle value card, Vehicle API |
| Giuseppe La Face | Reminders page, Dark Mode Button, Car Photo Carousel, ERD |

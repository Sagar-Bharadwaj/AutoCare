# AutoCare

**Precision in Every Service. Trust in Every Drive.**

AutoCare is a vehicle service centre management and analytics application built with Flask and MySQL. It brings customer and vehicle records, appointments, work orders, parts inventory, invoicing, and service performance reporting into one web interface.

## Project Highlights

- **Role-aware access:** Admin, mechanic, and customer sign-in with session-based authentication.
- **Workshop operations:** Browse and maintain customer, vehicle, appointment, staff, service, work-order, inventory, supplier, and invoice records.
- **Service history:** Review work and service history associated with customer vehicles.
- **Operational analytics:** View revenue, outstanding balances, work-order status, service categories, inventory levels, mechanic performance, and top customers.
- **Database-enforced business rules:** Triggers validate parts availability, record inventory transactions, and prevent invoice overpayments.
- **Relational design:** Foreign keys, constraints, junction tables, and normalized entities preserve data integrity.

## Technology

- Python 3.10+
- Flask 3
- MySQL 8
- MySQL Connector/Python
- HTML, CSS, and JavaScript

## Architecture

The Flask application serves the web interface and JSON endpoints. Route blueprints handle authentication, dashboard pages, analytics, and operational data. A shared database service manages MySQL connections and queries. MySQL stores the application data and provides views, procedures, triggers, and indexes for reporting and database operations.

## Database Design

The schema covers users, customers, vehicles, staff, services, appointments, work orders, spare parts, suppliers, purchase orders, invoices, and payments. Junction tables model services and parts used on work orders, as well as items in purchase orders.

Database scripts are in [`database/`](database/):

| Script | Purpose |
|---|---|
| [`schema.sql`](database/schema.sql) | Creates the database and application tables |
| [`seed.sql`](database/seed.sql) | Loads demonstration records and accounts |
| [`views.sql`](database/views.sql) | Defines reporting and operational views |
| [`procedures.sql`](database/procedures.sql) | Defines stored procedures |
| [`triggers.sql`](database/triggers.sql) | Enforces inventory and payment rules |
| [`indexes.sql`](database/indexes.sql) | Adds indexes for common lookups |
| [`queries.sql`](database/queries.sql) | Example SQL queries |
| [`transactions.sql`](database/transactions.sql) | Example transaction workflows |

> **Caution:** `schema.sql` drops and recreates the project tables. Use it only for a fresh setup or after backing up any data you need.

## Run Locally

1. Install Python 3.10+ and MySQL 8, then create and activate a virtual environment:

   ```powershell
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   ```

   On macOS or Linux, activate it with `source .venv/bin/activate`.

2. Install the Python dependencies:

   ```bash
   python -m pip install -r requirements.txt
   ```

3. In MySQL Workbench, connect to your MySQL server and run the scripts in this order:

   ```text
   schema.sql → seed.sql → views.sql → procedures.sql → triggers.sql → indexes.sql
   ```

   The scripts can be run with a MySQL administrator account. For local application access, create a separate MySQL user with the required data permissions:

   ```sql
   CREATE USER IF NOT EXISTS 'autocare_app'@'localhost'
     IDENTIFIED BY 'ChooseAUniquePassword';
   GRANT SELECT, INSERT, UPDATE, DELETE ON autocare_db.* TO 'autocare_app'@'localhost';
   FLUSH PRIVILEGES;
   ```

4. Copy `.env.example` to `.env` (`Copy-Item .env.example .env` in PowerShell, or `cp .env.example .env` on macOS/Linux). Set the MySQL connection values to match your local setup and replace `FLASK_SECRET_KEY` with a unique value. Keep `.env` private; it is excluded from Git.

5. Start the application from the project root:

   ```bash
   python app.py
   ```

   Open [http://127.0.0.1:5000](http://127.0.0.1:5000).

## Demonstration Accounts

The seed data includes accounts for trying the different roles:

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `Admin@123` |
| Mechanic | `mechanic1` | `Mechanic@123` |
| Customer | `customer1` | `Customer@123` |

These are public demonstration credentials for local use only. Do not reuse them for a deployed application.

## Tests

Run the automated authentication and session tests from the project root:

```bash
python -m unittest discover -s tests -v
```

The tests mock database lookups and do not require a running MySQL server.

## Repository Layout

```text
AutoCare/
├── database/     MySQL schema, seed data, and database features
├── docs/         Database design, ER diagram, normalization, and SQL notes
├── routes/       Flask route blueprints
├── services/     Shared database access
├── static/       CSS and JavaScript
├── templates/    HTML templates
├── tests/        Automated application tests
├── app.py        Flask application entry point
└── config.py     Environment-based configuration
```

## Documentation

- [Database design](docs/DATABASE_DESIGN.md)
- [ER diagram](docs/ER_DIAGRAM.md)
- [Normalization](docs/NORMALIZATION.md)
- [SQL concepts](docs/SQL_CONCEPTS.md)

## Deployment Note

This repository is configured for local development and project demonstration. `app.py` runs Flask's development server with debug enabled; do not expose that server to the public internet. A production deployment needs a production WSGI server, debug disabled, deployment-specific secrets and database credentials, and an appropriate security review.

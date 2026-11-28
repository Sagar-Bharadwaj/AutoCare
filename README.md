# AutoCare — Vehicle Service Centre Management & Analytics

**Tagline:** Precision in Every Service. Trust in Every Drive.

AutoCare is a MySQL 8 and Flask DBMS project for customer, vehicle, appointment, work-order, inventory, invoice and analytics management.

## Features

- Role-based Admin, Mechanic and Customer sessions
- Customer, vehicle, appointment, staff, service, work-order, inventory, supplier and invoice management
- Customer service history
- Revenue, category, work-order, inventory and mechanic analytics
- Normalized 3NF schema, views, procedures, triggers, transactions and indexes

## Requirements

- Windows 10/11
- Python 3.10 or newer
- MySQL 8.0
- MySQL Workbench

## MySQL Workbench Setup

1. Open MySQL Workbench and connect to your local MySQL server.
2. Copy and execute `database/schema.sql`.
3. Copy and execute `database/seed.sql`.
4. Copy and execute `database/views.sql`.
5. Copy and execute `database/procedures.sql`.
6. Copy and execute `database/triggers.sql`.
7. Copy and execute `database/indexes.sql`.
8. Optionally execute `database/queries.sql` and `database/transactions.sql`.

Create an application login as the MySQL administrator, for example:

```sql
CREATE USER IF NOT EXISTS 'autocare_app'@'localhost' IDENTIFIED BY 'ChooseAStrongPassword';
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE, CREATE ROUTINE, TRIGGER ON autocare_db.* TO 'autocare_app'@'localhost';
FLUSH PRIVILEGES;
```

## Windows Run Instructions

```powershell
cd C:\Users\sagar\Desktop\AutoCare
py -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
Copy-Item .env.example .env
python app.py
```

Edit `.env` with the MySQL application credentials, then open `http://127.0.0.1:5000`.

## Demonstration Accounts

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `Admin@123` |
| Mechanic | `mechanic1` | `Mechanic@123` |
| Customer | `customer1` | `Customer@123` |

These accounts are local demonstration credentials only.

## Database Testing

In Workbench, run the scripts in setup order. Confirm row counts, then execute `queries.sql`. Inspect a view with `SELECT * FROM vw_invoice_balances;`. Test a trigger by inserting a parts-used quantity above available stock and confirming MySQL returns an error.

## Analytics

The dashboard reads live MySQL values. Invoiced revenue comes from `INVOICES`, while payments received comes from `PAYMENTS`. Outstanding values come from the invoice-balance view. The distinction prevents misleading “cash received” calculations.

## Documentation

- `docs/ER_DIAGRAM.md`
- `docs/DATABASE_DESIGN.md`
- `docs/NORMALIZATION.md`
- `docs/SQL_CONCEPTS.md`

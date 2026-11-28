# ER Diagram

Use MySQL Workbench **Database > Reverse Engineer** after importing `database/schema.sql`, or create this logical diagram manually.

```text
CUSTOMERS 1 ---- * VEHICLES 1 ---- * APPOINTMENTS
    1                        1
    |                        |
    *                        *
APPOINTMENTS 1 ---- 0..1 WORK_ORDERS

STAFF 1 ---- * WORK_ORDERS

WORK_ORDERS * ---- * SERVICES
(junction: WORK_ORDER_SERVICES)

WORK_ORDERS * ---- * SPARE_PARTS
(junction: PARTS_USED)

SUPPLIERS 1 ---- * PURCHASE_ORDERS 1 ---- * PURCHASE_ORDER_ITEMS * ---- 1 SPARE_PARTS

WORK_ORDERS 1 ---- 0..1 INVOICES 1 ---- * PAYMENTS

SPARE_PARTS 1 ---- * INVENTORY_TRANSACTIONS
USERS 1 ---- 0..1 CUSTOMERS
USERS 1 ---- 0..1 STAFF
```

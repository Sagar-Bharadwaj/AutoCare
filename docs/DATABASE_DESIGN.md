# Database Design

## Entities

The project uses `CUSTOMERS`, `VEHICLES`, `STAFF`, `SERVICES`, `APPOINTMENTS`, `WORK_ORDERS`, `WORK_ORDER_SERVICES`, `SPARE_PARTS`, `SUPPLIERS`, `PURCHASE_ORDERS`, `PURCHASE_ORDER_ITEMS`, `PARTS_USED`, `INVENTORY_TRANSACTIONS`, `INVOICES`, and `PAYMENTS`. `USERS` and `SERVICE_CATEGORIES` are supporting tables.

## Relationships

- A customer owns zero or more vehicles.
- A vehicle belongs to exactly one customer.
- A vehicle can have many appointments and work orders.
- An appointment can produce at most one work order.
- A mechanic can be assigned many work orders.
- A work order contains many services and consumes many spare parts.
- A supplier can supply parts through many purchase orders.
- A work order has at most one invoice.
- An invoice can receive many payments.

## Keys and Constraints

Primary keys use auto-increment integer identifiers. Junction tables use composite primary keys. Foreign keys enforce referential integrity with `CASCADE`, `RESTRICT`, or `SET NULL` based on the relationship. Monetary values use `DECIMAL(12,2)`, timestamps use `DATETIME`, and dates use `DATE`.

## Inventory Mechanism

Parts consumption is authoritative in the database triggers: the `BEFORE INSERT` trigger prevents insufficient stock and the `AFTER INSERT` trigger reduces stock and adds an inventory transaction. Purchase receipt items increase stock and add an inventory transaction only when the purchase order status is `received`.

# Normalization

## Unnormalized form

An initial service record can contain repeating values such as several service names and several spare parts. This creates repeated groups and makes updates difficult.

## 1NF

The repeating groups become separate `WORK_ORDER_SERVICES` and `PARTS_USED` rows. Each cell contains a single value.

## 2NF

Junction tables include only attributes that depend on the complete work-order/service or work-order/part key. For example, `unit_price` belongs to a particular work-order/service combination rather than only to the service catalogue.

## 3NF

Customer names are stored in `CUSTOMERS`, vehicle registration details in `VEHICLES`, and supplier details in `SUPPLIERS`. The service and part catalogue prices are kept separately, while historical prices are copied into work-order junction rows. There are no transitive dependencies such as storing a customer name on every work-order row.

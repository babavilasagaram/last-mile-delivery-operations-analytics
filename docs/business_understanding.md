# Sprint 1: Business and data understanding

## Business context

QuickRoute Logistics operates a last-mile delivery fleet across multiple delivery zones. The Operations team wants to understand delivery demand, customer behavior, delivery performance, and the use of drivers and vehicles. The analyst's role is to translate those business questions into a sound relational model and clear, reproducible SQL analysis.

## ER diagram interpretation

- **customers** identifies each customer, their city, customer type, account start date, preferred time slot, and home delivery zone.
- **orders** records the customer, order date, delivery zone, package weight, service type, priority, and order value.
- **deliveries** connects an order with an assigned driver and vehicle and records assignment date, actual delivery date, status, attempt label, distance, and duration.
- **drivers** stores driver attributes, hire date, employment type, rating, and active flag.
- **vehicles** stores vehicle type, fuel type, payload, depot, service date, and active flag.

The diagram implies one customer can place many orders, while each order belongs to one customer. Each delivery record refers to one order, one driver, and one vehicle; each of those parent records can relate to many delivery records. The provided files also show that an order may have zero or several delivery records. The diagram has no zone table, so zone IDs are descriptive attributes rather than foreign keys.

## Sprint 1.4: Logical investigation plans

At this stage, identify the data and joins before writing SQL.

1. **Customers with multiple orders** — Use `customers.customer_id` and customer identity fields with `orders.order_id` and `orders.customer_id`. Join customers to orders, count orders by customer, and retain customers whose count is greater than one.
2. **Orders requiring more than one delivery record** — Use `orders.order_id` and `deliveries.order_id`, plus `delivery_attempt`, status, assignment date, and delivery ID. Join by order ID and count records per order. Since attempt labels repeat, distinguish record count from the attempt label.
3. **Business versus individual activity** — Use `customers.customer_type` joined to `orders` by customer ID. Compare customer counts, order counts, order value, and ordering frequency by type.
4. **Distance and time by service type** — Use `orders.service_type` joined to `deliveries` by order ID, and compare delivery-record distance and duration by service. Keep in mind orders may have multiple delivery records.
5. **Drivers who handled deliveries and their ratings** — Join `drivers` to `deliveries` by driver ID. Count delivery records and compare their recorded statuses and durations alongside driver ratings.
6. **Vehicle types used for deliveries** — Join `vehicles` to `deliveries` by vehicle ID. Compare vehicle types using delivery-record counts; optionally include outcomes and order weights.
7. **Delivery performance across zones** — Join `orders` to `deliveries` by order ID. Group by `orders.delivery_zone_id` and examine the separate statuses, durations, and record counts.
8. **Heavier packages and longer durations** — Join orders to deliveries by order ID. Compare package-weight bands with delivery-record duration and distance; describe this as an association, not a causal effect.
9. **Outcomes across service types** — Join `orders.service_type` to delivery records by order ID. Compare the four statuses separately rather than collapsing them into success/failure.
10. **Customer order and delivery handling** — Join customers to orders by customer ID, then orders to delivery records by order ID. This gives customer identity/type, order attributes, and recorded delivery handling in one analysis path.

## Grain and modeling caution

The orders table has one row per order. The deliveries table has multiple records for some orders and no record for many others. Joining both tables and summing order value without first aggregating at order grain can multiply values. The Sprint 4 scripts keep demand and order value calculations on `orders`, and label delivery outcomes as delivery-record-level results.

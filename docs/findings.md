# Findings and business interpretation

These findings were calculated from the five supplied CSV files. Monetary totals are in the source's unspecified value units. Delivery outcome percentages below use delivery records as the denominator, not unique orders.

## Data profile and quality

| Table | Rows | Key/reference check |
|---|---:|---|
| customers | 400 | Unique customer IDs |
| orders | 3,000 | Unique order IDs; every customer reference resolves |
| deliveries | 3,500 | Unique delivery IDs; every order, driver, and vehicle reference resolves |
| drivers | 80 | Unique driver IDs |
| vehicles | 50 | Unique vehicle IDs |

No primary-key duplicates or orphan foreign-key references were found. The only blank source field is `deliveries.actual_delivery_date` (919 rows). Every `Delivered` row has an actual date and every `Failed`, `Pending`, and `Rescheduled` row has no actual date, so the schema preserves that date as nullable and records the relationship as a check constraint.

There are 3,500 delivery records across 2,075 distinct orders; 925 of the 3,000 orders have no linked delivery record. Among orders with at least one record, 1,126 have one row, 603 have two, 249 have three, 71 have four, 19 have five, and seven have six. This should be investigated with Operations before interpreting missing rows as undelivered orders.

The `delivery_attempt` field takes labels 1 to 3, but 902 `(order_id, delivery_attempt)` pairs repeat (2,221 rows in those repeated groups). Some orders have as many as six delivery rows. As a result, the SQL reports record counts and status distributions rather than treating the label as a unique attempt sequence.

## Sprint 3: Basic exploration

- 400 customers, 3,000 orders, 3,500 delivery records.
- 5 service types: Economy, Express, Next Day, Same Day, and Standard.
- 75 of 80 drivers are active; all 50 vehicles are marked active.
- 6 vehicle types: Car, Cargo Bike, Electric Van, Motorbike, Truck, and Van.
- Total order value is **7,522,414.78** source units; average order value is **2,507.47**.
- Average package weight is **25.09 kg**.

## Sprint 4: Objective findings

### 4.1 Delivery demand

- Order volume is spread across 20 zones. `ZONE0005` has the most orders (240); `ZONE0007` has the fewest (79).
- Order volume is balanced across service types, from 582 Same Day orders to 620 Standard orders.
- Orders rise by year in the data: 608 in 2022, 1,163 in 2023, and 1,229 in 2024. This is a descriptive trend in this dataset, not a forecast.
- Priority counts are also close: High 1,035, Normal 993, and Urgent 972.

### 4.2 Customer order behaviour

- All 400 customers appear in the orders data; 397 placed more than one order.
- Individual customers account for 2,050 orders and 5,078,345.15 value units. Business customers account for 950 orders and 2,444,069.63 value units.
- Average order value is 2,477.24 for Individuals and 2,572.70 for Business customers. The difference is modest relative to the volume and should not be treated as a causal customer-type effect.

### 4.3 Delivery performance

| Delivery-record status | Records | Share |
|---|---:|---:|
| Delivered | 2,581 | 73.7% |
| Failed | 295 | 8.4% |
| Pending | 306 | 8.7% |
| Rescheduled | 318 | 9.1% |

Average recorded duration is 47.19 minutes and average distance is 15.83 km. Zone-level Delivered record share ranges from 68.3% in `ZONE0020` to 79.3% in `ZONE0010`. These figures describe rows in the delivery table; multiple records per order and missing delivery records mean they are not an order-level completion rate.

### 4.4 Driver and vehicle performance

- Delivery-record counts by driver employment type are similar: Full-time 1,384; Contract 1,066; Part-time 1,050. Their Delivered record shares are 74.2%, 73.7%, and 73.1%, respectively.
- By vehicle type, Electric Van has a 75.0% Delivered record share and Motorbike 71.5%. The range is small and does not establish that vehicle type caused the outcome difference.
- Cargo Bikes and Trucks have the highest use by record count (717 and 716). All 50 vehicles are marked active in the source data.

### 4.5 Delivery problems

- The 925 orders without delivery records are the clearest coverage gap. Confirm whether the export omits unassigned, cancelled, or otherwise excluded orders.
- The repeated attempt labels mean `delivery_attempt` should not be used alone to deduplicate rows or sequence outcomes. Confirm the source-system definition or provide a unique attempt identifier and event timestamp.
- Duration averages by package-weight band are tightly grouped (47.0 to 47.5 minutes). The current data does not show a strong descriptive duration difference by these bands.

## Recommendations

1. Reconcile the 925 orders with no delivery record against the operational system and document which order states are expected to have delivery records.
2. Clarify the grain and meaning of `delivery_attempt`; add a unique attempt number per order or a delivery-event timestamp if chronological attempt analysis is required.
3. Review delivery-record status mix and duration by zone with local operations, starting with the lower Delivered-record-share zones, while accounting for sample size and repeated records.
4. Keep order-level KPIs and delivery-record-level KPIs separate in future dashboards. Publish an explicit definition and denominator for any completion rate.

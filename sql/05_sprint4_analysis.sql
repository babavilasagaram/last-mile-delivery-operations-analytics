-- Sprint 4: Objective-based analysis
-- Delivery outcomes below are at delivery-record grain. A delivery record is not
-- necessarily an order's final outcome, and multiple records exist per order.

-- 4.1 Understand delivery demand
-- A. Order volume and value by delivery zone
SELECT delivery_zone_id, count(*) AS orders,
       round(sum(total_value), 2) AS order_value,
       round(avg(total_value), 2) AS average_order_value
FROM orders
GROUP BY delivery_zone_id
ORDER BY orders DESC, delivery_zone_id;

-- B. Order demand and value by service type
SELECT service_type, count(*) AS orders,
       round(sum(total_value), 2) AS order_value,
       round(avg(total_value), 2) AS average_order_value
FROM orders
GROUP BY service_type
ORDER BY orders DESC, service_type;

-- C. Demand by priority
SELECT priority, count(*) AS orders,
       round(sum(total_value), 2) AS order_value
FROM orders
GROUP BY priority
ORDER BY orders DESC, priority;

-- D. Monthly demand and order value
SELECT date_trunc('month', order_date)::date AS order_month,
       count(*) AS orders, round(sum(total_value), 2) AS order_value
FROM orders
GROUP BY 1
ORDER BY 1;

-- E. Package and order value profile by service type
SELECT service_type, count(*) AS orders,
       round(avg(package_weight_kg), 2) AS average_weight_kg,
       round(avg(total_value), 2) AS average_order_value
FROM orders
GROUP BY service_type
ORDER BY service_type;

-- 4.2 Understand customer order behaviour
-- A. Customer order frequency and value, retaining customers with no orders
WITH customer_orders AS (
    SELECT customer_id, count(*) AS order_count,
           sum(total_value) AS total_order_value,
           avg(total_value) AS average_order_value,
           min(order_date) AS first_order_date,
           max(order_date) AS last_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT c.customer_id, c.customer_name, c.customer_type, c.delivery_zone_id,
       coalesce(co.order_count, 0) AS order_count,
       round(coalesce(co.total_order_value, 0), 2) AS total_order_value,
       round(co.average_order_value, 2) AS average_order_value,
       co.first_order_date, co.last_order_date
FROM customers c
LEFT JOIN customer_orders co USING (customer_id)
ORDER BY order_count DESC, total_order_value DESC, c.customer_id;

-- B. Compare business and individual customer activity
SELECT c.customer_type, count(DISTINCT c.customer_id) AS customers,
       count(o.order_id) AS orders,
       round(sum(o.total_value), 2) AS order_value,
       round(avg(o.total_value), 2) AS average_order_value,
       round(count(o.order_id)::numeric / nullif(count(DISTINCT c.customer_id), 0), 2)
           AS orders_per_customer
FROM customers c
LEFT JOIN orders o USING (customer_id)
GROUP BY c.customer_type
ORDER BY c.customer_type;

-- C. Customer ordering patterns over time and zone
SELECT c.customer_type, o.delivery_zone_id,
       date_trunc('year', o.order_date)::date AS order_year,
       count(*) AS orders, round(sum(o.total_value), 2) AS order_value
FROM orders o
JOIN customers c USING (customer_id)
GROUP BY c.customer_type, o.delivery_zone_id, date_trunc('year', o.order_date)
ORDER BY order_year, c.customer_type, o.delivery_zone_id;

-- 4.3 Evaluate delivery performance (attempt/record grain)
-- A. Status mix and duration by order zone
SELECT o.delivery_zone_id, d.status, count(*) AS delivery_records,
       round(avg(d.delivery_duration_min), 2) AS average_duration_min,
       round(avg(d.distance_km), 2) AS average_distance_km
FROM deliveries d
JOIN orders o USING (order_id)
GROUP BY o.delivery_zone_id, d.status
ORDER BY o.delivery_zone_id, d.status;

-- B. Monthly delivery-record activity and status mix
SELECT date_trunc('month', d.assigned_date)::date AS assigned_month,
       count(*) AS delivery_records,
       count(*) FILTER (WHERE d.status = 'Delivered') AS delivered_records,
       count(*) FILTER (WHERE d.status = 'Failed') AS failed_records,
       count(*) FILTER (WHERE d.status = 'Pending') AS pending_records,
       count(*) FILTER (WHERE d.status = 'Rescheduled') AS rescheduled_records,
       round(avg(d.delivery_duration_min), 2) AS average_duration_min
FROM deliveries d
GROUP BY 1
ORDER BY 1;

-- C. Delivery-record outcomes by service type
SELECT o.service_type, d.status, count(*) AS delivery_records,
       round(avg(d.delivery_duration_min), 2) AS average_duration_min
FROM deliveries d
JOIN orders o USING (order_id)
GROUP BY o.service_type, d.status
ORDER BY o.service_type, d.status;

-- D. Distribution of delivery-record counts per order, including zero-record orders
WITH per_order AS (
    SELECT o.order_id, count(d.delivery_id) AS delivery_record_count
    FROM orders o
    LEFT JOIN deliveries d USING (order_id)
    GROUP BY o.order_id
)
SELECT delivery_record_count, count(*) AS orders
FROM per_order
GROUP BY delivery_record_count
ORDER BY delivery_record_count;

-- 4.4 Understand driver and vehicle performance
-- A. Driver workload, observed outcome mix, and recorded driver rating
SELECT r.driver_id, r.driver_name, r.employment_type, r.is_active,
       r.rating, count(d.delivery_id) AS delivery_records,
       count(d.delivery_id) FILTER (WHERE d.status = 'Delivered') AS delivered_records,
       round(avg(d.delivery_duration_min), 2) AS average_duration_min
FROM drivers r
LEFT JOIN deliveries d USING (driver_id)
GROUP BY r.driver_id, r.driver_name, r.employment_type, r.is_active, r.rating
ORDER BY delivery_records DESC, r.driver_id;

-- B. Driver outcome mix by employment type
SELECT r.employment_type, d.status, count(*) AS delivery_records,
       round(avg(d.delivery_duration_min), 2) AS average_duration_min
FROM drivers r
JOIN deliveries d USING (driver_id)
GROUP BY r.employment_type, d.status
ORDER BY r.employment_type, d.status;

-- C. Vehicle usage and outcomes by type and fuel
SELECT v.vehicle_type, v.fuel_type, count(d.delivery_id) AS delivery_records,
       count(d.delivery_id) FILTER (WHERE d.status = 'Delivered') AS delivered_records,
       round(avg(d.delivery_duration_min), 2) AS average_duration_min,
       round(avg(d.distance_km), 2) AS average_distance_km
FROM vehicles v
LEFT JOIN deliveries d USING (vehicle_id)
GROUP BY v.vehicle_type, v.fuel_type
ORDER BY delivery_records DESC, v.vehicle_type, v.fuel_type;

-- D. Vehicle capacity fit: compare package weight to assigned vehicle capacity
SELECT v.vehicle_type,
       count(*) AS delivery_records,
       count(*) FILTER (WHERE o.package_weight_kg <= v.max_payload_kg) AS within_payload,
       count(*) FILTER (WHERE o.package_weight_kg > v.max_payload_kg) AS over_payload,
       round(avg(o.package_weight_kg), 2) AS average_package_weight_kg
FROM deliveries d
JOIN orders o USING (order_id)
JOIN vehicles v USING (vehicle_id)
GROUP BY v.vehicle_type
ORDER BY v.vehicle_type;

-- 4.5 Identify delivery problems
-- A. Orders with no delivery record versus multiple records
WITH per_order AS (
    SELECT o.order_id, count(d.delivery_id) AS delivery_record_count,
           count(d.delivery_id) FILTER (WHERE d.delivery_attempt > 1) AS records_labeled_attempt_gt_1,
           count(d.delivery_id) FILTER (WHERE d.status = 'Failed') AS failed_records,
           count(d.delivery_id) FILTER (WHERE d.status = 'Rescheduled') AS rescheduled_records,
           count(d.delivery_id) FILTER (WHERE d.status = 'Pending') AS pending_records
    FROM orders o
    LEFT JOIN deliveries d USING (order_id)
    GROUP BY o.order_id
)
SELECT count(*) AS total_orders,
       count(*) FILTER (WHERE delivery_record_count = 0) AS orders_without_delivery_records,
       count(*) FILTER (WHERE delivery_record_count > 1) AS orders_with_multiple_delivery_records,
       count(*) FILTER (WHERE failed_records > 0) AS orders_with_failed_records,
       count(*) FILTER (WHERE rescheduled_records > 0) AS orders_with_rescheduled_records,
       count(*) FILTER (WHERE pending_records > 0) AS orders_with_pending_records,
       count(*) FILTER (WHERE records_labeled_attempt_gt_1 > 0)
           AS orders_with_record_labeled_attempt_gt_1
FROM per_order;

-- B. Problems by delivery zone
SELECT o.delivery_zone_id, count(*) AS delivery_records,
       count(*) FILTER (WHERE d.status = 'Failed') AS failed_records,
       count(*) FILTER (WHERE d.status = 'Rescheduled') AS rescheduled_records,
       count(*) FILTER (WHERE d.status = 'Pending') AS pending_records,
       round(100.0 * count(*) FILTER (WHERE d.status IN ('Failed', 'Rescheduled', 'Pending'))
             / nullif(count(*), 0), 1) AS non_delivered_status_share_pct
FROM deliveries d
JOIN orders o USING (order_id)
GROUP BY o.delivery_zone_id
ORDER BY non_delivered_status_share_pct DESC, delivery_records DESC;

-- C. Attempt label and outcome distribution; inspect the pair-duplicate QA query too
SELECT delivery_attempt, status, count(*) AS delivery_records
FROM deliveries
GROUP BY delivery_attempt, status
ORDER BY delivery_attempt, status;

-- D. Package weight bands versus duration and outcome (association, not causation)
WITH weighted AS (
    SELECT CASE
        WHEN o.package_weight_kg < 10 THEN 'Under 10 kg'
        WHEN o.package_weight_kg < 25 THEN '10 to under 25 kg'
        WHEN o.package_weight_kg < 40 THEN '25 to under 40 kg'
        ELSE '40 kg or more'
    END AS weight_band,
    d.*
    FROM deliveries d
    JOIN orders o USING (order_id)
)
SELECT weight_band, count(*) AS delivery_records,
       round(avg(delivery_duration_min), 2) AS average_duration_min,
       round(avg(distance_km), 2) AS average_distance_km,
       round(100.0 * count(*) FILTER (WHERE status = 'Delivered') / count(*), 1)
           AS delivered_record_share_pct
FROM weighted
GROUP BY weight_band
ORDER BY CASE weight_band
    WHEN 'Under 10 kg' THEN 1 WHEN '10 to under 25 kg' THEN 2
    WHEN '25 to under 40 kg' THEN 3 ELSE 4 END;

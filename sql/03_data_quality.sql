-- Expected source row counts, duplicate primary keys, and orphan references.
WITH counts AS (
    SELECT 'customers' AS table_name, 400 AS expected_rows, count(*) AS actual_rows FROM customers
    UNION ALL SELECT 'orders', 3000, count(*) FROM orders
    UNION ALL SELECT 'deliveries', 3500, count(*) FROM deliveries
    UNION ALL SELECT 'drivers', 80, count(*) FROM drivers
    UNION ALL SELECT 'vehicles', 50, count(*) FROM vehicles
)
SELECT table_name, expected_rows, actual_rows,
       actual_rows = expected_rows AS matches_expected
FROM counts
ORDER BY table_name;

SELECT 'orders without a delivery record' AS check_name, count(*) AS issue_count
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id)
UNION ALL
SELECT 'delivery records whose order is absent', count(*)
FROM deliveries d LEFT JOIN orders o USING (order_id) WHERE o.order_id IS NULL
UNION ALL
SELECT 'delivery records whose driver is absent', count(*)
FROM deliveries d LEFT JOIN drivers r USING (driver_id) WHERE r.driver_id IS NULL
UNION ALL
SELECT 'delivery records whose vehicle is absent', count(*)
FROM deliveries d LEFT JOIN vehicles v USING (vehicle_id) WHERE v.vehicle_id IS NULL
ORDER BY check_name;

-- The delivery table has attempt numbers as well as multiple records per order.
-- Review repeated (order_id, delivery_attempt) pairs before treating the field
-- as a unique chronological attempt sequence.
SELECT order_id, delivery_attempt, count(*) AS records_for_pair
FROM deliveries
GROUP BY order_id, delivery_attempt
HAVING count(*) > 1
ORDER BY records_for_pair DESC, order_id, delivery_attempt;

SELECT status,
       count(*) AS delivery_records,
       count(*) FILTER (WHERE actual_delivery_date IS NULL) AS no_actual_date,
       count(*) FILTER (WHERE actual_delivery_date IS NOT NULL) AS has_actual_date
FROM deliveries
GROUP BY status
ORDER BY status;

SELECT count(*) AS orders_with_at_least_one_delivery_record,
       (SELECT count(*) FROM orders o
        WHERE NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id))
           AS orders_without_delivery_records
FROM orders o
WHERE EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id);

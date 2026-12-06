-- Sprint 3: Basic analysis and data exploration

-- 1. Total customers
SELECT count(*) AS total_customers FROM customers;

-- 2. Total orders
SELECT count(*) AS total_orders FROM orders;

-- 3. Total delivery records (these are attempt/assignment records, not unique orders)
SELECT count(*) AS total_delivery_records FROM deliveries;

-- 4. Service types
SELECT DISTINCT service_type FROM orders ORDER BY service_type;

-- 5. Currently active drivers
SELECT count(*) AS active_drivers FROM drivers WHERE is_active;

-- 6. Vehicle types
SELECT DISTINCT vehicle_type FROM vehicles ORDER BY vehicle_type;

-- 7. Total order value (source data does not specify a currency)
SELECT round(sum(total_value), 2) AS total_order_value FROM orders;

-- 8. Average package weight
SELECT round(avg(package_weight_kg), 2) AS average_package_weight_kg FROM orders;

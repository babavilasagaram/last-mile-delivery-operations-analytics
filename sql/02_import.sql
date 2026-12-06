-- Run from the project root after creating the schema:
--   psql -d last_mile_delivery -f sql/02_import.sql
-- These commands load the supplied CSVs once into empty tables.

\copy customers (customer_id, customer_name, city, delivery_zone_id, preferred_time_slot, customer_type, account_since) FROM 'data/customers.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy drivers (driver_id, driver_name, hire_date, rating, employment_type, is_active) FROM 'data/drivers.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy vehicles (vehicle_id, vehicle_type, fuel_type, max_payload_kg, depot, last_service_date, is_active) FROM 'data/vehicles.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy orders (order_id, customer_id, order_date, delivery_zone_id, package_weight_kg, service_type, priority, total_value) FROM 'data/orders.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy deliveries (delivery_id, order_id, driver_id, vehicle_id, assigned_date, actual_delivery_date, status, delivery_attempt, distance_km, delivery_duration_min) FROM 'data/deliveries.csv' WITH (FORMAT csv, HEADER true, NULL '')

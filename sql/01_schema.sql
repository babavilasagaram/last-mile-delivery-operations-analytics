-- Last-Mile Delivery Operations Analytics
-- PostgreSQL schema based on the supplied ER diagram.

CREATE TABLE customers (
    customer_id         varchar(20) PRIMARY KEY,
    customer_name       varchar(100) NOT NULL,
    city                varchar(50) NOT NULL,
    delivery_zone_id    varchar(10) NOT NULL,
    preferred_time_slot varchar(30) NOT NULL,
    customer_type       varchar(20) NOT NULL
        CHECK (customer_type IN ('Business', 'Individual')),
    account_since       date NOT NULL
);

CREATE TABLE drivers (
    driver_id       varchar(10) PRIMARY KEY,
    driver_name     varchar(100) NOT NULL,
    hire_date       date NOT NULL,
    rating          numeric(3,2) NOT NULL CHECK (rating BETWEEN 0 AND 5),
    employment_type varchar(20) NOT NULL,
    is_active       boolean NOT NULL
);

CREATE TABLE vehicles (
    vehicle_id       varchar(10) PRIMARY KEY,
    vehicle_type     varchar(20) NOT NULL,
    fuel_type        varchar(20) NOT NULL,
    max_payload_kg   numeric(7,2) NOT NULL CHECK (max_payload_kg > 0),
    depot            varchar(10) NOT NULL,
    last_service_date date NOT NULL,
    is_active        boolean NOT NULL
);

CREATE TABLE orders (
    order_id          varchar(20) PRIMARY KEY,
    customer_id       varchar(20) NOT NULL REFERENCES customers(customer_id),
    order_date        date NOT NULL,
    delivery_zone_id  varchar(10) NOT NULL,
    package_weight_kg numeric(5,2) NOT NULL CHECK (package_weight_kg > 0),
    service_type      varchar(20) NOT NULL,
    priority          varchar(10) NOT NULL,
    total_value       numeric(10,2) NOT NULL CHECK (total_value >= 0)
);

CREATE TABLE deliveries (
    delivery_id          varchar(20) PRIMARY KEY,
    order_id             varchar(20) NOT NULL REFERENCES orders(order_id),
    driver_id            varchar(10) NOT NULL REFERENCES drivers(driver_id),
    vehicle_id           varchar(10) NOT NULL REFERENCES vehicles(vehicle_id),
    assigned_date        date NOT NULL,
    actual_delivery_date date,
    status               varchar(20) NOT NULL
        CHECK (status IN ('Delivered', 'Failed', 'Pending', 'Rescheduled')),
    delivery_attempt     smallint NOT NULL CHECK (delivery_attempt > 0),
    distance_km          numeric(6,2) NOT NULL CHECK (distance_km >= 0),
    delivery_duration_min integer NOT NULL CHECK (delivery_duration_min >= 0),
    CHECK ((status = 'Delivered' AND actual_delivery_date IS NOT NULL)
        OR (status <> 'Delivered' AND actual_delivery_date IS NULL))
);

-- Foreign-key and common grouping indexes for the analysis queries.
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_orders_zone ON orders(delivery_zone_id);
CREATE INDEX idx_deliveries_order_id ON deliveries(order_id);
CREATE INDEX idx_deliveries_driver_id ON deliveries(driver_id);
CREATE INDEX idx_deliveries_vehicle_id ON deliveries(vehicle_id);
CREATE INDEX idx_deliveries_assigned_date ON deliveries(assigned_date);

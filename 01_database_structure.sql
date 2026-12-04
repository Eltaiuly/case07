DROP TABLE IF EXISTS delivery_issues, customer_feedback, courier_shifts, payments,
    delivery_status_history, deliveries, orders, delivery_prices, delivery_zones,
    vehicles, couriers, customer_addresses, customers CASCADE;

CREATE TABLE customers (
    customer_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name       VARCHAR(60) NOT NULL,
    last_name        VARCHAR(60) NOT NULL,
    phone            VARCHAR(20) NOT NULL UNIQUE,
    email            VARCHAR(120) UNIQUE,
    registered_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customer_addresses (
    address_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id      BIGINT NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    address_label    VARCHAR(40) NOT NULL DEFAULT 'Home',
    city             VARCHAR(80) NOT NULL,
    street           VARCHAR(120) NOT NULL,
    building         VARCHAR(20) NOT NULL,
    apartment        VARCHAR(20),
    latitude         NUMERIC(9,6),
    longitude        NUMERIC(9,6),
    is_default       BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180)
);

CREATE TABLE couriers (
    courier_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name       VARCHAR(60) NOT NULL,
    last_name        VARCHAR(60) NOT NULL,
    phone            VARCHAR(20) NOT NULL UNIQUE,
    hired_at         DATE NOT NULL DEFAULT CURRENT_DATE,
    rating           NUMERIC(2,1) NOT NULL DEFAULT 5.0 CHECK (rating BETWEEN 1 AND 5),
    is_active        BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE vehicles (
    vehicle_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    courier_id       BIGINT REFERENCES couriers(courier_id) ON DELETE SET NULL,
    vehicle_type     VARCHAR(30) NOT NULL CHECK (vehicle_type IN ('Bicycle','Scooter','Car','Van')),
    plate_number     VARCHAR(20) UNIQUE,
    capacity_kg      NUMERIC(7,2) NOT NULL CHECK (capacity_kg > 0),
    is_available     BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE delivery_zones (
    zone_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zone_name        VARCHAR(80) NOT NULL UNIQUE,
    city             VARCHAR(80) NOT NULL,
    center_latitude  NUMERIC(9,6),
    center_longitude NUMERIC(9,6),
    radius_km        NUMERIC(6,2) NOT NULL CHECK (radius_km > 0),
    is_active        BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE delivery_prices (
    price_id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zone_id          BIGINT NOT NULL REFERENCES delivery_zones(zone_id) ON DELETE CASCADE,
    service_type     VARCHAR(30) NOT NULL CHECK (service_type IN ('Standard','Express')),
    base_price       NUMERIC(10,2) NOT NULL CHECK (base_price >= 0),
    price_per_km     NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (price_per_km >= 0),
    effective_from   DATE NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (zone_id, service_type, effective_from)
);

CREATE TABLE orders (
    order_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id       BIGINT NOT NULL REFERENCES customers(customer_id),
    pickup_address_id BIGINT REFERENCES customer_addresses(address_id),
    dropoff_address_id BIGINT NOT NULL REFERENCES customer_addresses(address_id),
    zone_id           BIGINT NOT NULL REFERENCES delivery_zones(zone_id),
    service_type      VARCHAR(30) NOT NULL CHECK (service_type IN ('Standard','Express')),
    package_description VARCHAR(200) NOT NULL,
    weight_kg         NUMERIC(7,2) NOT NULL CHECK (weight_kg > 0),
    distance_km       NUMERIC(7,2) NOT NULL CHECK (distance_km >= 0),
    created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    requested_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status      VARCHAR(20) NOT NULL DEFAULT 'Accepted'
                      CHECK (order_status IN ('Accepted','Assigned','In transit','Delivered','Cancelled'))
);

CREATE TABLE deliveries (
    delivery_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id          BIGINT NOT NULL UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    courier_id        BIGINT REFERENCES couriers(courier_id),
    vehicle_id        BIGINT REFERENCES vehicles(vehicle_id),
    assigned_at       TIMESTAMP,
    picked_up_at      TIMESTAMP,
    delivered_at      TIMESTAMP,
    delivery_status   VARCHAR(20) NOT NULL DEFAULT 'Pending'
                      CHECK (delivery_status IN ('Pending','Assigned','Picked up','In transit','Delivered','Failed')),
    gps_latitude      NUMERIC(9,6),
    gps_longitude     NUMERIC(9,6),
    CHECK (gps_latitude IS NULL OR gps_latitude BETWEEN -90 AND 90),
    CHECK (gps_longitude IS NULL OR gps_longitude BETWEEN -180 AND 180)
);

CREATE TABLE delivery_status_history (
    history_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    delivery_id       BIGINT NOT NULL REFERENCES deliveries(delivery_id) ON DELETE CASCADE,
    status            VARCHAR(20) NOT NULL,
    status_time       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    note              VARCHAR(250)
);

CREATE TABLE payments (
    payment_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id          BIGINT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    amount            NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_method    VARCHAR(20) NOT NULL CHECK (payment_method IN ('Cash','Card','Online')),
    payment_status    VARCHAR(20) NOT NULL DEFAULT 'Pending'
                      CHECK (payment_status IN ('Pending','Paid','Refunded','Failed')),
    paid_at           TIMESTAMP
);

CREATE TABLE courier_shifts (
    shift_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    courier_id        BIGINT NOT NULL REFERENCES couriers(courier_id),
    shift_start       TIMESTAMP NOT NULL,
    shift_end         TIMESTAMP,
    orders_completed  INTEGER NOT NULL DEFAULT 0 CHECK (orders_completed >= 0),
    CHECK (shift_end IS NULL OR shift_end > shift_start)
);

CREATE TABLE customer_feedback (
    feedback_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id          BIGINT NOT NULL UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    customer_id       BIGINT NOT NULL REFERENCES customers(customer_id),
    rating            INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment           VARCHAR(500),
    created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE delivery_issues (
    issue_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    delivery_id       BIGINT NOT NULL REFERENCES deliveries(delivery_id) ON DELETE CASCADE,
    issue_type        VARCHAR(40) NOT NULL,
    description       VARCHAR(500) NOT NULL,
    reported_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_resolved       BOOLEAN NOT NULL DEFAULT FALSE,
    resolved_at       TIMESTAMP
);

CREATE INDEX idx_orders_created_at ON orders(created_at);
CREATE INDEX idx_orders_zone ON orders(zone_id);
CREATE INDEX idx_deliveries_courier ON deliveries(courier_id);
CREATE INDEX idx_deliveries_status ON deliveries(delivery_status);
CREATE INDEX idx_history_delivery_time ON delivery_status_history(delivery_id, status_time);
CREATE INDEX idx_payments_status ON payments(payment_status);

-- Automatically record a row whenever delivery_status changes.
CREATE OR REPLACE FUNCTION log_delivery_status_change()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO delivery_status_history(delivery_id, status, note)
        VALUES (NEW.delivery_id, NEW.delivery_status, 'Delivery created');
    ELSIF OLD.delivery_status IS DISTINCT FROM NEW.delivery_status THEN
        INSERT INTO delivery_status_history(delivery_id, status, note)
        VALUES (NEW.delivery_id, NEW.delivery_status, 'Status updated');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_delivery_status_history
AFTER INSERT OR UPDATE OF delivery_status ON deliveries
FOR EACH ROW EXECUTE FUNCTION log_delivery_status_change();

-- Calculate delivery price using the latest price rule for the selected zone/service.
CREATE OR REPLACE FUNCTION calculate_delivery_price(
    p_zone_id BIGINT,
    p_service_type VARCHAR,
    p_distance_km NUMERIC
)
RETURNS NUMERIC AS $$
DECLARE
    v_base NUMERIC(10,2);
    v_per_km NUMERIC(10,2);
BEGIN
    SELECT base_price, price_per_km
      INTO v_base, v_per_km
      FROM delivery_prices
     WHERE zone_id = p_zone_id
       AND service_type = p_service_type
       AND effective_from <= CURRENT_DATE
     ORDER BY effective_from DESC
     LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No price rule for zone % and service %', p_zone_id, p_service_type;
    END IF;

    RETURN ROUND(v_base + (v_per_km * p_distance_km), 2);
END;
$$ LANGUAGE plpgsql;

SELECT o.order_id, c.first_name || ' ' || c.last_name AS customer,
       z.zone_name, o.service_type, o.package_description, o.order_status,
       d.delivery_status, cr.first_name || ' ' || cr.last_name AS courier
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN delivery_zones z ON z.zone_id = o.zone_id
LEFT JOIN deliveries d ON d.order_id = o.order_id
LEFT JOIN couriers cr ON cr.courier_id = d.courier_id
ORDER BY o.order_id;

-- 2. Accept an order (the order is created with status 'Accepted').
-- Example update:
-- UPDATE orders SET order_status = 'Assigned' WHERE order_id = 7;

-- 3. Assign a courier and vehicle to an order.
-- Example:
-- UPDATE deliveries
-- SET courier_id = 2, vehicle_id = 2, assigned_at = CURRENT_TIMESTAMP,
--     delivery_status = 'Assigned'
-- WHERE order_id = 7;

-- 4. Update delivery status. The trigger writes the status history automatically.
-- UPDATE deliveries
-- SET delivery_status = 'In transit', gps_latitude = 43.250000,
--     gps_longitude = 76.930000
-- WHERE order_id = 7;

-- 5. Calculate a delivery price using the GPS zone / service tariff.
SELECT o.order_id, z.zone_name, o.service_type, o.distance_km,
       calculate_delivery_price(o.zone_id, o.service_type, o.distance_km) AS calculated_price
FROM orders o
JOIN delivery_zones z ON z.zone_id = o.zone_id
ORDER BY o.order_id;

-- 6. Average delivery time in minutes (only completed deliveries).
SELECT ROUND(AVG(EXTRACT(EPOCH FROM (d.delivered_at - d.picked_up_at))/60)::NUMERIC, 1)
       AS average_delivery_minutes
FROM deliveries d
WHERE d.delivery_status = 'Delivered'
  AND d.picked_up_at IS NOT NULL
  AND d.delivered_at IS NOT NULL;

-- 7. Most active couriers by completed delivery count.
SELECT cr.courier_id, cr.first_name || ' ' || cr.last_name AS courier,
       COUNT(d.delivery_id) AS completed_deliveries
FROM couriers cr
LEFT JOIN deliveries d
       ON d.courier_id = cr.courier_id AND d.delivery_status = 'Delivered'
GROUP BY cr.courier_id, cr.first_name, cr.last_name
ORDER BY completed_deliveries DESC, courier;

-- 8. Percentage of delayed deliveries.
-- A delivery is considered delayed when its delivery time is over 60 minutes.
WITH delivery_durations AS (
    SELECT d.delivery_id,
           EXTRACT(EPOCH FROM (d.delivered_at - d.picked_up_at))/60 AS minutes
    FROM deliveries d
    WHERE d.picked_up_at IS NOT NULL AND d.delivered_at IS NOT NULL
)
SELECT COUNT(*) FILTER (WHERE minutes > 60) AS delayed_deliveries,
       COUNT(*) AS completed_deliveries,
       ROUND(100.0 * COUNT(*) FILTER (WHERE minutes > 60) /
             NULLIF(COUNT(*), 0), 2) AS delayed_percentage
FROM delivery_durations;

-- 9. Regional demand: number of orders per delivery zone.
SELECT z.zone_name, COUNT(o.order_id) AS orders_count
FROM delivery_zones z
LEFT JOIN orders o ON o.zone_id = z.zone_id
GROUP BY z.zone_id, z.zone_name
ORDER BY orders_count DESC, z.zone_name;

-- 10. Revenue by zone from successful payments.
SELECT z.zone_name, SUM(p.amount) AS paid_revenue
FROM payments p
JOIN orders o ON o.order_id = p.order_id
JOIN delivery_zones z ON z.zone_id = o.zone_id
WHERE p.payment_status = 'Paid'
GROUP BY z.zone_name
ORDER BY paid_revenue DESC;

-- 11. Customer ratings and average feedback score.
SELECT ROUND(AVG(rating)::NUMERIC, 2) AS average_customer_rating,
       COUNT(*) AS feedback_count
FROM customer_feedback;

-- 12. Delivery status history for each delivery.
SELECT d.delivery_id, h.status, h.status_time, h.note
FROM delivery_status_history h
JOIN deliveries d ON d.delivery_id = h.delivery_id
ORDER BY d.delivery_id, h.status_time;

-- 13. Active unresolved delivery issues.
SELECT i.issue_id, i.issue_type, i.description, d.order_id,
       i.reported_at
FROM delivery_issues i
JOIN deliveries d ON d.delivery_id = i.delivery_id
WHERE i.is_resolved = FALSE
ORDER BY i.reported_at DESC;

-- 14. Courier workload by shift.
SELECT cr.first_name || ' ' || cr.last_name AS courier,
       COUNT(cs.shift_id) AS shifts,
       COALESCE(SUM(cs.orders_completed),0) AS completed_orders
FROM couriers cr
LEFT JOIN courier_shifts cs ON cs.courier_id = cr.courier_id
GROUP BY cr.courier_id, cr.first_name, cr.last_name
ORDER BY completed_orders DESC;

-- 15. Payment status summary.
SELECT payment_status, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM payments
GROUP BY payment_status
ORDER BY payment_status;

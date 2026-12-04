# CASE 07 — Delivery Service Management System

## Slide 1. Project topic
**Delivery Service Management System**  
Urban courier and express delivery logistics.

## Slide 2. Project purpose
Create a database that helps a delivery company manage customers, orders,
couriers, vehicles, delivery zones, payments and delivery progress.

## Slide 3. Main database tables
- customers
- customer_addresses
- couriers
- vehicles
- delivery_zones
- orders
- deliveries
- delivery_status_history
- delivery_prices
- payments
- courier_shifts
- customer_feedback
- delivery_issues

## Slide 4. Business functions
1. Register customers and their addresses.
2. Accept delivery orders.
3. Assign couriers and vehicles.
4. Calculate a price based on zone, service and distance.
5. Update delivery status and save its history.
6. Record payments, feedback and delivery problems.

## Slide 5. Database relationships
A customer can have several addresses and orders.
An order belongs to one customer and one delivery zone.
An order can have one delivery and one or more payment records.
A courier can perform many deliveries and work many shifts.
A delivery can have many status-history records and issue reports.

## Slide 6. SQL features
- CREATE TABLE, PRIMARY KEY and FOREIGN KEY
- INSERT INTO
- SELECT, JOIN and LEFT JOIN
- GROUP BY, ORDER BY and aggregate functions
- CHECK and UNIQUE constraints
- Stored function: calculate_delivery_price
- Trigger: log_delivery_status_change

## Slide 7. Analytical reports
- Average delivery time.
- Most active couriers.
- Delayed delivery percentage.
- Demand by delivery zone.
- Revenue by zone.
- Average customer rating.

## Slide 8. Conclusion
The database supports the main operations of a courier service and provides
reports that help managers monitor delivery speed, courier workload,
regional demand and customer satisfaction.

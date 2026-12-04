INSERT INTO customers (first_name, last_name, phone, email) VALUES
('Ayan','Saparov','+77010000001','ayan@example.com'),
('Dana','Kairatova','+77010000002','dana@example.com'),
('Miras','Omarov','+77010000003','miras@example.com'),
('Aruzhan','Bekova','+77010000004','aruzhan@example.com'),
('Dias','Nurgali','+77010000005','dias@example.com');

INSERT INTO customer_addresses
(customer_id,address_label,city,street,building,apartment,latitude,longitude,is_default) VALUES
(1,'Home','Almaty','Abay Avenue','10','12',43.238900,76.889700,TRUE),
(1,'Work','Almaty','Furmanov Street','55','4',43.245100,76.956000,FALSE),
(2,'Home','Almaty','Tole Bi Street','88','21',43.256700,76.912300,TRUE),
(3,'Home','Almaty','Satpaev Street','25','7',43.227600,76.909400,TRUE),
(4,'Home','Almaty','Dostyk Avenue','120','15',43.232100,76.900000,TRUE),
(5,'Home','Almaty','Zheltoksan Street','30','9',43.250000,76.940000,TRUE);

INSERT INTO couriers (first_name,last_name,phone,hired_at,rating) VALUES
('Nurlan','Akhmetov','+77020000001','2024-03-10',4.8),
('Ali','Serik','+77020000002','2024-06-15',4.6),
('Madina','Askar','+77020000003','2025-01-20',4.9),
('Timur','Bek','+77020000004','2025-04-01',4.3);

INSERT INTO vehicles (courier_id,vehicle_type,plate_number,capacity_kg,is_available) VALUES
(1,'Car','777AAA02',150.00,TRUE),
(2,'Bicycle',NULL,15.00,TRUE),
(3,'Scooter','123BBB02',25.00,TRUE),
(4,'Van','555CCC02',500.00,TRUE);

INSERT INTO delivery_zones (zone_name,city,center_latitude,center_longitude,radius_km) VALUES
('Center','Almaty',43.238900,76.945000,5.00),
('North','Almaty',43.270000,76.930000,8.00),
('South','Almaty',43.190000,76.900000,8.00);

INSERT INTO delivery_prices (zone_id,service_type,base_price,price_per_km,effective_from) VALUES
(1,'Standard',800,120,'2026-01-01'),
(1,'Express',1400,180,'2026-01-01'),
(2,'Standard',1000,130,'2026-01-01'),
(2,'Express',1600,190,'2026-01-01'),
(3,'Standard',950,125,'2026-01-01'),
(3,'Express',1550,185,'2026-01-01');

INSERT INTO orders
(customer_id,pickup_address_id,dropoff_address_id,zone_id,service_type,package_description,weight_kg,distance_km,created_at,requested_at,order_status) VALUES
(1,2,3,1,'Standard','Documents',0.50,3.2,'2026-12-01 09:00','2026-12-01 09:00','Delivered'),
(2,3,1,1,'Express','Small parcel',2.00,4.5,'2026-12-01 10:15','2026-12-01 10:15','Delivered'),
(3,4,5,2,'Standard','Clothes',3.50,6.0,'2026-12-02 11:20','2026-12-02 11:20','Delivered'),
(4,5,6,3,'Express','Electronics',1.20,5.1,'2026-12-02 14:00','2026-12-02 14:00','In transit'),
(5,6,2,1,'Standard','Books',4.00,2.8,'2026-12-03 08:30','2026-12-03 08:30','Assigned'),
(1,2,6,2,'Express','Gift box',1.00,7.2,'2026-12-03 12:45','2026-12-03 12:45','Delivered'),
(2,3,4,3,'Standard','Food package',2.50,4.0,'2026-12-04 09:10','2026-12-04 09:10','Accepted'),
(3,4,1,1,'Standard','Accessories',0.80,3.5,'2026-12-04 10:00','2026-12-04 10:00','Accepted');

INSERT INTO deliveries
(order_id,courier_id,vehicle_id,assigned_at,picked_up_at,delivered_at,delivery_status,gps_latitude,gps_longitude) VALUES
(1,1,1,'2026-12-01 09:10','2026-12-01 09:20','2026-12-01 09:48','Delivered',43.238900,76.945000),
(2,2,2,'2026-12-01 10:20','2026-12-01 10:30','2026-12-01 11:05','Delivered',43.256700,76.912300),
(3,3,3,'2026-12-02 11:30','2026-12-02 11:45','2026-12-02 12:35','Delivered',43.270000,76.930000),
(4,4,4,'2026-12-02 14:10','2026-12-02 14:25',NULL,'In transit',43.190000,76.900000),
(5,1,1,'2026-12-03 08:40',NULL,NULL,'Assigned',43.245100,76.956000),
(6,3,3,'2026-12-03 12:55','2026-12-03 13:10','2026-12-03 14:00','Delivered',43.270000,76.930000);

INSERT INTO payments (order_id,amount,payment_method,payment_status,paid_at) VALUES
(1,1184,'Card','Paid','2026-12-01 09:02'),
(2,2210,'Online','Paid','2026-12-01 10:16'),
(3,1780,'Cash','Paid','2026-12-02 11:21'),
(4,2493.50,'Card','Pending',NULL),
(5,1136,'Online','Paid','2026-12-03 08:31'),
(6,2756,'Card','Paid','2026-12-03 12:46');

INSERT INTO courier_shifts (courier_id,shift_start,shift_end,orders_completed) VALUES
(1,'2026-12-01 08:00','2026-12-01 18:00',2),
(2,'2026-12-01 09:00','2026-12-01 17:00',1),
(3,'2026-12-02 09:00','2026-12-02 18:00',2),
(4,'2026-12-02 10:00','2026-12-02 19:00',0),
(1,'2026-12-03 08:00','2026-12-03 16:00',1);

INSERT INTO customer_feedback (order_id,customer_id,rating,comment,created_at) VALUES
(1,1,5,'Fast and polite delivery','2026-12-01 10:00'),
(2,2,4,'Everything arrived safely','2026-12-01 11:20'),
(3,3,5,'Very good service','2026-12-02 12:50'),
(6,1,5,'Excellent express delivery','2026-12-03 14:10');

INSERT INTO delivery_issues (delivery_id,issue_type,description,reported_at,is_resolved,resolved_at) VALUES
(3,'Address clarification','Courier called customer to confirm entrance','2026-12-02 11:55',TRUE,'2026-12-02 12:05'),
(4,'Traffic delay','Heavy traffic caused a delay','2026-12-02 15:00',FALSE,NULL);

-- Demonstration: automatically calculated price for a new sample route.
-- Example: SELECT calculate_delivery_price(1, 'Standard', 3.2);

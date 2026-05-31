show databases;
CREATE DATABASE vehicle_rental_system;
show databases;
use vehicle_rental_system;
show tables;
use vehicle_rental_system;
CREATE TABLE Customer (
  customer_id    INT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(100) NOT NULL,
  phone          VARCHAR(15)  NOT NULL,
  license_number VARCHAR(20) UNIQUE NOT NULL
);
CREATE TABLE Vehicle (
  vehicle_id           INT AUTO_INCREMENT PRIMARY KEY,
  model                VARCHAR(100) NOT NULL,
  type                 VARCHAR(50),
  rental_price_per_day DECIMAL(10,2) NOT NULL,
  status               ENUM('available','rented','maintenance')
                       DEFAULT 'available'
);
CREATE TABLE Booking (
  booking_id   INT AUTO_INCREMENT PRIMARY KEY,
  customer_id  INT NOT NULL,
  vehicle_id   INT NOT NULL,
  booking_date DATE NOT NULL,
  FOREIGN KEY (customer_id)
    REFERENCES Customer(customer_id),
  FOREIGN KEY (vehicle_id)
    REFERENCES Vehicle(vehicle_id)
);
CREATE TABLE Rental (
  rental_id    INT AUTO_INCREMENT PRIMARY KEY,
  booking_id   INT NOT NULL,
  start_date   DATE NOT NULL,
  end_date     DATE NOT NULL,
  total_amount DECIMAL(10,2),
  FOREIGN KEY (booking_id)
    REFERENCES Booking(booking_id)
);
CREATE TABLE Payment (
  payment_id   INT AUTO_INCREMENT PRIMARY KEY,
  rental_id    INT NOT NULL,
  amount       DECIMAL(10,2) NOT NULL,
  payment_date DATE NOT NULL,
  FOREIGN KEY (rental_id)
    REFERENCES Rental(rental_id)
);
CREATE TABLE Maintenance (
  maintenance_id   INT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id       INT NOT NULL,
  description      TEXT,
  maintenance_date DATE NOT NULL,
  status           ENUM('pending','in_progress','done')
                   DEFAULT 'pending',
  FOREIGN KEY (vehicle_id)
    REFERENCES Vehicle(vehicle_id)
);
DESCRIBE Customer;
INSERT INTO Customer
  (customer_id, name, phone, license_number)
VALUES
  (NULL, 'Ramitha ',   '9876543210', 'KA01-2023-001'),
  (NULL, 'Manya', '9123456789', 'KA02-2022-045'),
  (NULL, 'Deepa',  '9845001234', 'KA03-2021-099');
  INSERT INTO Vehicle
  (vehicle_id, model, type, rental_price_per_day, status)
VALUES
  (NULL, 'Honda City',    'Sedan',     1500.00, 'available'),
  (NULL, 'Toyota Innova', 'SUV',       2500.00, 'available'),
  (NULL, 'Maruti Swift',  'Hatchback', 900.00,  'available'),
  (NULL, 'Hyundai Creta', 'SUV',       2200.00, 'maintenance');
  INSERT INTO Booking
  (booking_id, customer_id, vehicle_id, booking_date)
VALUES
  (NULL, 1, 1, '2026-06-01'),  
  (NULL, 2, 2, '2026-06-03'),  
  (NULL, 3, 3, '2026-06-05'); 
  INSERT INTO Rental
  (rental_id, booking_id, start_date, end_date, total_amount)
VALUES
  (NULL, 1, '2026-06-01', '2026-06-05', 6000.00),
  -- 4 days × ₹1500  = ₹6000
  (NULL, 2, '2026-06-03', '2026-06-08', 12500.00),
  -- 5 days × ₹2500  = ₹12500
  (NULL, 3, '2026-06-05', '2026-06-07', 1800.00);
  -- 2 days × ₹900   = ₹1800
  INSERT INTO Payment
  (payment_id, rental_id, amount, payment_date)
VALUES
  (NULL, 1, 6000.00,  '2026-06-01'),
  (NULL, 2, 12500.00, '2026-06-03'),
  (NULL, 3, 1800.00,  '2026-06-05');
  INSERT INTO Maintenance
  (maintenance_id, vehicle_id, description,
   maintenance_date, status)
VALUES
  (NULL, 4, 'Oil change and filter replacement',
   '2026-06-01', 'done'),
  (NULL, 4, 'Brake pad replacement',
   '2026-06-10', 'pending');
   SELECT * FROM Customer;      -- expect 3 rows
   SELECT name, phone FROM Customer;
   SELECT * FROM Customer WHERE name LIKE '%Ramitha%';
SELECT * FROM Vehicle;       -- expect 4 rows
SELECT model, rental_price_per_day AS price_per_day FROM Vehicle;
SELECT model, type, rental_price_per_day FROM Vehicle WHERE status = 'available';
SELECT model, rental_price_per_day FROM Vehicle WHERE rental_price_per_day < 2000;
SELECT model, type, status FROM Vehicle WHERE type = 'SUV' AND status = 'available';
SELECT * FROM Booking;       -- expect 3 rows
SELECT * FROM Rental;        -- expect 3 rows
SELECT * FROM Payment;       -- expect 3 rows
SELECT * FROM Maintenance;   -- expect 2 rows

-- Quick count check
SELECT 'Customer' AS contents, COUNT(*) AS total FROM Customer
UNION ALL SELECT 'Vehicle',    COUNT(*) FROM Vehicle
UNION ALL SELECT 'Booking',    COUNT(*) FROM Booking
UNION ALL SELECT 'Rental',     COUNT(*) FROM Rental
UNION ALL SELECT 'Payment',    COUNT(*) FROM Payment
UNION ALL SELECT 'Maintenance',COUNT(*) FROM Maintenance;
SELECT b.booking_id, c.name AS customer, v.model AS vehicle, b.booking_date FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id JOIN Vehicle v ON b.vehicle_id = v.vehicle_id;
SELECT c.name AS customer, v.model AS vehicle, r.start_date, r.end_date, r.total_amount FROM Rental r JOIN Booking b ON r.booking_id = b.booking_id JOIN Customer c ON b.customer_id = c.customer_id JOIN Vehicle v ON b.vehicle_id = v.vehicle_id;
SELECT c.name AS customer, p.amount, p.payment_date FROM Payment p JOIN Rental r ON p.rental_id = r.rental_id JOIN Booking b ON r.booking_id = b.booking_id JOIN Customer c ON b.customer_id = c.customer_id;
SELECT c.name AS customer, COUNT(b.booking_id) AS total_bookings FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id GROUP BY c.customer_id, c.name ORDER BY total_bookings DESC;
SELECT v.type AS vehicle_type, SUM(r.total_amount) AS total_revenue, COUNT(r.rental_id) AS total_rentals FROM Rental r JOIN Booking b ON r.booking_id = b.booking_id JOIN Vehicle v ON b.vehicle_id = v.vehicle_id GROUP BY v.type ORDER BY total_revenue DESC;
SELECT v.type, SUM(r.total_amount) AS revenue FROM Rental r JOIN Booking b ON r.booking_id = b.booking_id JOIN Vehicle v ON b.vehicle_id = v.vehicle_id GROUP BY v.type HAVING revenue > 5000;
SELECT SUM(total_amount) AS total_revenue, AVG(total_amount) AS avg_rental, MIN(total_amount) AS cheapest, MAX(total_amount) AS most_expensive, COUNT(*) AS total_rentals FROM Rental;
SELECT status, COUNT(*) AS vehicle_count FROM Vehicle GROUP BY status;
SELECT c.name AS customer, MAX(r.total_amount) AS highest_rental FROM Rental r JOIN Booking b ON r.booking_id = b.booking_id JOIN Customer c ON b.customer_id = c.customer_id GROUP BY c.customer_id, c.name ORDER BY highest_rental DESC;
UPDATE Vehicle
SET status = 'rented'
WHERE vehicle_id = 1;
SELECT * from vehicle;
UPDATE Vehicle
SET status = 'available'
WHERE vehicle_id = 1;
SELECT * from vehicle;
SELECT * FROM Maintenance WHERE maintenance_id = 2;  -- preview first
DELETE FROM Maintenance WHERE maintenance_id = 2;
SELECT * FROM maintenance;
SELECT * FROM Rental;
SELECT * FROM Customer;
SELECT * FROM Vehicle;
CREATE VIEW vw_rental_summary AS SELECT r.rental_id, c.name AS customer, v.model AS vehicle, v.type, r.start_date, r.end_date, DATEDIFF(r.end_date, r.start_date) AS days, r.total_amount FROM Rental r JOIN Booking b ON r.booking_id = b.booking_id JOIN Customer c ON b.customer_id = c.customer_id JOIN Vehicle v ON b.vehicle_id = v.vehicle_id;
SELECT * FROM vw_rental_summary;
SELECT * FROM vw_rental_summary WHERE customer = 'Ramitha ';
CREATE VIEW vw_available_vehicles AS SELECT vehicle_id, model, type, rental_price_per_day FROM Vehicle WHERE status = 'available';
SELECT * FROM vw_available_vehicles ORDER BY rental_price_per_day;
CREATE VIEW vw_customer_revenue AS SELECT c.customer_id, c.name, COUNT(r.rental_id) AS total_rentals, SUM(r.total_amount) AS total_spent FROM Customer c JOIN Booking b ON c.customer_id = b.customer_id JOIN Rental r ON b.booking_id = r.booking_id GROUP BY c.customer_id, c.name;
SELECT * FROM vw_customer_revenue
ORDER BY total_spent DESC;
DELIMITER $$ 
CREATE PROCEDURE sp_make_booking(IN p_customer_id INT, IN p_vehicle_id INT, IN p_booking_date DATE) BEGIN INSERT INTO Booking(customer_id,vehicle_id,booking_date) VALUES(p_customer_id,p_vehicle_id,p_booking_date); UPDATE Vehicle SET status='rented' WHERE vehicle_id=p_vehicle_id; 
END$$ 
DELIMITER ;
CALL sp_make_booking(1, 2, '2026-07-01');
CREATE INDEX idx_booking_customer ON Booking(customer_id); CREATE INDEX idx_booking_vehicle ON Booking(vehicle_id); CREATE INDEX idx_vehicle_status ON Vehicle(status); CREATE INDEX idx_rental_dates ON Rental(start_date, end_date);
EXPLAIN SELECT * FROM Vehicle WHERE status = 'available';
CREATE DATABASE IF NOT EXISTS bus;
USE bus;

DROP TABLE IF EXISTS Tickets;
DROP TABLE IF EXISTS Buses;
DROP TABLE IF EXISTS Routes;
DROP TABLE IF EXISTS passengers;

CREATE TABLE passengers  (
	passenger_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    card_type VARCHAR(50) NOT NULL,
    balance DECIMAL (10,2) NOT NULL, 
    join_date DATE NOT NULL
);

CREATE TABLE Routes (
	route_id VARCHAR(5) PRIMARY KEY NOT NULL,
    route_name VARCHAR(100) NOT NULL,
    start_point VARCHAR(100) NOT NULL,
    end_point VARCHAR(100) NOT NULL,
    distance DECIMAL(5,2) NOT NULL,
    base_fare DECIMAL(10,2) NOT NULL
);

CREATE TABLE Buses (
	bus_id VARCHAR(5) PRIMARY KEY NOT NULL,
    plate_number VARCHAR(15) UNIQUE NOT NULL,
    route_id VARCHAR(5) NOT NULL,
    capacity INT NOT NULL,
    battery_level INT NOT NULL,
    FOREIGN KEY (route_id) REFERENCES Routes (route_id)
);

CREATE TABLE Tickets (
	ticket_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    passenger_id VARCHAR(5) NOT NULL,
    bus_id VARCHAR(5) NOT NULL,
    tap_time DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (bus_id) REFERENCES Buses (bus_id),
    FOREIGN KEY (passenger_id) REFERENCES passengers (passenger_id)
);

ALTER TABLE passengers
ADD CONSTRAINT unique_passenger UNIQUE (passenger_id);

ALTER TABLE buses 
ADD CONSTRAINT unique_bus UNIQUE (bus_id);

INSERT INTO Passengers (passenger_id,full_name ,phone ,card_type ,balance , join_date) VALUES
('P01', 'Nguyễn Văn Hùng', '0911222333', 'Student', 50000, '2025-01-01'),
('P02', 'Lê Thị Mai', '0988777666', 'Elder', 100000, '2025-02-10'),
('P03', 'Trần Hoàng Long', '0905444333', 'Normal', 20000, '2025-03-05'),
('P04', 'Phạm Thu Thảo', '0977111222', 'Student', 30000, '2025-04-15');

INSERT INTO Routes (route_id ,route_name,start_point,end_point,distance,base_fare) VALUES
('R01', 'Tuyến E01', 'Bến xe Mỹ Đình', 'Công viên Thống Nhất', 15.5, 7000),
('R02', 'Tuyến E02', 'Hào Nam', 'Khu đô thị Ocean Park', 22.0, 9000),
('R03', 'Tuyến E03', 'Sân bay Nội Bài', 'Cầu Giấy', 30.0, 15000);

INSERT INTO Buses (bus_id, plate_number, route_id, capacity, battery_level) VALUES
('B01', '29E-001.01', 'R01', 45, 85),
('B02', '29E-002.15', 'R02', 50, 40),
('B03', '29E-003.09', 'R01', 45, 15);

INSERT INTO Tickets (ticket_id, passenger_id, bus_id, tap_time, status) VALUES
(1, 'P01', 'B01', '2025-11-10 07:15:00', 'Success'),
(2, 'P02', 'B02', '2025-11-10 08:30:00', 'Success'),
(3, 'P03', 'B01', '2025-11-11 17:45:00', ''),
(4, 'P01', 'B03', '2025-11-12 06:00:00', 'Success');

-- cau 4
UPDATE Routes 
SET base_fare = base_fare * 1.1
WHERE route_id = 'R02';

-- cau 5
UPDATE passengers 
SET card_type = 'Premium'
WHERE passenger_id = 'P03';

-- cau 6
DELETE FROM Tickets 
WHERE status = 'Failed';

-- cau 7
ALTER TABLE Buses 
ADD CONSTRAINT check_battery CHECK (battery_level BETWEEN 0 AND 100);

-- cau 8 
ALTER TABLE Tickets 
ALTER status SET DEFAULT 'Success'; 

-- cau 9
ALTER TABLE passengers 
ADD gender VARCHAR(10);

-- cau 10
SELECT * FROM Routes
WHERE distance > 20;

-- cau 11 
SELECT 
	full_name,
    phone 
FROM passengers 
WHERE card_type = 'Student'; 

-- cau 12
SELECT 
	bus_id,
	plate_number,
    battery_level
FROM buses 
ORDER BY battery_level DESC;

-- cau 13 
SELECT * FROM tickets 
ORDER BY tap_time DESC
LIMIT 3; 

-- cau 14 
SELECT 	
	route_name, 
    base_fare
FROM routes 
LIMIT 2 OFFSET 1;

-- cau 15
 UPDATE routes 
 SET base_fare = base_fare * 0.5   -- (9000 * 1.1) * 0.5 = 9900 / 2 = 4950
 WHERE start_point = 'Hào Nam';
 
 -- cau 16
 UPDATE routes SET
	start_point = UPPER(start_point),
    end_point = UPPER(end_point);

-- cau 17
DELETE FROM tickets 
WHERE bus_id IN (
	SELECT bus_id
    FROM (
		SELECT bus_id
        FROM buses 
        WHERE battery_level = 0
    ) AS checkBattery
);

DELETE FROM buses 
WHERE battery_level = 0; 

-- cau 18
SELECT 
	t.ticket_id,
    p.full_name,
    b.plate_number,
    r.route_name
FROM tickets t
JOIN passengers p ON t.passenger_id = p.passenger_id
JOIN buses b ON t.bus_id = b.bus_id
JOIN routes r ON b.route_id = r.route_id
WHERE t.status = 'Success';

-- cau 19
SELECT 
	r.route_name,
    COUNT(b.bus_id) AS total
FROM routes r
LEFT JOIN buses b ON r.route_id = b.route_id
GROUP BY r.route_id , r.route_name; 

-- cau 20 
SELECT 
	p.passenger_id,
    p.full_name,
    SUM(r.base_fare) AS total
FROM passengers p
JOIN tickets t ON p.passenger_id = t.passenger_id
JOIN buses b ON t.bus_id = b.bus_id 
JOIN routes r ON b.route_id = r.route_id
WHERE t.status = 'Success'
GROUP BY p.passenger_id, p.full_name;

-- cau 21 
SELECT 
	p.passenger_id,
    p.full_name,
    COUNT(t.ticket_id) AS total 
FROM passengers p 
JOIN tickets t ON p.passenger_id = t.passenger_id
WHERE t.status = 'Success'
GROUP BY p.passenger_id, p.full_name 
HAVING COUNT(t.ticket_id) >= 2; 

-- cau 22 
SELECT * FROM routes 
WHERE base_fare > (
	SELECT AVG (base_fare)
    FROM routes 
);

-- cau 23
SELECT 
	p.full_name
FROM passengers p 
JOIN tickets t ON p.passenger_id = t.passenger_id 
JOIN buses b ON t.bus_id = b.bus_id 
WHERE b.plate_number = '29E-001.01';

-- cau 24
SELECT 
	b.bus_id,
    b.plate_number,
    b.battery_level,
    r.route_name
FROM buses b
JOIN routes r ON b.route_id = r.route_id
WHERE b.battery_level < 20;

--  cau 25 
SELECT 
	r.route_name,
    COUNT(t.ticket_id) AS totals
FROM routes r 
JOIN buses b ON r.route_id = b.route_id 
JOIN tickets t ON b.bus_id = t.bus_id 
GROUP BY r.route_id, r.route_name 
ORDER BY totals DESC 
LIMIT 1; 



-- ----------------------------------------------------
-- 4. SQL IMPLEMENTATION
-- ----------------------------------------------------

-- Create the database
CREATE DATABASE IF NOT EXISTS smart_disposal_db;
USE smart_disposal_db;

-- ----------------------------------------------------
-- CREATING TABLES
-- ----------------------------------------------------

-- Building Table
CREATE TABLE Building (
    building_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(150) NOT NULL
);

-- Staff Table
CREATE TABLE Staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    shift ENUM('Morning', 'Evening', 'Night') NOT NULL
);

-- Bin Table
CREATE TABLE Bin (
    bin_id INT AUTO_INCREMENT PRIMARY KEY,
    building_id INT,
    floor_number INT NOT NULL,
    capacity DECIMAL(5,2) NOT NULL,
    FOREIGN KEY (building_id) REFERENCES Building(building_id) ON DELETE CASCADE
);

-- Sensor Table (1-to-1 relationship with Bin)
CREATE TABLE Sensor (
    sensor_id INT AUTO_INCREMENT PRIMARY KEY,
    bin_id INT UNIQUE,
    current_fill_level DECIMAL(5,2) DEFAULT 0.00,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (bin_id) REFERENCES Bin(bin_id) ON DELETE CASCADE
);

-- WasteCollection Table (Log of when bins are emptied)
CREATE TABLE WasteCollection (
    collection_id INT AUTO_INCREMENT PRIMARY KEY,
    bin_id INT,
    staff_id INT,
    collection_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fill_level_at_collection DECIMAL(5,2),
    FOREIGN KEY (bin_id) REFERENCES Bin(bin_id) ON DELETE CASCADE,
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id) ON DELETE SET NULL
);

-- ----------------------------------------------------
-- INSERTING SAMPLE DATA
-- ----------------------------------------------------

INSERT INTO Building (name, location) VALUES 
('Engineering Block', 'North Campus'),
('Library', 'Central Campus');

INSERT INTO Staff (name, phone, shift) VALUES 
('Alice Johnson', '555-0101', 'Morning'),
('Bob Smith', '555-0102', 'Evening');

INSERT INTO Bin (building_id, floor_number, capacity) VALUES 
(1, 1, 50.0), -- Engineering Block, Floor 1
(1, 2, 50.0), -- Engineering Block, Floor 2
(2, 1, 100.0); -- Library, Floor 1

INSERT INTO Sensor (bin_id, current_fill_level) VALUES 
(1, 85.50), -- Bin 1 is almost full (Needs collection)
(2, 20.00), -- Bin 2 has little waste
(3, 95.00); -- Bin 3 is practically full (Critical)

-- Simulating a past waste collection event where Alice emptied Bin 1 when it was at 90%
INSERT INTO WasteCollection (bin_id, staff_id, fill_level_at_collection) VALUES 
(1, 1, 90.00); 

-- ----------------------------------------------------
-- SELECT QUERIES
-- ----------------------------------------------------
-- 1. Retrieve all bins that are more than 80% full and need immediate attention.
-- Explanation: Filters the Sensor table to only show rows where the fill level is high.
SELECT * FROM Sensor WHERE current_fill_level > 80.00;

-- 2. See the shift roster.
-- Explanation: Simple select to list all staff members and their designated shifts.
SELECT name, shift FROM Staff;

-- ----------------------------------------------------
-- JOIN QUERIES
-- ----------------------------------------------------
-- 1. Get a detailed view of bins, showing their building name, floor, and current fill level.
-- Explanation: Joins Bin, Building, and Sensor so the user sees readable names instead of just IDs.
SELECT 
    b.name AS Building_Name,
    bn.floor_number,
    s.current_fill_level
FROM 
    Bin bn
JOIN Building b ON bn.building_id = b.building_id
JOIN Sensor s ON bn.bin_id = s.bin_id
WHERE s.current_fill_level > 80.00;

-- ----------------------------------------------------
-- AGGREGATE QUERIES
-- ----------------------------------------------------
-- 1. Calculate the total amount of waste collected operations by each staff member.
-- Explanation: Uses COUNT and GROUP BY to show staff productivity based on the history log.
SELECT 
    st.name, 
    COUNT(wc.collection_id) AS Total_Collections
FROM 
    Staff st
LEFT JOIN WasteCollection wc ON st.staff_id = wc.staff_id
GROUP BY 
    st.staff_id;

-- 2. Find the average bin fill level across the entire campus.
-- Explanation: Uses the AVG function. Good for high-level management reporting.
SELECT AVG(current_fill_level) AS Campus_Average_Fill FROM Sensor;

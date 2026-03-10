-- ----------------------------------------------------
-- BACKEND SQLITE SCHEMA
-- ----------------------------------------------------

CREATE TABLE IF NOT EXISTS Building (
    building_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    location TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS Staff (
    staff_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    shift TEXT CHECK(shift IN ('Morning', 'Evening', 'Night')) NOT NULL
);

CREATE TABLE IF NOT EXISTS Bin (
    bin_id INTEGER PRIMARY KEY AUTOINCREMENT,
    building_id INTEGER,
    floor_number INTEGER NOT NULL,
    capacity REAL NOT NULL,
    FOREIGN KEY (building_id) REFERENCES Building(building_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Sensor (
    sensor_id INTEGER PRIMARY KEY AUTOINCREMENT,
    bin_id INTEGER UNIQUE,
    current_fill_level REAL DEFAULT 0.00,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (bin_id) REFERENCES Bin(bin_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS WasteCollection (
    collection_id INTEGER PRIMARY KEY AUTOINCREMENT,
    bin_id INTEGER,
    staff_id INTEGER,
    collection_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    fill_level_at_collection REAL,
    FOREIGN KEY (bin_id) REFERENCES Bin(bin_id) ON DELETE CASCADE,
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id) ON DELETE SET NULL
);

-- INITIAL SEED DATA
INSERT INTO Building (name, location) VALUES 
('Engineering Block', 'North Campus'),
('Library', 'Central Campus'),
('Cafeteria', 'South Campus');

INSERT INTO Staff (name, phone, shift) VALUES 
('Alice Johnson', '555-0101', 'Morning'),
('Bob Smith', '555-0102', 'Evening'),
('Charlie Davis', '555-0103', 'Night');

INSERT INTO Bin (building_id, floor_number, capacity) VALUES 
(1, 1, 50.0), (1, 2, 50.0), (1, 3, 50.0),
(2, 1, 100.0), (2, 2, 100.0),
(3, 1, 80.0);

INSERT INTO Sensor (bin_id, current_fill_level) VALUES 
(1, 25.50),
(2, 65.00),
(3, 85.00),
(4, 45.00),
(5, 95.00),
(6, 10.00);

-- Just one log entry for demo purposes
INSERT INTO WasteCollection (bin_id, staff_id, fill_level_at_collection) VALUES 
(1, 1, 90.00);

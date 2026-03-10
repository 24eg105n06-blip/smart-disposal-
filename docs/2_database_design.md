# 3. DATABASE DESIGN (DBMS)

## Entity-Relationship (ER) Model Overview

Our database is designed to keep track of the physical infrastructure (Buildings, Bins), the personnel (Staff), the hardware (Sensors), and the operations (WasteCollection).

## Entities and Attributes

### 1. Building
- **`building_id`** (Primary Key): Unique identifier for the building.
- **`name`**: Name of the building.
- **`location`**: General location or zone description.

### 2. Bin
- **`bin_id`** (Primary Key): Unique identifier for the physical bin.
- **`building_id`** (Foreign Key): Links to the Building where the bin is located.
- **`floor_number`**: Floor where the bin resides.
- **`capacity`**: Maximum capacity (e.g., in Liters).

### 3. Sensor
- **`sensor_id`** (Primary Key): Unique identifier for the hardware sensor.
- **`bin_id`** (Foreign Key): Links to the specific bin the sensor is attached to (UNIQUE constraint makes this a 1-to-1 relationship).
- **`current_fill_level`**: Percentage full (0.00 to 100.00).
- **`last_updated`**: Timestamp of the latest sensor reading.

### 4. Staff
- **`staff_id`** (Primary Key): Unique identifier for the employee.
- **`name`**: Staff member's full name.
- **`phone`**: Contact number.
- **`shift`**: Work shift (e.g., Morning, Evening, Night).

### 5. WasteCollection
- **`collection_id`** (Primary Key): Unique identifier for each operational collection event.
- **`bin_id`** (Foreign Key): Links to the emptied bin.
- **`staff_id`** (Foreign Key): Links to the staff member who emptied it.
- **`collection_time`**: Timestamp of when it was emptied.
- **`fill_level_at_collection`**: How full the bin was right before it was dumped.

## Relationships
- A **Building** has many **Bins** (1:N).
- A **Bin** has exactly one **Sensor** (1:1).
- A **Bin** undergoes many **WasteCollections** over time (1:N).
- A **Staff** member performs many **WasteCollections** (1:N).

## Normalization Explanation
The database schema strictly adheres to the **3rd Normal Form (3NF)**:
- **1NF (First Normal Form)**: All attributes contain atomic (indivisible) values. There are no repeating groups or arrays within a column.
- **2NF (Second Normal Form)**: There are no partial dependencies. Every table has a single-column primary key (surrogate keys), meaning all non-key attributes fully depend on the entire primary key.
- **3NF (Third Normal Form)**: There are no transitive dependencies. For example, a staff member's phone number depends only on the `staff_id` and is stored in the `Staff` table, not redundantly duplicated inside the `WasteCollection` logging table.

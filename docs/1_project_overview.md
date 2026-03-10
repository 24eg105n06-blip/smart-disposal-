# 1. PROJECT EXPLANATION

## What problem it solves
Modern large-scale buildings (hospitals, malls, university campuses) generate massive amounts of waste. Traditional waste collection relies on fixed schedules, which leads to two major issues:
- Bins overflowing before the scheduled collection time (causing hygiene issues).
- Staff emptying half-empty bins (wasting time and labor).
The **Smart Disposal** system solves this by transitioning from a schedule-based to a **need-based** waste collection model.

## How smart waste management works
Bins are equipped with simulated ultrasonic sensors that measure the garbage fill level in real-time. When a bin reaches a specific threshold (e.g., 80% full), the system flags it on a central dashboard, alerting the cleaning staff to prioritize that specific bin.

## Real-world applications
- **Smart Campuses & Smart Cities:** Managing public bins efficiently across large areas.
- **Hospitals:** Handling bio-hazard waste with strict hygiene and timeline requirements.
- **Corporate Tech Parks:** Optimizing the cleaning staff's operational routes.

## Key system components
- **Smart Bins:** Physical (or simulated) bins measuring fill levels.
- **Central Dashboard:** A web interface for building managers to monitor all bins.
- **Staff App/View:** A dedicated view for janitorial staff to see and resolve assigned tasks.
- **Backend Server:** Processes sensor data, updates statuses, and handles API requests.

---

# 2. SYSTEM ARCHITECTURE

Our system utilizes a standard 3-tier architecture:

## Frontend (Presentation Layer)
- Built with HTML, CSS, and Vanilla JavaScript.
- Communicates with the backend via RESTful APIs.
- Displays responsive dashboards and real-time alerts using a modern "Green Sustainability" aesthetic.

## Backend (Logic Layer)
- Built with Python (Flask) for lightweight, robust API delivery.
- Handles requests from the frontend to fetch or update bin and staff data.
- Contains the business logic for tracking fill thresholds and assigning tasks.

## Database (Data Layer)
- A relational database (MySQL/SQLite) structured to enforce data integrity.
- Stores persistent data regarding Buildings, Bins, Sensor logs, Staff, and Waste Collection history.

## Sensors Simulation
- A Python background script or specific API endpoint that randomly increments the fill levels of bins to simulate real-world usage over time.

## Data Flow Between Modules
1. **Generation:** The Sensor Simulator updates a bin's fill level in the Database via the Backend.
2. **Retrieval:** The Frontend dashboard periodically fetches the latest bin statuses from the Backend API.
3. **Action:** If a bin is full, a Staff member is assigned to collect it. They click "Mark as Collected" on the Frontend.
4. **Resolution:** The Backend receives the update, resets the bin level to 0% in the Database, and formally logs the collection transaction.

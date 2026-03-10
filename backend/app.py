import sqlite3
import os
from flask import Flask, jsonify, request, g  # type: ignore
from flask_cors import CORS  # type: ignore

# Initialize Flask App
app = Flask(__name__)
# Enable CORS so our raw HTML/JS frontend can query this API from a different port if needed
CORS(app)

DATABASE = 'smart_disposal.db'

# --- 7. DATABASE CONNECTION LOGIC ---
def get_db() -> sqlite3.Connection:
    """Opens a new database connection if there is none yet for the current application context."""
    db = getattr(g, '_database', None)
    if db is None:
        db = g._database = sqlite3.connect(DATABASE)
        # Configure SQLite to return rows as dictionaries
        db.row_factory = sqlite3.Row
        # Enforce foreign keys in SQLite
        db.execute("PRAGMA foreign_keys = ON;")
    return db

@app.teardown_appcontext
def close_connection(exception):
    """Closes the database again at the end of the request."""
    db = getattr(g, '_database', None)
    if db is not None:
        db.close()

def init_db():
    """Initialize the database from schema.sql if it doesn't exist."""
    if not os.path.exists(DATABASE):
        with app.app_context():
            db = get_db()
            with app.open_resource('schema.sql', mode='r') as f:
                db.cursor().executescript(f.read())
            db.commit()
            print("Database initialized successfully.")

# --- API ENDPOINTS (CRUD) ---

@app.route('/api/bins', methods=['GET'])
def get_bins():
    """
    Fetch all bins and their sensor fill levels using a JOIN query.
    """
    db = get_db()
    cursor = db.cursor()
    cursor.execute('''
        SELECT 
            b.bin_id as id,
            b.building_id as buildingId,
            bld.name as buildingName,
            b.floor_number as floor,
            s.current_fill_level as fillLevel
        FROM Bin b
        JOIN Building bld ON b.building_id = bld.building_id
        JOIN Sensor s ON b.bin_id = s.bin_id
    ''')
    bins = [dict(row) for row in cursor.fetchall()]
    return jsonify(bins)

@app.route('/api/staff', methods=['GET'])
def get_staff():
    """
    Fetch all staff members.
    """
    db = get_db()
    cursor = db.cursor()
    cursor.execute('SELECT staff_id as id, name, phone, shift FROM Staff')
    staff = [dict(row) for row in cursor.fetchall()]
    return jsonify(staff)

# --- 8. TRANSACTION MANAGEMENT (ACID Properties Demo) ---
@app.route('/api/bins/<int:bin_id>/collect', methods=['POST'])
def collect_bin(bin_id):
    """
    Assign a staff member to collect a bin. 
    This uses a Transaction to demonstrate ACID properties.
    """
    data = request.get_json()
    staff_id = data.get('staff_id')
    
    if not staff_id:
        return jsonify({"error": "staff_id is required"}), 400

    db = get_db()
    cursor = db.cursor()
    
    try:
        # --- ACID Property: BEGIN TRANSACTION ---
        # The connection implicitly starts a transaction. By using try/except, 
        # we ensure either ALL steps succeed (Atomicity), or NONE do (Rollback).
        
        # 1. Get the current fill level of the bin
        cursor.execute("SELECT current_fill_level FROM Sensor WHERE bin_id = ?", (bin_id,))
        sensor_row = cursor.fetchone()
        
        if not sensor_row:
            return jsonify({"error": "Bin not found"}), 404
            
        fill_level = sensor_row['current_fill_level']
        
        # 2. Update the Sensor Table (set fill level to 0)
        cursor.execute("UPDATE Sensor SET current_fill_level = 0.00 WHERE bin_id = ?", (bin_id,))
        
        # 3. Insert into the WasteCollection history (Logging the event)
        cursor.execute('''
            INSERT INTO WasteCollection (bin_id, staff_id, fill_level_at_collection) 
            VALUES (?, ?, ?)
        ''', (bin_id, staff_id, fill_level))
        
        # --- ACID Property: COMMIT ---
        # Everything was successful, save all changes permanently (Durability).
        db.commit()
        
        return jsonify({"message": "Bin collected successfully, fill level reset to 0.", "bin_id": bin_id}), 200

    except Exception as e:
        # --- ACID Property: ROLLBACK ---
        # If an error happens midway (e.g., updating Sensor fails but Insert succeeds), 
        # we roll back to keep the database consistent.
        db.rollback()
        return jsonify({"error": str(e), "message": "Transaction failed, rolled back."}), 500

@app.route('/api/simulate/refresh', methods=['POST'])
def simulate_sensor_increment():
    """
    Simulates sensors adding waste by increasing the fill level of all bins by a random amount.
    """
    import random
    db = get_db()
    cursor = db.cursor()
    
    try:
        cursor.execute("SELECT bin_id, current_fill_level FROM Sensor")
        sensors = cursor.fetchall()
        
        for s in sensors:
            current = s['current_fill_level']
            # Only increment if not already 100%
            if current < 100:
                increase = random.uniform(1.0, 15.0)
                new_level = min(100.0, current + increase)
                cursor.execute(
                    "UPDATE Sensor SET current_fill_level = ROUND(?, 2) WHERE bin_id = ?", 
                    (new_level, s['bin_id'])
                )
        
        db.commit()
        return jsonify({"message": "Sensors simulated and updated successfully."}), 200
        
    except Exception as e:
        db.rollback()
        return jsonify({"error": str(e)}), 500


if __name__ == '__main__':
    # Initialize DB upon running the script
    init_db()
    # Run the Flask App
    app.run(debug=True, port=5005)

# Smart Disposal: Full Stack Project

This repository contains the complete implementation for the "Smart Disposal" application, showcasing a robust engineering solution to modern building waste management.

## 📁 9. Project Structure
```text
smart-disposal/
│
├── README.md                      # This documentation file
│
├── docs/                          # Architecture & design documents
│   ├── 1_project_overview.md      # Explanation, Architecture, Logic
│   └── 2_database_design.md       # ER Models, Database Entities, Normalization
│
├── db/                            # Database definitions
│   └── schema.sql                 # MySQL Script (Creating, Inserting, Queries)
│
├── backend/                       # Logic Layer
│   ├── app.py                     # Python Flask API & ACID Transaction Logic
│   ├── schema.sql                 # SQLite equivalent schema for local dev
│   ├── requirements.txt           # Python dependencies (Flask, CORS)
│   └── smart_disposal.db          # Auto-generated SQLite Database
│
└── frontend/                      # Presentation Layer
    ├── index.html                 # Main interface structure (SPA Dashboard)
    ├── css/
    │   └── styles.css             # Sustainable green theme and responsive styling
    └── js/
        └── app.js                 # API connections, DOM manipulation, routing
```

## 🚀 10. Running the Project Locally

Follow these step-by-step instructions to run the full-stack system on your machine. We use Python (Flask) with a local SQLite database, meaning you do NOT need a bulky, complex MySQL installation to test this out! 

### **Step 1: Setup the Backend**
1. Open your terminal and navigate to the `backend` folder:
   ```bash
   cd "backend"
   ```
2. Make sure Python is installed. Install the needed dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Run the Flask application:
   ```bash
   python app.py
   ```
   > **Note:** Upon the first launch, `app.py` automatically executes the `schema.sql` code in SQLite, generating the database and inserting the sample data! You will see it successfully running on `http://127.0.0.1:5000`. Keep this terminal open!

### **Step 2: Run the Frontend**
Because the frontend communicates with the backend via REST API, you can simply open the HTML file in your browser, or use a local Live Server.

1. Locate the `frontend` folder inside the project.
2. Double-click **`index.html`** to open it in Chrome/Edge/Firefox.
3. The dashboard will automatically fetch the data from the running Flask Python server!

### **Testing Real-time Capabilities (ACID Demo)**
- Go to the **Bin Dashboard**.
- Click the **"🔄 Refresh Data"** button; this simulates sensors filling up bins dynamically over time.
- Once a bin hits 80% capacity or more (turns RED), a **"Dispatch Staff"** button will appear on the card.
- Click that button to observe the backend executing an ACID Database Transaction (atomically updating the bin fill level to 0 AND inserting a log of the activity into the WasteCollection history table).

---

### **Overview of Requirements Fulfilled:**
1. **Explanation**: `docs/1_project_overview.md`
2. **Architecture**: `docs/1_project_overview.md`
3. **DB Design**: `docs/2_database_design.md`
4. **SQL**: `db/schema.sql` contains full queries and creation DDL.
5. **Frontend HTML/CSS**: Complete in `frontend/index.html` and `styles.css`.
6. **JavaScript**: Dynamic routing, async fetch requests, DOM manipulation in `js/app.js`.
7. **Backend**: Complete in `backend/app.py` with Flask setup and REST APIs.
8. **Transaction/ACID**: Complete inside `collect_bin` API in `backend/app.py`.
9. **Project Structure**: Found right here in `README.md`.
10. **Running Steps**: Detailed above in this `README.md`.

/**
 * 6. JAVASCRIPT INTERACTIVITY
 * This script handles DOM manipulation, routing between sections,
 * rendering dynamic data, and applying business logic for fill-level colors.
 */

document.addEventListener("DOMContentLoaded", () => {
    
    // --- State Management ---
    const API_BASE_URL = 'http://localhost:5005/api';
    let binsData = [];
    let staffData = [];

    // --- DOM Elements ---
    const navItems = document.querySelectorAll('.nav-item');
    const sections = document.querySelectorAll('.content-section');
    const binGrid = document.getElementById('bin-grid');
    const buildingFilter = document.getElementById('building-filter');
    const btnRefresh = document.getElementById('btn-refresh');
    const btnGoDashboard = document.getElementById('btn-go-dashboard');
    
    // Stats Elements
    const statTotalBins = document.getElementById('stat-total-bins');
    const statCriticalBins = document.getElementById('stat-critical-bins');
    const statTotalStaff = document.getElementById('stat-total-staff');
    const staffTableBody = document.getElementById('staff-table-body');

    // --- Navigation Logic ---
    // Simple SPA routing by hiding/showing sections
    function switchSection(targetId) {
        // Update nav styling
        navItems.forEach(item => {
            if(item.dataset.target === targetId) {
                item.classList.add('active');
            } else {
                item.classList.remove('active');
            }
        });

        // Toggle section visibility
        sections.forEach(section => {
            if(section.id === targetId) {
                section.classList.add('active');
            } else {
                section.classList.remove('active');
            }
        });
    }

    // Attach click listeners to nav items
    navItems.forEach(item => {
        item.addEventListener('click', () => {
            switchSection(item.dataset.target);
        });
    });

    btnGoDashboard.addEventListener('click', () => switchSection('dashboard-section'));


    // --- Dashboard Logic: Bin Rendering & Status Indicators ---

    // Utility function: determines status class based on fill percentage
    function getStatusClass(fillLevel) {
        if (fillLevel >= 80) return 'status-critical';
        if (fillLevel >= 50) return 'status-warning';
        return 'status-safe';
    }

    // Main render function for bins
    function renderBins(dataToRender) {
        binGrid.innerHTML = ''; // Clear existing
        
        if(dataToRender.length === 0) {
            binGrid.innerHTML = '<p>No bins found for this selection.</p>';
            return;
        }

        dataToRender.forEach(bin => {
            const statusClass = getStatusClass(bin.fillLevel);
            const isCritical = bin.fillLevel >= 80;

            const card = document.createElement('div');
            card.className = 'bin-card';
            
            // Construct the card HTML
            card.innerHTML = `
                <div class="bin-info">
                    <h3>Bin #${bin.id} <span class="bin-badge">Floor ${bin.floor}</span></h3>
                    <p><strong>Building:</strong> ${bin.buildingName}</p>
                </div>
                
                <div style="margin-bottom: 0.5rem; display: flex; justify-content: space-between;">
                    <span>Fill Level:</span>
                    <span class="${isCritical ? 'text-critical' : ''}">${bin.fillLevel}%</span>
                </div>
                
                <!-- The Visual ProgressBar -->
                <div class="fill-visualizer">
                    <div class="fill-level ${statusClass}" style="width: ${bin.fillLevel}%"></div>
                </div>
                
                ${isCritical ? `<button class="btn-secondary collect-btn" data-bin-id="${bin.id}" style="width:100%; margin-top:0.5rem; border-color:var(--status-critical); color:var(--status-critical); font-size: 0.85rem;">Dispatch Staff (Transaction)</button>` : ''}
                
                <!-- Bottom colored line -->
                <div class="bin-status-bar ${statusClass}"></div>
            `;
            binGrid.appendChild(card);
        });
    }

    // --- Filtering Logic ---
    
    // Populate dropdown with unique buildings
    function populateFilters() {
        const uniqueBuildings = [...new Set(binsData.map(bin => bin.buildingName))];
        
        uniqueBuildings.forEach(building => {
            const option = document.createElement('option');
            option.value = building;
            option.textContent = building;
            buildingFilter.appendChild(option);
        });
    }

    // Event listener for dropdown change
    buildingFilter.addEventListener('change', (e) => {
        const selectedBuilding = e.target.value;
        if (selectedBuilding === 'all') {
            renderBins(binsData);
        } else {
            const filteredBins = binsData.filter(bin => bin.buildingName === selectedBuilding);
            renderBins(filteredBins);
        }
    });

    // --- Event Delegation for Bin Collection (ACID Demo) ---
    binGrid.addEventListener('click', async (e) => {
        if (e.target.classList.contains('collect-btn')) {
            const binId = e.target.getAttribute('data-bin-id');
            // Hardcode staff ID 1 for demonstration
            const staffId = 1; 

            try {
                const response = await fetch(`${API_BASE_URL}/bins/${binId}/collect`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ staff_id: staffId })
                });

                const result = await response.json();
                if (response.ok) {
                    alert('Transaction Successful! ' + result.message);
                    // Refresh data after collection
                    btnRefresh.click();
                } else {
                    alert('Transaction Failed: ' + result.error);
                }
            } catch (err) {
                console.error(err);
                alert("Network error.");
            }
        }
    });

    // --- Refresh Button ---
    btnRefresh.addEventListener('click', async () => {
        btnRefresh.textContent = 'Refreshing...';
        btnRefresh.disabled = true;
        
        try {
            await fetch(`${API_BASE_URL}/simulate/refresh`, { method: 'POST' });
            
            // Re-fetch the newly simulated data
            const binsResponse = await fetch(`${API_BASE_URL}/bins`);
            binsData = await binsResponse.json();
            
            const selectedBuilding = buildingFilter.value;
            if (selectedBuilding === 'all') {
                renderBins(binsData);
            } else {
                renderBins(binsData.filter(bin => bin.buildingName === selectedBuilding));
            }
            updateHomeStats();
        } catch (error) {
            console.error(error);
            alert("Error refreshing data from server. Ensure Flask app is running.");
        } finally {
            btnRefresh.textContent = '🔄 Refresh Data';
            btnRefresh.disabled = false;
        }
    });

    // --- Staff Management Rendering ---
    function renderStaff() {
        staffTableBody.innerHTML = '';
        staffData.forEach(staff => {
            const tr = document.createElement('tr');
            tr.innerHTML = `
                <td>ID-${staff.id}</td>
                <td>${staff.name}</td>
                <td>${staff.phone}</td>
                <td>${staff.shift}</td>
                <td><button class="btn-secondary" style="padding: 0.3rem 0.6rem; font-size: 0.85rem;" onclick="alert('Message sent to ${staff.name}')">Dispatch</button></td>
            `;
            staffTableBody.appendChild(tr);
        });
    }

    // --- Overview Stats (Homepage) ---
    function updateHomeStats() {
        statTotalBins.textContent = binsData.length;
        const criticalCount = binsData.filter(bin => bin.fillLevel >= 80).length;
        statCriticalBins.textContent = criticalCount;
        statTotalStaff.textContent = staffData.length;
    }

    // --- Initialization ---
    async function init() {
        try {
            const binsResponse = await fetch(`${API_BASE_URL}/bins`);
            binsData = await binsResponse.json();
            
            const staffResponse = await fetch(`${API_BASE_URL}/staff`);
            staffData = await staffResponse.json();

            populateFilters();
            renderBins(binsData);
            renderStaff();
            updateHomeStats();
        } catch (error) {
            console.error("Error fetching data:", error);
            alert("Could not connect to backend server. Make sure app.py is running.");
        }
    }

    init();
});

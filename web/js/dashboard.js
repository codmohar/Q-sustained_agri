/* dashboard.js - Real-Time OpenWeather Map, Multi-API Controller & SSE Stream Listener */

let selectedCrop = "Wheat";
let selectedStress = "normal";
let selectedLocation = "Ludhiana, Punjab";
let currentTemperature = 30.0;
let currentHumidity = 60;
let eventSource = null;

// Leaflet Map & Marker instances
let map = null;
let marker = null;

// Preset coordinates map for quick village dropdown
const VILLAGE_COORDS = {
    "Ludhiana, Punjab": { lat: 30.9010, lon: 75.8573 },
    "Karnal, Haryana": { lat: 29.6857, lon: 76.9905 },
    "Ahmednagar, Maharashtra": { lat: 19.0948, lon: 74.7480 },
    "Bathinda, Punjab": { lat: 30.2110, lon: 74.9455 },
    "Surat, Gujarat": { lat: 21.1702, lon: 72.8311 },
    "Gorakhpur, Uttar Pradesh": { lat: 26.7606, lon: 83.3732 },
    "Mysuru, Karnataka": { lat: 12.2958, lon: 76.6394 },
    "Guntur, Andhra Pradesh": { lat: 16.3067, lon: 80.4365 }
};

// Initialize Map and event listeners on page load
document.addEventListener("DOMContentLoaded", () => {
    initLeafletMap();
    onLocationOrCropChange();
});

// Initialize Leaflet Map centered on India / World
function initLeafletMap() {
    const mapContainer = document.getElementById("map");
    if (!mapContainer || typeof L === 'undefined') return;

    try {
        const defaultLat = 30.9010;
        const defaultLon = 75.8573;

        map = L.map('map').setView([defaultLat, defaultLon], 6);

        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '© OpenStreetMap & OpenWeatherMap'
        }).addTo(map);

        // Initial marker
        marker = L.marker([defaultLat, defaultLon]).addTo(map)
            .bindPopup("<b>📍 Ludhiana, Punjab</b><br/>Target Crop Location").openPopup();

        // Map Click Listener - Click ANYWHERE to fetch real-time OpenWeatherMap climate data
        map.on('click', function(e) {
            const lat = e.latlng.lat.toFixed(4);
            const lon = e.latlng.lng.toFixed(4);

            if (marker) {
                marker.setLatLng(e.latlng);
            } else {
                marker = L.marker(e.latlng).addTo(map);
            }

            selectedLocation = `Clicked Map Location (${lat}°, ${lon}°)`;
            marker.bindPopup(`<b>📍 Location (${lat}°, ${lon}°)</b><br/>Fetching OpenWeather data...`).openPopup();

            fetchOpenWeatherByCoords(lat, lon);
        });
    } catch (err) {
        console.error("Leaflet map initialization error:", err);
    }
}

// Fetch real-time OpenWeatherMap data from backend endpoint `/api/weather/coords`
function fetchOpenWeatherByCoords(lat, lon) {
    const mapLocName = document.getElementById("mapLocName");
    const mapLocTemp = document.getElementById("mapLocTemp");
    const mapLocHumid = document.getElementById("mapLocHumid");

    if (mapLocTemp) mapLocTemp.innerText = "Loading...";

    fetch(`http://127.0.0.1:8001/api/weather/coords?lat=${lat}&lon=${lon}`)
        .then(res => res.json())
        .then(weather => {
            currentTemperature = weather.temp !== undefined ? weather.temp : 30.0;
            currentHumidity = weather.humidity !== undefined ? weather.humidity : 60;
            const desc = weather.description || "Clear";
            const source = weather.source || "OpenWeatherMap";

            if (mapLocName) mapLocName.innerText = selectedLocation;
            if (mapLocTemp) mapLocTemp.innerText = `${currentTemperature}°C (${desc})`;
            if (mapLocHumid) mapLocHumid.innerText = `${currentHumidity}%`;

            if (marker) {
                marker.bindPopup(`<b>📍 ${selectedLocation}</b><br/>🌡️ Temp: ${currentTemperature}°C<br/>💧 Humidity: ${currentHumidity}%<br/>☁️ Condition: ${desc}<br/><i>Source: ${source}</i>`).openPopup();
            }

            // Evaluate stress based on live temperature
            if (currentTemperature >= 38.0) {
                selectedStress = "heatwave";
            } else if (currentTemperature <= 5.0) {
                selectedStress = "frost";
            }

            onLocationOrCropChange();
        })
        .catch(err => {
            console.error("Failed to fetch OpenWeather data:", err);
            onLocationOrCropChange();
        });
}

// Crop selection tile toggle
function selectCropTile(crop, element) {
    selectedCrop = crop;
    
    // Clear custom input if tile is selected
    const customCropInput = document.getElementById("customCropInput");
    if (customCropInput) customCropInput.value = "";

    // Clear active status on all tiles
    document.querySelectorAll(".crop-tile").forEach(tile => {
        tile.classList.remove("active");
    });

    // Mark current tile active
    if (element) {
        element.classList.add("active");
    }

    console.log("Selected Crop:", selectedCrop);
    onLocationOrCropChange();
}

// Custom crop text input handler
function onCustomCropInput() {
    const customCropInput = document.getElementById("customCropInput");
    if (customCropInput && customCropInput.value.trim().length > 0) {
        selectedCrop = customCropInput.value.trim();
        
        // Remove active class from all pre-defined tiles
        document.querySelectorAll(".crop-tile").forEach(tile => {
            tile.classList.remove("active");
        });
        console.log("Selected Custom Crop:", selectedCrop);
        onLocationOrCropChange();
    }
}

// Stress/Threat selector handler
function selectStressType(stress, element) {
    selectedStress = stress;

    // Clear active class from threat buttons
    document.querySelectorAll(".threat-btn").forEach(btn => {
        btn.classList.remove("active");
    });

    if (element) {
        element.classList.add("active");
    }

    if (stress === "heatwave" || stress === "drought") {
        currentTemperature = 38.5;
    } else if (stress === "frost") {
        currentTemperature = 1.5;
    }

    console.log("Selected Stress Type:", selectedStress, "Temp:", currentTemperature);
    onLocationOrCropChange();
}

// GPS Location detector
function detectGPSLocation() {
    if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(function(pos) {
            const lat = pos.coords.latitude.toFixed(4);
            const lon = pos.coords.longitude.toFixed(4);
            
            selectedLocation = `GPS (${lat}°, ${lon}°)`;
            
            if (map && marker) {
                const latLng = [pos.coords.latitude, pos.coords.longitude];
                map.setView(latLng, 10);
                marker.setLatLng(latLng);
            }

            fetchOpenWeatherByCoords(lat, lon);
            alert(`📍 GPS Location detected: Latitude ${lat}, Longitude ${lon}`);
        }, function(err) {
            alert("📍 GPS Access denied or unavailable. Click any location on the map instead.");
        });
    } else {
        alert("Geolocation is not supported by your browser.");
    }
}

// Geocoding location search using Nominatim (OpenStreetMap)
function geocodeLocation() {
    const input = document.getElementById("geocodingInput");
    const helper = document.getElementById("geocodingHelper");
    
    if (!input || !input.value.trim()) {
        if (helper) helper.textContent = "Please enter a location to search";
        return;
    }
    
    const query = encodeURIComponent(input.value.trim());
    helper.textContent = "Searching...";
    
    // Using Nominatim OpenStreetMap geocoding service
    fetch(`https://nominatim.openstreetmap.org/search?format=json&q=${query}&limit=1&addressdetails=1`)
        .then(response => response.json())
        .then(data => {
            if (data && data.length > 0) {
                const result = data[0];
                const lat = parseFloat(result.lat);
                const lon = parseFloat(result.lon);
                const displayName = result.display_name;
                
                // Update selected location
                selectedLocation = displayName;
                
                // Update map if available
                if (map && marker) {
                    map.setView([lat, lon], 10);
                    marker.setLatLng([lat, lon]);
                    marker.bindPopup(`<b>📍 ${displayName}</b><br/>Coordinates: ${lat.toFixed(4)}°, ${lon.toFixed(4)}°`).openPopup();
                }
                
                // Fetch weather for this location
                fetchOpenWeatherByCoords(lat, lon);
                
                // Update helper text
                helper.textContent = `Found: ${displayName.substring(0, 50)}${displayName.length > 50 ? '...' : ''}`;
            } else {
                helper.textContent = "Location not found. Try a more specific search.";
                alert("Location not found. Please try a more specific search (e.g., include district or state).");
            }
        })
        .catch(error => {
            console.error("Geocoding error:", error);
            helper.textContent = "Search failed. Please check your connection.";
            alert("Geocoding service unavailable. Please try again later or use map selection.");
        });
}

// Triggered whenever location, crop or threat parameters are updated
function onLocationOrCropChange() {
    const locSelect = document.getElementById("locationSelect");
    if (locSelect && locSelect.value in VILLAGE_COORDS && !selectedLocation.includes("Clicked")) {
        selectedLocation = locSelect.value;
        const coords = VILLAGE_COORDS[selectedLocation];
        if (map && marker) {
            map.setView([coords.lat, coords.lon], 8);
            marker.setLatLng([coords.lat, coords.lon]);
        }
    }

    // Call Calamity Alert Checker API `/api/alerts/check`
    const url = `http://127.0.0.1:8001/api/alerts/check?location=${encodeURIComponent(selectedLocation)}&crop=${encodeURIComponent(selectedCrop)}&temp=${currentTemperature}&stress=${selectedStress}`;
    
    fetch(url)
        .then(res => res.json())
        .then(data => {
            updateEmergencyBanner(data);
        })
        .catch(err => {
            console.error("Alert verification check failed:", err);
        });
}

// Update the visual alarm banner and set voice script text
function updateEmergencyBanner(data) {
    const banner = document.getElementById("calamityStatusBanner");
    const header = document.getElementById("calamityBannerHeader");
    const msg = document.getElementById("calamityBannerMessage");

    if (!banner || !header || !msg) return;

    if (data.threat_level.includes("NORMAL")) {
        banner.className = "calamity-banner normal-state";
        header.innerHTML = `
            <span class="material-symbols-outlined text-4xl" style="color: #166534;">check_circle</span>
            <span>🟢 CROP CONDITIONS NORMAL</span>
        `;
        msg.innerText = data.message;
    } else {
        banner.className = "calamity-banner";
        header.innerHTML = `
            <span class="material-symbols-outlined text-4xl" style="color: #b91c1c;">warning</span>
            <span style="color: #991b1b; font-weight: 800;">${data.threat_level}</span>
        `;
        msg.innerHTML = `
            <strong>${data.message}</strong><br/>
            🌾 URGENT ACTION: ${data.action_required}
        `;
    }

    // Set voice advisory text
    if (window.setVoiceScript) {
        window.setVoiceScript(data.voice_script);
    }
}

// Core streaming crop protection guidance activator - Uses ALL APIs (OpenWeather, IBM Quantum, Protein Discovery, Gemini RAG, Voice)
function activateCropProtectionGuidance() {
    const btn = document.getElementById("activateGuidanceBtn");
    const placeholder = document.getElementById("streamPlaceholder");
    const content = document.getElementById("streamContent");

    const resultCropHeader = document.getElementById("resultCropHeader");
    const proteinNameLabel = document.getElementById("proteinNameLabel");
    const proteinDeliveryLabel = document.getElementById("proteinDeliveryLabel");
    const proteinEnergyLabel = document.getElementById("proteinEnergyLabel");
    const proteinStabilityLabel = document.getElementById("proteinStabilityLabel");
    const proteinSequenceLabel = document.getElementById("proteinSequenceLabel");
    const actionStepsList = document.getElementById("actionStepsList");
    const streamStatusBadge = document.getElementById("streamStatusBadge");

    if (!btn || !placeholder || !content) return;

    // Reset UI
    placeholder.style.display = "none";
    content.style.display = "block";
    
    btn.innerHTML = `<span class="material-symbols-outlined text-2xl spin">sync</span> <span>QUERYING IBM QUANTUM & GEMINI AI...</span>`;
    btn.disabled = true;

    if (streamStatusBadge) {
        streamStatusBadge.innerText = "CONNECTING ALL APIs...";
        streamStatusBadge.style.background = "rgba(245, 158, 11, 0.15)";
        streamStatusBadge.style.color = "#d97706";
    }

    // 1. Call IBM Quantum VQE API Endpoint `/api/quantum/stability`
    fetch(`http://127.0.0.1:8001/api/quantum/stability?protein_id=${encodeURIComponent(selectedCrop + '_HSP90')}&temp=${currentTemperature}`)
        .then(res => res.json())
        .then(quantum => {
            console.log("IBM Quantum VQE Ground Energy:", quantum);
            if (proteinEnergyLabel && quantum.ground_state_energy_kcal_mol !== undefined) {
                proteinEnergyLabel.innerText = `${quantum.ground_state_energy_kcal_mol} kcal/mol`;
            }
            if (proteinStabilityLabel && quantum.quantum_fidelity) {
                proteinStabilityLabel.innerText = `${(quantum.quantum_fidelity * 100).toFixed(1)}% Fidelity (${quantum.backend || 'IBM Quantum'})`;
            }
        })
        .catch(e => console.warn("Quantum API warning:", e));

    // 2. Call Protein Discovery Module API `/api/proteins/discover`
    fetch(`http://127.0.0.1:8001/api/proteins/discover?temp=${currentTemperature}`)
        .then(res => res.json())
        .then(discovery => {
            console.log("Protein Discovery Candidates:", discovery);
        })
        .catch(e => console.warn("Protein Discovery API warning:", e));

    // 3. Connect Real-time Gemini 1.5 Flash + LangChain SSE Stream `/api/ai/protect-crop-stream`
    if (eventSource) {
        eventSource.close();
    }

    const streamUrl = `http://127.0.0.1:8001/api/ai/protect-crop-stream?crop=${encodeURIComponent(selectedCrop)}&temp=${currentTemperature}&stress=${encodeURIComponent(selectedStress)}`;
    
    try {
        eventSource = new EventSource(streamUrl);

        eventSource.onmessage = function(e) {
            if (e.data === "[DONE]") {
                eventSource.close();
                if (streamStatusBadge) {
                    streamStatusBadge.innerText = "ALL APIs SYNCED ✓";
                    streamStatusBadge.style.background = "rgba(16, 185, 129, 0.15)";
                    streamStatusBadge.style.color = "#047857";
                }
                btn.innerHTML = `<span>⚡ ACTIVATE CROP PROTECTION GUIDANCE</span>`;
                btn.disabled = false;
                return;
            }

            try {
                const data = JSON.parse(e.data);
                
                if (resultCropHeader) resultCropHeader.innerText = `${selectedCrop.toUpperCase()} PROTECTION BLUEPRINT`;
                if (proteinNameLabel) proteinNameLabel.innerText = `Target Protein Chaperone: ${data.target_protein || 'Detecting...'}`;
                if (proteinDeliveryLabel) proteinDeliveryLabel.innerText = `Recommended Application: ${data.delivery_system || 'Analyzing...'}`;
                
                if (data.vqe_ground_state_energy !== undefined && proteinEnergyLabel) {
                    proteinEnergyLabel.innerText = `${data.vqe_ground_state_energy} kcal/mol`;
                }

                if (data.sequence && proteinSequenceLabel) {
                    proteinSequenceLabel.innerText = data.sequence;
                }

                // Render action checklist cards
                if (actionStepsList && Array.isArray(data.action_plan)) {
                    actionStepsList.innerHTML = "";
                    data.action_plan.forEach((step, idx) => {
                        const stepDiv = document.createElement("div");
                        stepDiv.className = "action-step";
                        stepDiv.innerHTML = `
                            <span class="action-step-num">${idx + 1}</span>
                            <span>${step}</span>
                        `;
                        actionStepsList.appendChild(stepDiv);
                    });
                }
            } catch (err) {
                console.warn("Error parsing SSE chunk data:", err);
            }
        };

        eventSource.onerror = function(err) {
            console.error("SSE EventSource connection fallback:", err);
            eventSource.close();
            fallbackStaticCheck();
        };

    } catch (err) {
        console.error("Failed to initialize SSE EventSource:", err);
        fallbackStaticCheck();
    }
}

// Fallback static call if stream closes
function fallbackStaticCheck() {
    const btn = document.getElementById("activateGuidanceBtn");
    const proteinNameLabel = document.getElementById("proteinNameLabel");
    const proteinDeliveryLabel = document.getElementById("proteinDeliveryLabel");
    const proteinEnergyLabel = document.getElementById("proteinEnergyLabel");
    const proteinSequenceLabel = document.getElementById("proteinSequenceLabel");
    const actionStepsList = document.getElementById("actionStepsList");
    const streamStatusBadge = document.getElementById("streamStatusBadge");

    fetch(`http://127.0.0.1:8001/api/ai/protect-crop?crop=${encodeURIComponent(selectedCrop)}&temp=${currentTemperature}&stress=${selectedStress}`)
        .then(res => res.json())
        .then(data => {
            const bp = data.protein_synthesis_blueprint;
            const plan = data.farmer_protection_plan;

            if (proteinNameLabel) proteinNameLabel.innerText = `Target Protein Chaperone: ${bp.target_protein_name}`;
            if (proteinDeliveryLabel) proteinDeliveryLabel.innerText = `Recommended Application: ${bp.delivery_system}`;
            if (proteinEnergyLabel) proteinEnergyLabel.innerText = bp.quantum_vqe_ground_state_energy;
            if (proteinSequenceLabel) proteinSequenceLabel.innerText = bp.mrna_codon_encoding || bp.mRNA_encoding_snippet || bp.full_amino_acid_sequence || "AUGGCGAAAGCGGCGGCGAUCGGUAUCGAU...";
            
            if (actionStepsList) {
                actionStepsList.innerHTML = `
                    <div class="action-step"><span class="action-step-num">1</span><span>${plan.immediate_action}</span></div>
                    <div class="action-step"><span class="action-step-num">2</span><span>Deploy seed coating delivery formulations.</span></div>
                `;
            }

            if (streamStatusBadge) {
                streamStatusBadge.innerText = "STATIC ADVISORY SYNCED";
                streamStatusBadge.style.background = "rgba(16, 185, 129, 0.15)";
                streamStatusBadge.style.color = "#047857";
            }
        })
        .finally(() => {
            if (btn) {
                btn.innerHTML = `<span>⚡ ACTIVATE CROP PROTECTION GUIDANCE</span>`;
                btn.disabled = false;
            }
        });
}

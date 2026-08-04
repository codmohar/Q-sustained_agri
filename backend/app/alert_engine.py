# alert_engine.py - Weather and calamity monitoring logic for crops

class CalamityAlertEngine:
    def __init__(self):
        # Default safety thresholds for crops
        self.crop_thresholds = {
            "wheat": {
                "max_temp": 35.0,  # Celsius
                "min_temp": 2.0,
                "drought_tolerance": 70.0,
                "salinity_limit": 6.0,  # dS/m
            },
            "rice": {
                "max_temp": 36.0,
                "min_temp": 10.0,
                "drought_tolerance": 50.0,
                "salinity_limit": 4.0,
            },
            "corn": {
                "max_temp": 38.0,
                "min_temp": 8.0,
                "drought_tolerance": 60.0,
                "salinity_limit": 5.0,
            },
            "maize": {
                "max_temp": 38.0,
                "min_temp": 8.0,
                "drought_tolerance": 60.0,
                "salinity_limit": 5.0,
            },
            "cotton": {
                "max_temp": 40.0,
                "min_temp": 12.0,
                "drought_tolerance": 80.0,
                "salinity_limit": 8.0,
            },
            "sugarcane": {
                "max_temp": 39.0,
                "min_temp": 15.0,
                "drought_tolerance": 65.0,
                "salinity_limit": 5.5,
            },
            "mustard": {
                "max_temp": 32.0,
                "min_temp": -1.0,
                "drought_tolerance": 75.0,
                "salinity_limit": 7.0,
            }
        }

    def evaluate_alerts(self, location: str, crop: str, current_temp: float, stress_type: str = "normal") -> dict:
        crop_key = crop.lower().strip()
        # Fallback to wheat thresholds if unknown crop
        thresholds = self.crop_thresholds.get(crop_key, self.crop_thresholds["wheat"])

        alerts = []
        threat_level = "🟢 NORMAL"
        status_color = "#15803d"
        message = f"Weather conditions in {location} are favorable for {crop}."
        action = "No emergency action required."
        voice_script = f"Weather is normal in your village of {location}. Your {crop} crop is safe."

        # Evaluate against simulated or real stress types
        if stress_type == "heatwave" or current_temp >= thresholds["max_temp"]:
            threat_level = "🔴 EMERGENCY HEATWAVE ALERT"
            status_color = "#b91c1c"
            alerts.append("Extreme Heatwave")
            message = f"Dangerous heat levels detected in {location} ({current_temp}°C) exceeding safety limit for {crop}."
            action = f"Apply protective protein chaperone spray immediately to your {crop} fields. Irrigate before 10 AM."
            voice_script = f"Attention farmers in {location}: An extreme heat warning has been triggered for your {crop}. Water your crops immediately and apply protective heat-resistant protein spray."

        elif stress_type == "drought":
            threat_level = "🔴 EMERGENCY SEVERE DROUGHT"
            status_color = "#b45309"
            alerts.append("Severe Drought")
            message = f"Critical soil moisture depletion detected in {location} fields."
            action = f"Apply osmo-protectant foliage spray and activate emergency drip irrigation systems for {crop}."
            voice_script = f"Attention: Severe drought alert in {location}. Soil moisture is critically low. Apply osmo-protectant foliage spray to protect {crop}."

        elif stress_type == "salinity":
            threat_level = "🔴 EMERGENCY SALINITY SPIKE"
            status_color = "#7c3aed"
            alerts.append("Soil Salinity Intrusion")
            message = f"Salt levels in soil/water are too high for sustainable {crop} cultivation in {location}."
            action = f"Flush the topsoil with clean water. Apply root-shielding protein chaperones (HSP90 / AQP1)."
            voice_script = f"Salinity alert in {location}. Salt levels are too high. Apply root-protecting proteins to guard {crop} roots."

        elif stress_type == "frost" or current_temp <= thresholds["min_temp"]:
            threat_level = "🔴 EMERGENCY SUDDEN FROST"
            status_color = "#2563eb"
            alerts.append("Sudden Frost & Freeze")
            message = f"Temperature dropped to {current_temp}°C in {location}, risking immediate frost bite on {crop} tissue."
            action = f"Utilize crop covers and apply anti-freeze thermal protein spray to save your crops."
            voice_script = f"Frost alert. Temperatures have dropped dangerously low in {location}. Use crop covers and apply thermal anti-freeze spray to {crop}."

        elif current_temp >= 40.0:
            threat_level = "🔴 EMERGENCY EXTREME HEATWAVE"
            status_color = "#b91c1c"
            alerts.append("Extreme Heatwave")
            message = f"Critical heat calamity detected: {current_temp}°C in {location}."
            action = f"Foliar spray molecular heat shock proteins immediately. Cease field operations in midday sun."
            voice_script = f"Calamity heatwave alert. Temperature is {current_temp} degrees. Apply heat shock proteins to save {crop} fields."

        return {
            "location": location,
            "crop": crop,
            "temperature_c": current_temp,
            "stress_type": stress_type,
            "threat_level": threat_level,
            "status_color": status_color,
            "alerts": alerts,
            "message": message,
            "action_required": action,
            "voice_script": voice_script
        }

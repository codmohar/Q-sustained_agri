
import json
import threading
import time
from pathlib import Path
from typing import Any
from backend.app.core.services import (
    CacheService,
    WeatherService,
    NasaService,
    SoilService,
    ProteinService,
    AlertRecommendationService,
    REGIONS,
)

# Initialize service instances
cache_service = CacheService()
weather_service = WeatherService(cache_service)
nasa_service = NasaService(cache_service)
soil_service = SoilService(cache_service)
protein_service = ProteinService(cache_service)
advisory_service = AlertRecommendationService(
    weather_service,
    soil_service,
    nasa_service,
    protein_service
)

def load_live_dashboard_data() -> dict[str, Any]:
    """Generates the live dashboard operations payload."""
    data = advisory_service.get_advisory_payload()
    data.setdefault("meta", {})
    
    # Check if WebSocket server thread is running
    ws_active = any(t.name == "WebSocketServer" for t in threading.enumerate())
    ws_status = "Operational" if ws_active else "Offline"

    # System health integrations checks
    health_services = [
        {"label": "Backend Status", "value": "Operational"},
        {"label": "Database Status", "value": cache_service.get_status()},
        {"label": "Weather Service", "value": weather_service.status},
        {"label": "NASA Service", "value": nasa_service.status},
        {"label": "Soil Service", "value": soil_service.status},
        {"label": "Protein Service", "value": protein_service.status},
        {"label": "AI Status", "value": "Operational"},
        {"label": "WebSocket Status", "value": ws_status}
    ]
    data["systemHealth"] = health_services
    return data

def dashboard_payload(sample_file: Path) -> dict[str, Any]:
    return load_live_dashboard_data()

def dashboard_summary_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "summary": data.get("summary", {}),
    }

def dashboard_climate_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "climateSummary": data.get("climateSummary", []),
        "selectedRegion": data.get("selectedRegion", {}),
    }

def dashboard_map_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "map": data.get("map", {}),
        "selectedRegion": data.get("selectedRegion", {}),
        "riskLevels": data.get("riskLevels", []),
    }

def dashboard_alerts_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "activeAlerts": data.get("activeAlerts", []),
    }

def dashboard_notifications_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "notifications": data.get("notifications", []),
    }

def dashboard_recommendations_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "recommendations": data.get("recommendations", []),
    }

def dashboard_devices_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "devices": data.get("devices", []),
    }

def dashboard_system_health_payload(sample_file: Path) -> dict[str, Any]:
    data = load_live_dashboard_data()
    return {
        "meta": data["meta"],
        "systemHealth": data.get("systemHealth", []),
    }

def dashboard_region_payload(sample_file: Path, region_id: str) -> dict[str, Any]:
    data = load_live_dashboard_data()
    regions = data.get("map", {}).get("locations", [])
    region = next((item for item in regions if str(item.get("id")) == str(region_id)), None)

    return {
        "meta": data["meta"],
        "selectedRegion": region or {},
    }


# ──────────────────────────────────────────────────────────────────────────────
# Regional Climate Monitoring – /api/regions/* endpoints
# ──────────────────────────────────────────────────────────────────────────────

def regions_list_payload() -> dict[str, Any]:
    """Returns a summary card for every monitored district."""
    data = load_live_dashboard_data()
    locations = data.get("map", {}).get("locations", [])
    cards = []
    for loc in locations:
        # Derive rain forecast probability from humidity level
        humidity_val = int(str(loc.get("humidity", "50%")).replace("%", "").strip())
        rain_pct = min(95, max(5, humidity_val - 10))
        cards.append({
            "id": loc["id"],
            "name": loc["label"],
            "temperature": loc.get("temperature", "—"),
            "humidity": loc.get("humidity", "—"),
            "soilMoisture": loc.get("soilMoisture", "—"),
            "rainForecast": f"{rain_pct}%",
            "riskLevel": loc.get("currentRisk", "Low"),
            "predictedRisk": loc.get("predictedRisk", "Low"),
            "recommendedCrop": loc.get("recommendedCrop", "—"),
            "suggestedAction": loc.get("suggestedAction", "—"),
            "description": loc.get("description", "—"),
            "coords": loc.get("coords", "—"),
        })
    return {"regions": cards, "count": len(cards), "lastSync": time.strftime("%H:%M IST")}


def region_detail_payload(region_id: str) -> dict[str, Any]:
    """Returns full detail for a single district."""
    data = load_live_dashboard_data()
    locations = data.get("map", {}).get("locations", [])
    region = next((r for r in locations if r["id"] == region_id), None)
    if not region:
        return {"error": f"Region '{region_id}' not found"}
    return {"region": region}


def region_weather_payload(region_id: str) -> dict[str, Any]:
    """Returns live weather data for a district."""
    r_info = REGIONS.get(region_id)
    if not r_info:
        return {"error": f"Region '{region_id}' not found"}
    cache = CacheService()
    ws = WeatherService(cache)
    w = ws.get_weather(r_info["lat"], r_info["lon"], region_id)
    return {"regionId": region_id, "weather": w}


def region_soil_payload(region_id: str) -> dict[str, Any]:
    """Returns soil properties for a district."""
    r_info = REGIONS.get(region_id)
    if not r_info:
        return {"error": f"Region '{region_id}' not found"}
    cache = CacheService()
    ss = SoilService(cache)
    s = ss.get_soil_properties(r_info["lat"], r_info["lon"], region_id)
    return {"regionId": region_id, "soil": s}


def region_forecast_payload(region_id: str) -> dict[str, Any]:
    """Returns forecast and NASA data for a district."""
    r_info = REGIONS.get(region_id)
    if not r_info:
        return {"error": f"Region '{region_id}' not found"}
    cache = CacheService()
    ns = NasaService(cache)
    n = ns.get_nasa_data(r_info["lat"], r_info["lon"], region_id)
    return {"regionId": region_id, "forecast": n}


def region_alerts_payload(region_id: str) -> dict[str, Any]:
    """Returns active climate events/alerts for a district."""
    data = load_live_dashboard_data()
    all_alerts = data.get("activeAlerts", [])
    district_alerts = [a for a in all_alerts if a.get("district", "").lower() == region_id.lower()
                       or a.get("district", "") == "All Districts"]
    events = []
    for a in district_alerts:
        events.append({
            "district": a.get("district", region_id),
            "condition": a.get("alertType", "General Advisory"),
            "riskLevel": a.get("severity", "Low"),
            "predictedEvent": a.get("alertType", "—"),
            "expectedTime": a.get("expectedTime", "—"),
            "recommendedAction": a.get("recommendedAction", "Monitor closely."),
        })
    return {"regionId": region_id, "events": events}


def region_all_alerts_payload() -> dict[str, Any]:
    """Returns all active climate events across all districts."""
    data = load_live_dashboard_data()
    all_alerts = data.get("activeAlerts", [])
    events = []
    for a in all_alerts:
        events.append({
            "district": a.get("district", "—"),
            "condition": a.get("alertType", "General Advisory"),
            "riskLevel": a.get("severity", "Low"),
            "predictedEvent": a.get("alertType", "—"),
            "expectedTime": a.get("expectedTime", "—"),
            "recommendedAction": a.get("recommendedAction", "Monitor closely."),
        })
    return {"events": events}


def region_recommendations_payload(region_id: str) -> dict[str, Any]:
    """Returns AI crop recommendations for a district."""
    data = load_live_dashboard_data()
    locations = data.get("map", {}).get("locations", [])
    loc = next((r for r in locations if r["id"] == region_id), None)
    if not loc:
        return {"error": f"Region '{region_id}' not found"}
    recommendations = data.get("recommendations", [])
    region_rec = next((r for r in recommendations if r.get("crop") == loc.get("recommendedCrop")), {})
    return {
        "regionId": region_id,
        "insight": region_rec.get("recommendation", f"AI analysis is processing data for {loc['label']}."),
        "confidence": region_rec.get("confidence", 88),
        "recommendedAction": loc.get("suggestedAction", "Monitor and maintain standard protocols."),
        "recommendedCrop": loc.get("recommendedCrop", "—"),
        "predictedRisk": loc.get("predictedRisk", "Low"),
        "reason": region_rec.get("reason", "Based on live climate and soil data."),
    }


def region_satellite_payload(region_id: str) -> dict[str, Any]:
    """Returns NASA satellite/NDVI data for a district."""
    r_info = REGIONS.get(region_id)
    if not r_info:
        return {"error": f"Region '{region_id}' not found"}
    cache = CacheService()
    ns = NasaService(cache)
    n = ns.get_nasa_data(r_info["lat"], r_info["lon"], region_id)
    return {
        "regionId": region_id,
        "ndviStatus": n.get("ndvi_status", "—"),
        "landCover": n.get("land_cover", "—"),
        "solarRadiation": n.get("solar_radiation", "—"),
        "granuleTitle": n.get("granule_title", "—"),
        "granuleDate": n.get("granule_date", "—"),
        "imageCaption": f"MODIS/Terra NDVI composite for {r_info['name']} district, Lat {r_info['lat']}, Lon {r_info['lon']}",
    }

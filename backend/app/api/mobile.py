import json
from pathlib import Path
from typing import Any


def load_mobile_data(sample_file: Path) -> dict[str, Any]:
    with sample_file.open("r", encoding="utf-8") as handle:
        return json.load(handle)


def mobile_payload(sample_file: Path) -> dict[str, Any]:
    data = load_mobile_data(sample_file)
    data.setdefault("meta", {})
    data["meta"]["apiSource"] = str(sample_file)
    return data


def mobile_climate_payload(sample_file: Path) -> dict[str, Any]:
    data = mobile_payload(sample_file)
    return {"meta": data["meta"], "climate": data.get("climate", {})}


def mobile_alerts_payload(sample_file: Path) -> dict[str, Any]:
    data = mobile_payload(sample_file)
    return {"meta": data["meta"], "alerts": data.get("alerts", [])}


def mobile_proteins_payload(sample_file: Path) -> dict[str, Any]:
    data = mobile_payload(sample_file)
    return {"meta": data["meta"], "proteins": data.get("proteins", [])}


def mobile_recommendations_payload(sample_file: Path) -> dict[str, Any]:
    data = mobile_payload(sample_file)
    return {"meta": data["meta"], "recommendations": data.get("recommendations", [])}


def mobile_profile_payload(sample_file: Path) -> dict[str, Any]:
    data = mobile_payload(sample_file)
    return {"meta": data["meta"], "profile": data.get("profile", {})}

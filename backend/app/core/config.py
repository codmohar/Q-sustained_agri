import os
from pathlib import Path


def load_env_file(path: Path) -> None:
    if not path.exists():
        return

    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue

        key, value = line.split("=", 1)
        key = key.strip()
        if not key:
            continue

        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in {'"', "'"}:
            value = value[1:-1]

        os.environ.setdefault(key, value)


REPO_ROOT = Path(__file__).resolve().parents[3]
BACKEND_DIR = REPO_ROOT / "backend"
DATA_DIR = BACKEND_DIR / "data"
SAMPLE_DATA = DATA_DIR / "dashboard-sample.json"
MOBILE_SAMPLE_DATA = DATA_DIR / "mobile-sample.json"
HOST = "127.0.0.1"
PORT = 8001
ENV_FILE = REPO_ROOT / ".env"

load_env_file(ENV_FILE)

OPENWEATHERMAP_API_KEY = os.getenv("OPENWEATHERMAP_API_KEY", "")
EARTHDATA_USERNAME = os.getenv("EARTHDATA_USERNAME", "")
EARTHDATA_PASSWORD = os.getenv("EARTHDATA_PASSWORD", "")
EARTHDATA_TOKEN = os.getenv("EARTHDATA_TOKEN", "")
MONGODB_URI = os.getenv("MONGODB_URI", "")
UNIPROT_API_KEY = os.getenv("UNIPROT_API_KEY", "")
RCSB_API_KEY = os.getenv("RCSB_API_KEY", "")
IBM_QUANTUM_TOKEN = os.getenv("IBM_QUANTUM_TOKEN", "")
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")

API_SECRETS = {
    "OPENWEATHERMAP_API_KEY": OPENWEATHERMAP_API_KEY,
    "EARTHDATA_USERNAME": EARTHDATA_USERNAME,
    "EARTHDATA_PASSWORD": EARTHDATA_PASSWORD,
    "EARTHDATA_TOKEN": EARTHDATA_TOKEN,
    "MONGODB_URI": MONGODB_URI,
    "UNIPROT_API_KEY": UNIPROT_API_KEY,
    "RCSB_API_KEY": RCSB_API_KEY,
    "IBM_QUANTUM_TOKEN": IBM_QUANTUM_TOKEN,
    "GEMINI_API_KEY": GEMINI_API_KEY,
}

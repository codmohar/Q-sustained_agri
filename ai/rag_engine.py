"""
RAG Engine for Sustainable Quantum Crop Engine (QBCRP Platform)
Implements ChromaDB vector database queries for domain-specific agronomy,
heat shock protein sequences, and local soil mitigation data.
"""

import os
from typing import Optional

try:
    import chromadb
    HAS_CHROMADB = True
except ImportError:
    HAS_CHROMADB = False

try:
    from langchain_google_genai import GoogleGenerativeAIEmbeddings
    HAS_LANGCHAIN_EMBEDDINGS = True
except ImportError:
    HAS_LANGCHAIN_EMBEDDINGS = False


DEFAULT_AGRONOMY_KNOWLEDGE = [
    {
        "id": "wheat_heat_hsp90",
        "text": "Wheat (Triticum aestivum) terminal heat stress (>35°C during anthesis) triggers severe thylakoid membrane degradation and Rubisco activase (RCA) inactivation. Exogenous application or genetic activation of Heat Shock Protein 90 (HSP90) and Rubisco Activase Alpha preserves photosynthetic capacity and prevents kernel weight reduction. Recommended irrigation window: 5 AM - 8 AM.",
    },
    {
        "id": "rice_sub1a_heat",
        "text": "Rice (Oryza sativa) heat stress during night hours accelerates respiratory carbon loss. Submergence and heat tolerance gene Sub1A combined with OsHSP70 chaperone synthesis stabilizes cellular membrane integrity and maintains canopy coolness under 38°C+ ambient heat.",
    },
    {
        "id": "maize_drought_pip2",
        "text": "Maize (Zea mays) drought during silking causes severe yield drop. Upregulation of plasma membrane aquaporin PIP2;1 water channel and Late Embryogenesis Abundant 3 (ZmLEA3) protects osmotic potential and preserves pollen viability under low water potential.",
    },
    {
        "id": "cotton_heat_hsp100",
        "text": "Cotton (Gossypium hirsutum) flower bud shedding at >40°C is mitigated by GhHSP100 chaperone and GhAnn1 annoxin protein expression, stabilizing reproductive membrane lipids.",
    },
    {
        "id": "tomato_heat_slhsp21",
        "text": "Tomato (Solanum lycopersicum) pollen sterility >34°C is prevented by chloroplastic small heat shock protein SlHSP21, protecting photosystem II reaction centers under intense solar irradiance.",
    },
    {
        "id": "chickpea_drought_dhn1",
        "text": "Chickpea (Cicer arietinum) dryland drought protection is driven by Dehydrin-1 (CarDHN1) cytosol preservation, holding bound water layer around vital metabolic enzymes.",
    },
    {
        "id": "general_crop_mitigation",
        "text": "Universal crop heatwave emergency protocol: Apply peptide-based foliar spray, drench root zones with humic biostimulants, avoid midday irrigation to prevent thermal shock, and deploy shadow netting where applicable.",
    }
]


def init_chroma_db():
    """Initializes ChromaDB persistent database and seeds default agronomic context."""
    if not HAS_CHROMADB:
        return None

    db_path = os.path.join(os.getcwd(), "chroma_db")
    try:
        client = chromadb.PersistentClient(path=db_path)
        collection = client.get_or_create_collection(name="crop_agronomy_knowledge")

        # Seed collection if empty
        if collection.count() == 0:
            ids = [item["id"] for item in DEFAULT_AGRONOMY_KNOWLEDGE]
            documents = [item["text"] for item in DEFAULT_AGRONOMY_KNOWLEDGE]
            metadatas = [{"source": "QBCRP-Agronomy-V1"} for _ in DEFAULT_AGRONOMY_KNOWLEDGE]
            collection.add(ids=ids, documents=documents, metadatas=metadatas)
        return collection
    except Exception as e:
        print(f"ChromaDB initialization note: {e}")
        return None


# Global collection reference
_collection = None


def get_crop_rag_context(crop: str, stress: str = "heatwave") -> str:
    """
    Queries ChromaDB vector database for domain-specific agronomy,
    heat shock protein sequences, and local soil mitigation data.
    Provides a safety fallback context if ChromaDB query returns empty or is unavailable.
    """
    global _collection
    if _collection is None and HAS_CHROMADB:
        _collection = init_chroma_db()

    crop_clean = crop.strip().lower()
    stress_clean = stress.strip().lower()

    if _collection is not None:
        try:
            results = _collection.query(
                query_texts=[f"{crop_clean} {stress_clean} protein protection agronomy"],
                n_results=2
            )
            if results and results.get("documents") and len(results["documents"][0]) > 0:
                retrieved = " ".join(results["documents"][0])
                if len(retrieved) > 50:
                    return retrieved
        except Exception as e:
            print(f"ChromaDB query fallback: {e}")

    # Fallback safety context matching crop/stress
    for item in DEFAULT_AGRONOMY_KNOWLEDGE:
        if crop_clean in item["id"] or crop_clean in item["text"].lower():
            return item["text"]

    return f"Agronomy Context for {crop} under {stress}: Use thermal chaperone activation (HSP70/HSP90 class), optimize root zone irrigation during early morning, and apply protective peptide sprays to preserve cellular membrane stability."

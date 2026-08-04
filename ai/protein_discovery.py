"""
Protein Discovery Module (Chapter 13 — PRD)
Implements:
- Protein Database & Curation
- Sequence Processing & Physicochemical Profiling
- Protein Classification & Functional Mapping
- Candidate Ranking for Climate Adaptability
- Resilience Score (0 - 100) & Confidence Score (0.00 - 1.00)
"""

import math
import re
from typing import List, Dict, Any


# Pre-populated curated database of agricultural climate-resilient proteins
CURATED_PROTEIN_DATABASE = [
    {
        "id": "HSP70_CROP",
        "name": "Heat Shock Protein 70 (Chaperone)",
        "organism": "Oryza sativa (Rice) / Triticum aestivum (Wheat)",
        "category": "Heat Shock Response",
        "sequence": "MAKAAAIGIDLGTTYSCVGVFQHGKVEIIANDQGNRTTPSYVAFTDTERLIGDAAKNQVAMNPQNTVFDAKRLIGRKFNDPVVQSDMKHWPFKVINGKDKPKIQVEYKGETKFFPEEISSMVLTKMKEIAEAYLGKTVTHAVVTVPAYFNDAQRQATKDAGAIAGLNVLRIINEPTAAAIAYGLDKKGGGEKNILIFDLGGGTFDVSLLTIEDGIFEVKATAGDTHLGGEDFDNRLVNHFMEEFRRKHGKDLSTNPRALRRLRTACERAKRTLSSTAQTTVEIDSLYDGVDFYSTITRARFEELCADLFRSTLEPVEKALRDAKLDKGQIQEIVLVGGSTRIPKIQKLLQDFFNGKELNKSINPDEAVAYGAAVQAAILMGDKSEKVQDLLLLDVAPLSLGLETAGGVMTTLIPRNTTIPTKKEQVFSTYSDNQPGVLIQVYEGERAMTKDNNLLGKFELTGIPPAPRGVPQIEVTFDIDANGILNVSAKDKSTGKENKITITNDKGRLSKEDIERMVQEAEKYKAEDDAQRERVAAKNALENYAFNMKQTIEDEKEKLADKIDSEDKEAIEAAISAIDWLDGNQTAEADEFEDKLKELEAVCNPIITKMYQSAGGMPGGMPGGFPGGGAPAGGGASSGPTIEEVD",
        "optimal_temp_c": 42.0,
        "optimal_ph": 6.8,
        "drought_tolerance": 85.0,
    },
    {
        "id": "RCA_WHEAT",
        "name": "Rubisco Activase Alpha (Photosynthetic Stability)",
        "organism": "Triticum aestivum (Wheat)",
        "category": "Photosynthetic Thermal Resilience",
        "sequence": "MAAAVSTAARGAGRLPVSGRAGGRAAGVALRPAAAAAAAAMDDGAGRAAGAEEDETKQRVDILIKILVDGKSVTIGEDGKVIETSVKDILKGLEVIEGTMPGKLVEVTGDGKIGLVKEDDVTIVKEEQKEQEDKKEKEDKKED",
        "optimal_temp_c": 38.0,
        "optimal_ph": 7.2,
        "drought_tolerance": 78.0,
    },
    {
        "id": "AQP1_MAIZE",
        "name": "Plasma Membrane Aquaporin PIP2;1",
        "organism": "Zea mays (Maize)",
        "category": "Drought & Water Transport",
        "sequence": "MSEPKEEDVRVGANKFPERQPIGTSAQSDKDYYDRPPPAPLFEPGELSSWSFYRAGIAEFVATFLFLYITILTVMGVVRSSNKCATVGGIQIAWAFGGMIFVLVYCTAGISGGHINPAVTFGLFLARKLSLTRAVFYMVAQCLGAICGAGVVKGFMKGSYQNYGGGANVVHGYTKGWGLVIEVIVTFVFVYTVFSATDAKRNARDSHVPILAPLPIGFAVFLVHLATIPITGTGINPARSFGAAVIFNNEKAWDDHWIFWVGPFIGAALAAVYHQIVIRAIPFKSRSQ",
        "optimal_temp_c": 35.0,
        "optimal_ph": 6.5,
        "drought_tolerance": 94.0,
    },
    {
        "id": "LEA1_SORGHUM",
        "name": "Late Embryogenesis Abundant Protein 1",
        "organism": "Sorghum bicolor",
        "category": "Osmotic & Dessication Protection",
        "sequence": "MAQQKNDVKSKAKEAAEKAKETAEKAKETAEKAKEAAEKAKETAEKAKEAAEKAKETAEKAKEAAEKAKETAEKAKETAEKAKEAAEKAKETAEKAKEAAEKAKETAEKAKEAAEKAKETAEKAKEAAEKAKETAEKAKEAAEKAKETAE",
        "optimal_temp_c": 45.0,
        "optimal_ph": 7.0,
        "drought_tolerance": 98.0,
    },
    {
        "id": "OSM1_CHILI",
        "name": "Osmotin-like Protein (Pathogen & Salinity Defense)",
        "organism": "Capsicum annuum (Chili Pepper)",
        "category": "Salinity & Stress Defense",
        "sequence": "ATFDIKNCATYTVWAAASPGGGRRLDRGQTWTLNVPAGTAGARVWARTGCNFDGAGRGKCRTGDCGGQLQCTGWGKPPNTLAEYALNQFSNLDFWDISLVDGFNIPMEFAPTNPSGGKCRAIKCVDNVVNSCPGELRVPVNGGCSNARIFDCRDNGVNYCLNG",
        "optimal_temp_c": 36.0,
        "optimal_ph": 6.2,
        "drought_tolerance": 82.0,
    },
]


class SequenceProcessor:
    """Extracts physicochemical properties from amino acid sequence."""

    HYDROPATHY_SCALE = {
        'A': 1.8, 'R': -4.5, 'N': -3.5, 'D': -3.5, 'C': 2.5, 'Q': -3.5, 'E': -3.5,
        'G': -0.4, 'H': -3.2, 'I': 4.5, 'L': 3.8, 'K': -3.9, 'M': 1.9, 'F': 2.8,
        'P': -1.6, 'S': -0.8, 'T': -0.7, 'W': -0.9, 'Y': -1.3, 'V': 4.2
    }

    MW_TABLE = {
        'A': 89.1, 'R': 174.2, 'N': 132.1, 'D': 133.1, 'C': 121.2, 'Q': 146.2, 'E': 147.1,
        'G': 75.1, 'H': 155.2, 'I': 131.2, 'L': 131.2, 'K': 146.2, 'M': 149.2, 'F': 165.2,
        'P': 115.1, 'S': 105.1, 'T': 119.1, 'W': 204.2, 'Y': 181.2, 'V': 117.1
    }

    @classmethod
    def analyze(cls, sequence: str) -> dict:
        seq = re.sub(r'[^A-Z]', '', sequence.upper())
        if not seq:
            return {"length": 0, "molecular_weight_kDa": 0, "gravy_index": 0, "hydrophobic_pct": 0}

        length = len(seq)
        mw = sum(cls.MW_TABLE.get(aa, 110.0) for aa in seq) / 1000.0  # in kDa
        gravy = sum(cls.HYDROPATHY_SCALE.get(aa, 0.0) for aa in seq) / length
        hydrophobic_count = sum(1 for aa in seq if aa in {'A', 'V', 'I', 'L', 'M', 'F', 'W', 'P'})
        hydrophobic_pct = (hydrophobic_count / length) * 100.0

        return {
            "length": length,
            "molecular_weight_kDa": round(mw, 2),
            "gravy_index": round(gravy, 3),
            "hydrophobic_pct": round(hydrophobic_pct, 1),
            "isoelectric_point_est": round(6.5 + (seq.count('K') + seq.count('R') - seq.count('D') - seq.count('E')) * 0.1, 2)
        }


class ProteinClassifier:
    """Classifies protein functional family and stress adaptation role."""

    @staticmethod
    def classify(protein_data: dict) -> dict:
        name = protein_data.get("name", "").lower()
        cat = protein_data.get("category", "").lower()
        seq = protein_data.get("sequence", "")

        if "hsp" in name or "heat" in cat or "chaperone" in name:
            family = "Chaperone / Thermal Protection"
            primary_stress = "Extreme Heat Stress (>38°C)"
        elif "aquaporin" in name or "pip" in name or "drought" in cat:
            family = "Transmembrane Water Channel"
            primary_stress = "Severe Drought & Water Scarcity"
        elif "lea" in name or "embryogenesis" in cat:
            family = "Hydrophilic Dessication Shield"
            primary_stress = "Dehydration & Salinity"
        elif "rubisco" in name or "photosynthetic" in cat:
            family = "Carbon Fixation Enzyme"
            primary_stress = "Photosynthetic Heat Inhibition"
        else:
            family = "Stress Defense Signaling"
            primary_stress = "General Abiotic Stress"

        return {
            "functional_family": family,
            "primary_stress_target": primary_stress,
            "cellular_localization": "Cytoplasm / Chloroplast / Plasma Membrane",
            "mechanism": "Stabilizes polypeptide folding and prevents thermal aggregation.",
        }


class CandidateRanker:
    """Ranks protein candidates based on environmental stress parameters."""

    @staticmethod
    def calculate_resilience_and_confidence(
        protein: dict, target_temp: float = 38.0, target_drought: float = 80.0
    ) -> dict:
        seq_metrics = SequenceProcessor.analyze(protein["sequence"])
        
        # Temp fit
        temp_diff = abs(target_temp - protein.get("optimal_temp_c", 35.0))
        temp_score = max(0.0, 100.0 - (temp_diff * 4.0))

        # Drought fit
        drought_score = protein.get("drought_tolerance", 75.0)

        # Gravy hydrophobicity adjustment
        hydro_bonus = 5.0 if seq_metrics["gravy_index"] > -0.5 else 0.0

        # Overall Resilience Score (0 - 100)
        resilience_score = min(100.0, round((temp_score * 0.5) + (drought_score * 0.4) + hydro_bonus + 5.0, 1))

        # Confidence Score (0.00 - 1.00)
        # Higher sequence length & optimal match increases confidence
        confidence = min(0.99, round(0.75 + (seq_metrics["length"] / 2000.0) + (resilience_score / 1000.0), 2))

        return {
            "resilience_score": resilience_score,
            "confidence_score": confidence,
            "temp_match_score": round(temp_score, 1),
            "drought_match_score": round(drought_score, 1),
            "physicochemical": seq_metrics
        }

    @classmethod
    def rank_candidates(
        cls, candidates: List[dict], target_temp: float = 38.0, target_drought: float = 80.0
    ) -> List[dict]:
        ranked = []
        for p in candidates:
            scoring = cls.calculate_resilience_and_confidence(p, target_temp, target_drought)
            classification = ProteinClassifier.classify(p)
            entry = {
                **p,
                "classification": classification,
                "metrics": scoring,
            }
            ranked.append(entry)

        # Sort by resilience_score descending
        ranked.sort(key=lambda x: x["metrics"]["resilience_score"], reverse=True)
        for idx, item in enumerate(ranked, 1):
            item["rank"] = idx

        return ranked


class ProteinDiscoveryManager:
    """Main controller for Chapter 13 Protein Discovery Module."""

    def __init__(self):
        self.db = CURATED_PROTEIN_DATABASE

    def discover_proteins(
        self, target_temp: float = 38.0, target_drought: float = 80.0, category: str = None
    ) -> dict:
        candidates = self.db
        if category:
            candidates = [p for p in candidates if category.lower() in p["category"].lower()]

        ranked = CandidateRanker.rank_candidates(candidates, target_temp, target_drought)
        top_candidate = ranked[0] if ranked else None

        return {
            "status": "SUCCESS",
            "chapter": "Chapter 13 — Protein Discovery Module",
            "total_candidates": len(ranked),
            "target_climate_conditions": {
                "target_temperature_c": target_temp,
                "target_drought_index": target_drought,
            },
            "top_candidate": top_candidate["name"] if top_candidate else None,
            "top_resilience_score": top_candidate["metrics"]["resilience_score"] if top_candidate else 0.0,
            "top_confidence_score": top_candidate["metrics"]["confidence_score"] if top_candidate else 0.0,
            "candidates": ranked,
        }

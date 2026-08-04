"""
Quantum Simulation Manager (Chapter 12 — PRD)
Unified end-to-end Quantum Simulation Pipeline for protein bio-climate resilience.
Integrates VQE stability, energy landscapes, quantum workflow, and output interpretation.
"""

from .protein_stability import QuantumProteinStabilityAnalyzer
from .energy_landscape import EnergyLandscapeCalculator
from .workflow import QuantumWorkflowPipeline


class QuantumSimulationManager:
    """
    Main manager for Chapter 12 Quantum Computing pipeline.
    """

    def __init__(self, ibm_token: str = None):
        self.stability_analyzer = QuantumProteinStabilityAnalyzer(ibm_token=ibm_token)
        self.landscape_calculator = EnergyLandscapeCalculator(grid_resolution=10)
        self.workflow_pipeline = QuantumWorkflowPipeline(ibm_token=ibm_token)

    def run_full_simulation(
        self, protein_id: str = "HSP70_CROP", temperature_c: float = 35.0, ph_level: float = 6.8
    ) -> dict:
        """
        Executes complete quantum simulation pipeline:
        1. VQE Ground State & Free Energy
        2. Conformational Energy Landscape
        3. Quantum Job Execution Workflow
        4. Output Interpretation & Resilience Recommendations
        """
        # Step 1: Stability Analysis
        stability_res = self.stability_analyzer.compute_ground_state_energy(
            protein_id=protein_id, temperature_c=temperature_c, ph_level=ph_level
        )

        # Step 2: Energy Landscape
        landscape_res = self.landscape_calculator.generate_surface_grid(
            protein_id=protein_id, temperature_c=temperature_c
        )

        # Step 3: Workflow execution
        job_res = self.workflow_pipeline.execute_job(
            {"num_qubits": 4, "shots": 2048}
        )

        # Step 4: Output Interpretation (PRD Chapter 12 requirements)
        resilience_score = stability_res["stability_score"]
        interpretation = (
            f"Protein {protein_id} exhibits {stability_res['stability_rating']} heat tolerance under "
            f"{temperature_c}°C stress. Ground state energy E_0 = {stability_res['ground_state_energy_kcal_mol']} kcal/mol. "
            f"Thermodynamic activation barrier is {landscape_res['activation_energy_barrier']} kcal/mol, "
            f"indicating high conformational resistance against denaturation."
        )

        recommendation = (
            "Recommended for high-temperature crop breeding."
            if resilience_score >= 70.0
            else "Requires thermal stabilization mutations."
        )

        return {
            "status": "SUCCESS",
            "chapter": "Chapter 12 — Quantum Computing",
            "simulation_id": f"qsim_{protein_id.lower()}_{int(temperature_c)}c",
            "protein_id": protein_id,
            "climate_parameters": {
                "temperature_c": temperature_c,
                "ph_level": ph_level,
            },
            "stability_analysis": stability_res,
            "energy_landscape": landscape_res,
            "quantum_job": job_res,
            "output_interpretation": {
                "summary": interpretation,
                "resilience_score": resilience_score,
                "recommendation": recommendation,
            },
        }

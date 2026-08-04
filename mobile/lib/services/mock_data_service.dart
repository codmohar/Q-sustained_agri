// ============================================================
// QBCRP Mobile App - Mock Data Service
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import '../models/models.dart';

class MockDataService {
  static MockDataService? _instance;
  static MockDataService get instance => _instance ??= MockDataService._();
  MockDataService._();

  static const String backendBaseUrl = String.fromEnvironment(
    'QBCRP_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8001',
  );

  Future<Map<String, dynamic>?>? _cachedRemoteData;

  Future<Map<String, dynamic>?> _fetchRemoteData() async {
    try {
      final response = await http
          .get(Uri.parse('$backendBaseUrl/api/mobile/data'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Fallback to local mock data below.
    }
    return null;
  }

  Future<Map<String, dynamic>?> _remoteData() {
    return _cachedRemoteData ??= _fetchRemoteData();
  }

  // ---- Climate ----
  Future<ClimateData> getClimateData() async {
    final remote = await _remoteData();
    if (remote != null && remote['climate'] is Map<String, dynamic>) {
      return ClimateData.fromJson(Map<String, dynamic>.from(remote['climate'] as Map));
    }

    // Return rich mock data inline (augmented from JSON)
    return ClimateData(
      location: 'New Delhi, India',
      temperature: 38.4,
      humidity: 72.0,
      rainfall: 12.3,
      uvIndex: 8.5,
      windSpeed: 18.2,
      condition: 'Partly Cloudy',
      riskLevel: 'High',
      riskScore: 78,
      hourly: [
        const ClimateHourly(time: '06:00', temperature: 34.1, humidity: 80),
        const ClimateHourly(time: '09:00', temperature: 36.8, humidity: 75),
        const ClimateHourly(time: '12:00', temperature: 38.4, humidity: 72),
        const ClimateHourly(time: '15:00', temperature: 40.2, humidity: 68),
        const ClimateHourly(time: '18:00', temperature: 37.9, humidity: 71),
        const ClimateHourly(time: '21:00', temperature: 34.5, humidity: 78),
      ],
      daily: [
        const ClimateDaily(day: 'Mon', high: 40.2, low: 28.1, condition: 'Sunny',        riskLevel: 'Critical'),
        const ClimateDaily(day: 'Tue', high: 38.5, low: 27.8, condition: 'Partly Cloudy', riskLevel: 'High'),
        const ClimateDaily(day: 'Wed', high: 35.3, low: 26.4, condition: 'Cloudy',        riskLevel: 'Moderate'),
        const ClimateDaily(day: 'Thu', high: 33.1, low: 25.9, condition: 'Rainy',         riskLevel: 'Moderate'),
        const ClimateDaily(day: 'Fri', high: 31.2, low: 24.5, condition: 'Thunderstorm',  riskLevel: 'High'),
        const ClimateDaily(day: 'Sat', high: 29.8, low: 23.2, condition: 'Rainy',         riskLevel: 'Low'),
        const ClimateDaily(day: 'Sun', high: 32.4, low: 24.8, condition: 'Partly Cloudy', riskLevel: 'Moderate'),
      ],
    );
  }

  // ---- Alerts ----
  Future<List<AlertItem>> getAlerts() async {
    final remote = await _remoteData();
    if (remote != null && remote['alerts'] is List) {
      return (remote['alerts'] as List<dynamic>)
          .map((e) => AlertItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return [
      AlertItem(
        id: 'alert_001',
        title: 'Extreme Heat Warning',
        description: 'Temperatures expected to exceed 42°C in the next 48 hours. Protein denaturation risk elevated for heat-sensitive crops.',
        severity: 'critical',
        type: 'heat',
        time: '2 hours ago',
        isRead: false,
        location: 'Delhi NCR Region',
        recommendations: [
          'Activate heat stress protocols for greenhouse crops',
          'Increase irrigation frequency by 30%',
          'Apply reflective mulch to reduce soil temperature',
          'Monitor protein biomarkers every 6 hours',
        ],
      ),
      AlertItem(
        id: 'alert_002',
        title: 'Monsoon Flooding Alert',
        description: 'Heavy rainfall predicted: 85mm in 24h. Waterlogging and nutrient leaching expected in low-lying agricultural zones.',
        severity: 'high',
        type: 'flood',
        time: '5 hours ago',
        isRead: false,
        location: 'Punjab, Haryana',
        recommendations: [
          'Clear drainage channels immediately',
          'Elevate seed storage above flood level',
          'Delay fertilizer application by 72 hours',
        ],
      ),
      AlertItem(
        id: 'alert_003',
        title: 'Drought Stress Indicator',
        description: 'Soil moisture at 18% — below optimal threshold (30%). Quantum sensors detecting oxidative stress markers in root zones.',
        severity: 'moderate',
        type: 'drought',
        time: '12 hours ago',
        isRead: true,
        location: 'Rajasthan Border Districts',
        recommendations: [
          'Deploy drip irrigation immediately',
          'Apply osmoprotectants (proline-based)',
          'Reduce nitrogen application to prevent salt stress',
        ],
      ),
      AlertItem(
        id: 'alert_004',
        title: 'Pathogen Risk Elevated',
        description: 'Humidity-temperature combination favorable for fungal pathogen Aspergillus flavus. Aflatoxin contamination risk: HIGH.',
        severity: 'high',
        type: 'pathogen',
        time: '1 day ago',
        isRead: true,
        location: 'Maharashtra',
        recommendations: [
          'Apply biocontrol agents (Trichoderma spp.)',
          'Enhance air circulation in storage facilities',
          'Test grain samples for mycotoxins',
        ],
      ),
      AlertItem(
        id: 'alert_005',
        title: 'UV Index Alert',
        description: 'UV index reaching 11 (Extreme). Increased UV-B radiation linked to DNA damage in sensitive crop species.',
        severity: 'moderate',
        type: 'uv',
        time: '2 days ago',
        isRead: true,
        location: 'All Regions',
        recommendations: [
          'Apply UV-protective horticultural nets',
          'Schedule fieldwork for early morning or evening',
          'Monitor photosynthetic efficiency indicators',
        ],
      ),
    ];
  }

  // ---- Proteins ----
  Future<List<ProteinItem>> getProteins() async {
    final remote = await _remoteData();
    if (remote != null && remote['proteins'] is List) {
      return (remote['proteins'] as List<dynamic>)
          .map((e) => ProteinItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return [
      ProteinItem(
        id: 'prot_001',
        name: 'RuBisCO (Large Subunit)',
        organism: 'Triticum aestivum (Wheat)',
        function: 'Carbon fixation enzyme — primary target for heat stress in C3 plants',
        stabilityScore: 42.0,
        riskLevel: 'critical',
        structure: 'Hexadecameric (L8S8)',
        climateImpacts: ['Heat denaturation above 35°C', 'Reduced CO₂ affinity under drought', 'Oxidative damage under UV-B'],
        metrics: {'thermal_stability': 42, 'quantum_coherence': 31, 'folding_efficiency': 58, 'climate_resilience': 29},
      ),
      ProteinItem(
        id: 'prot_002',
        name: 'HSP70 (Heat Shock Protein)',
        organism: 'Zea mays (Maize)',
        function: 'Molecular chaperone — prevents protein aggregation under heat stress',
        stabilityScore: 87.0,
        riskLevel: 'low',
        structure: 'Monomeric, 70 kDa',
        climateImpacts: ['Upregulated under heat stress', 'Protects ribosomal proteins', 'Quantum tunneling in ATP hydrolysis'],
        metrics: {'thermal_stability': 87, 'quantum_coherence': 72, 'folding_efficiency': 91, 'climate_resilience': 84},
      ),
      ProteinItem(
        id: 'prot_003',
        name: 'Ferredoxin-NADP+ Reductase',
        organism: 'Oryza sativa (Rice)',
        function: 'Electron transfer in photosynthetic light reactions',
        stabilityScore: 63.0,
        riskLevel: 'moderate',
        structure: 'FAD-containing monomer, 35 kDa',
        climateImpacts: ['Flood stress reduces electron transfer', 'Altered redox state under drought', 'Temperature-sensitive FAD binding'],
        metrics: {'thermal_stability': 63, 'quantum_coherence': 68, 'folding_efficiency': 74, 'climate_resilience': 61},
      ),
      ProteinItem(
        id: 'prot_004',
        name: 'ABA Receptor (PYR1)',
        organism: 'Arabidopsis thaliana',
        function: 'Abscisic acid signaling — drought and stress response regulator',
        stabilityScore: 76.0,
        riskLevel: 'low',
        structure: 'Homodimeric, START domain',
        climateImpacts: ['Regulates stomatal closure under drought', 'Modulates cold acclimation', 'Climate-adaptive signaling hub'],
        metrics: {'thermal_stability': 76, 'quantum_coherence': 65, 'folding_efficiency': 82, 'climate_resilience': 79},
      ),
    ];
  }

  // ---- Recommendations ----
  Future<List<RecommendationItem>> getRecommendations() async {
    final remote = await _remoteData();
    if (remote != null && remote['recommendations'] is List) {
      return (remote['recommendations'] as List<dynamic>)
          .map((e) => RecommendationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return [
      RecommendationItem(
        id: 'rec_001',
        title: 'Deploy Quantum-Enhanced Irrigation Protocol',
        description: 'AI-optimized irrigation scheduling using quantum sensor data and protein stability forecasts.',
        category: 'Water Management',
        priority: 'critical',
        impact: 'Reduce water usage by 35% while maintaining crop yield',
        steps: [
          'Install quantum soil moisture sensors at 15cm depth',
          'Configure AI thresholds: irrigate when moisture < 25%',
          'Enable predictive scheduling based on 7-day climate forecast',
          'Monitor root protein biomarkers weekly',
        ],
        timeframe: 'Immediate (0–48 hours)',
      ),
      RecommendationItem(
        id: 'rec_002',
        title: 'Heat-Resilient Crop Variety Switch',
        description: 'Transition to quantum-selected heat-tolerant cultivars with superior RuBisCO thermal stability.',
        category: 'Crop Management',
        priority: 'high',
        impact: 'Increase yield by 22% under projected 2030 climate conditions',
        steps: [
          'Review quantum genomics database for heat-tolerant varieties',
          'Source certified seeds from approved bio-repositories',
          'Conduct small-scale trial plots (0.5 ha) in hottest zones',
          'Monitor HSP70 expression levels as stress indicator',
        ],
        timeframe: 'Next planting season',
      ),
      RecommendationItem(
        id: 'rec_003',
        title: 'Carbon Sequestration Bio-Char Application',
        description: 'Apply quantum-processed bio-char to enhance soil carbon while improving protein stability.',
        category: 'Soil Management',
        priority: 'medium',
        impact: 'Sequester 2.3 tonnes CO₂/ha annually',
        steps: [
          'Prepare bio-char at 600°C using crop residue',
          'Apply at 3 tonnes/ha before monsoon season',
          'Monitor soil pH and CEC monthly',
          'Track protein stability improvements in treated plots',
        ],
        timeframe: 'Within 2 weeks',
      ),
      RecommendationItem(
        id: 'rec_004',
        title: 'Mycorrhizal Bio-Inoculant Program',
        description: 'Enhance root protein networks with quantum-optimized fungal inoculants for drought resilience.',
        category: 'Biological Enhancement',
        priority: 'medium',
        impact: 'Improve drought tolerance by 40% in treated crops',
        steps: [
          'Select Glomus intraradices strains proven for target crops',
          'Apply at transplanting or seeding (10g/plant)',
          'Maintain soil moisture above 20% for establishment',
          'Avoid fungicide application for 4 weeks post-inoculation',
        ],
        timeframe: 'Next planting cycle',
      ),
    ];
  }

  // ---- User Profile ----
  UserProfile getMockProfile() {
    return const UserProfile(
      id: 'usr_001',
      name: 'Dr. Arjun Sharma',
      email: 'arjun.sharma@qbcrp.org',
      role: 'Senior Climate Scientist',
      organization: 'QBCRP Research Institute',
      location: 'New Delhi, India',
      avatarUrl: '',
      joinDate: 'March 2023',
      stats: {
        'analyses_run': 2847,
        'alerts_resolved': 143,
        'recommendations_applied': 89,
        'co2_saved_tonnes': 47.3,
      },
    );
  }
}

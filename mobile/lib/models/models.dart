// ============================================================
// QBCRP Mobile App - Data Models
// ============================================================

// ---- Climate Data ----
class ClimateData {
  final String location;
  final double temperature;
  final double humidity;
  final double rainfall;
  final double uvIndex;
  final double windSpeed;
  final String condition;
  final String riskLevel;
  final int riskScore;
  final List<ClimateHourly> hourly;
  final List<ClimateDaily> daily;

  const ClimateData({
    required this.location,
    required this.temperature,
    required this.humidity,
    required this.rainfall,
    required this.uvIndex,
    required this.windSpeed,
    required this.condition,
    required this.riskLevel,
    required this.riskScore,
    required this.hourly,
    required this.daily,
  });

  factory ClimateData.fromJson(Map<String, dynamic> json) => ClimateData(
        location: json['location'] ?? '',
        temperature: (json['temperature'] ?? 0).toDouble(),
        humidity: (json['humidity'] ?? 0).toDouble(),
        rainfall: (json['rainfall'] ?? 0).toDouble(),
        uvIndex: (json['uv_index'] ?? 0).toDouble(),
        windSpeed: (json['wind_speed'] ?? 0).toDouble(),
        condition: json['condition'] ?? 'Clear',
        riskLevel: json['risk_level'] ?? 'Low',
        riskScore: (json['risk_score'] ?? 0).toInt(),
        hourly: (json['hourly'] as List<dynamic>? ?? [])
            .map((e) => ClimateHourly.fromJson(e))
            .toList(),
        daily: (json['daily'] as List<dynamic>? ?? [])
            .map((e) => ClimateDaily.fromJson(e))
            .toList(),
      );
}

class ClimateHourly {
  final String time;
  final double temperature;
  final double humidity;
  const ClimateHourly({required this.time, required this.temperature, required this.humidity});
  factory ClimateHourly.fromJson(Map<String, dynamic> json) => ClimateHourly(
        time: json['time'] ?? '',
        temperature: (json['temperature'] ?? 0).toDouble(),
        humidity: (json['humidity'] ?? 0).toDouble(),
      );
}

class ClimateDaily {
  final String day;
  final double high;
  final double low;
  final String condition;
  final String riskLevel;
  const ClimateDaily({required this.day, required this.high, required this.low, required this.condition, required this.riskLevel});
  factory ClimateDaily.fromJson(Map<String, dynamic> json) => ClimateDaily(
        day: json['day'] ?? '',
        high: (json['high'] ?? 0).toDouble(),
        low: (json['low'] ?? 0).toDouble(),
        condition: json['condition'] ?? 'Clear',
        riskLevel: json['risk_level'] ?? 'Low',
      );
}

// ---- Alert ----
class AlertItem {
  final String id;
  final String title;
  final String description;
  final String severity;
  final String type;
  final String time;
  final bool isRead;
  final String location;
  final List<String> recommendations;

  const AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.type,
    required this.time,
    required this.isRead,
    required this.location,
    required this.recommendations,
  });

  factory AlertItem.fromJson(Map<String, dynamic> json) => AlertItem(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        severity: json['severity'] ?? 'low',
        type: json['type'] ?? '',
        time: json['time'] ?? '',
        isRead: json['is_read'] ?? false,
        location: json['location'] ?? '',
        recommendations: List<String>.from(json['recommendations'] ?? []),
      );
}

// ---- Protein ----
class ProteinItem {
  final String id;
  final String name;
  final String organism;
  final String function;
  final double stabilityScore;
  final String riskLevel;
  final String structure;
  final List<String> climateImpacts;
  final Map<String, dynamic> metrics;

  const ProteinItem({
    required this.id,
    required this.name,
    required this.organism,
    required this.function,
    required this.stabilityScore,
    required this.riskLevel,
    required this.structure,
    required this.climateImpacts,
    required this.metrics,
  });

  factory ProteinItem.fromJson(Map<String, dynamic> json) => ProteinItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        organism: json['organism'] ?? '',
        function: json['function'] ?? '',
        stabilityScore: (json['stability_score'] ?? 0).toDouble(),
        riskLevel: json['risk_level'] ?? 'Low',
        structure: json['structure'] ?? '',
        climateImpacts: List<String>.from(json['climate_impacts'] ?? []),
        metrics: Map<String, dynamic>.from(json['metrics'] ?? {}),
      );
}

// ---- Recommendation ----
class RecommendationItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String impact;
  final List<String> steps;
  final String timeframe;

  const RecommendationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.impact,
    required this.steps,
    required this.timeframe,
  });

  factory RecommendationItem.fromJson(Map<String, dynamic> json) => RecommendationItem(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        category: json['category'] ?? '',
        priority: json['priority'] ?? 'medium',
        impact: json['impact'] ?? '',
        steps: List<String>.from(json['steps'] ?? []),
        timeframe: json['timeframe'] ?? '',
      );
}

// ---- User Profile ----
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role;
  final String organization;
  final String location;
  final String avatarUrl;
  final String joinDate;
  final Map<String, dynamic> stats;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.organization,
    required this.location,
    required this.avatarUrl,
    required this.joinDate,
    required this.stats,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? '',
        organization: json['organization'] ?? '',
        location: json['location'] ?? '',
        avatarUrl: json['avatar_url'] ?? '',
        joinDate: json['join_date'] ?? '',
        stats: Map<String, dynamic>.from(json['stats'] ?? {}),
      );
}

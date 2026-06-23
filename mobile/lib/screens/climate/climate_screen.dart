// ============================================================
// QBCRP Mobile App - Climate Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class ClimateScreen extends StatefulWidget {
  const ClimateScreen({super.key});

  @override
  State<ClimateScreen> createState() => _ClimateScreenState();
}

class _ClimateScreenState extends State<ClimateScreen> with SingleTickerProviderStateMixin {
  ClimateData? _data;
  bool _isLoading = true;
  late TabController _tabCtrl;
  int _selectedMetric = 0; // 0=temp, 1=humidity

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final d = await MockDataService.instance.getClimateData();
    if (mounted) setState(() { _data = d; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(
        title: 'Climate Status',
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: QColors.bgCardLight, borderRadius: QRadius.sm_),
            child: Row(children: [
              const Icon(Icons.location_on_outlined, color: QColors.primary, size: 14),
              const SizedBox(width: 4),
              Text('Delhi, IN', style: QTextStyles.small.copyWith(color: QColors.primary)),
            ]),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: QColors.primary))
          : RefreshIndicator(
              onRefresh: _load,
              color: QColors.primary,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildCurrentConditions(),
                  const SizedBox(height: 16),
                  _buildHourlyChart(),
                  const SizedBox(height: 16),
                  _buildDetailedMetrics(),
                  const SizedBox(height: 16),
                  _buildWeeklyForecast(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _buildCurrentConditions() {
    final d = _data!;
    return QGradientCard(
      colors: [const Color(0xFF00D4FF).withOpacity(0.2), QColors.bgCard],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.location, style: QTextStyles.small),
              const SizedBox(height: 4),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${d.temperature.toStringAsFixed(1)}', style: QTextStyles.h1.copyWith(fontSize: 52, color: QColors.primary)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('°C', style: QTextStyles.h3.copyWith(color: QColors.textSecondary)),
                ),
              ]),
              Text(d.condition, style: QTextStyles.bodySecondary),
            ])),
            Column(children: [
              QRiskBadge(level: d.riskLevel),
              const SizedBox(height: 12),
              Icon(_conditionIcon(d.condition), color: QColors.primary, size: 52),
            ]),
          ]),
          const SizedBox(height: 16),
          const Divider(color: QColors.border),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _miniStat(Icons.water_drop_outlined,    '${d.humidity.toStringAsFixed(0)}%', 'Humidity',   QColors.primary),
            _miniStat(Icons.umbrella_outlined,      '${d.rainfall.toStringAsFixed(1)}mm', 'Rainfall',  QColors.info),
            _miniStat(Icons.air,                    '${d.windSpeed.toStringAsFixed(1)}km/h', 'Wind',   QColors.accent),
            _miniStat(Icons.wb_sunny_outlined,      '${d.uvIndex.toStringAsFixed(1)}',  'UV Index',   QColors.warning),
          ]),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String value, String label, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(height: 4),
      Text(value, style: QTextStyles.small.copyWith(color: color, fontWeight: FontWeight.w600)),
      Text(label, style: QTextStyles.caption),
    ]);
  }

  Widget _buildHourlyChart() {
    final d = _data!;
    final spots = d.hourly.asMap().entries.map((e) {
      final val = _selectedMetric == 0 ? e.value.temperature : e.value.humidity;
      return FlSpot(e.key.toDouble(), val);
    }).toList();

    return QCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: QSectionHeader(title: 'Hourly Trend')),
            _metricChip(0, 'Temp', QColors.riskHigh),
            const SizedBox(width: 8),
            _metricChip(1, 'Humidity', QColors.primary),
          ]),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(color: QColors.border, strokeWidth: 0.5),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}', style: QTextStyles.caption),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx >= 0 && idx < d.hourly.length) {
                          return Text(d.hourly[idx].time.substring(0, 5), style: QTextStyles.caption);
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: _selectedMetric == 0 ? QColors.riskHigh : QColors.primary,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          (_selectedMetric == 0 ? QColors.riskHigh : QColors.primary).withOpacity(0.3),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricChip(int idx, String label, Color color) {
    final isActive = _selectedMetric == idx;
    return GestureDetector(
      onTap: () => setState(() => _selectedMetric = idx),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.15) : Colors.transparent,
          borderRadius: QRadius.full_,
          border: Border.all(color: isActive ? color : QColors.border),
        ),
        child: Text(label, style: QTextStyles.caption.copyWith(color: isActive ? color : QColors.textMuted)),
      ),
    );
  }

  Widget _buildDetailedMetrics() {
    final d = _data!;
    final metrics = [
      {'label': 'Feels Like',        'value': '${(d.temperature + 2).toStringAsFixed(1)}°C', 'icon': Icons.thermostat_outlined,   'color': QColors.riskHigh},
      {'label': 'Dew Point',         'value': '${(d.temperature - 8).toStringAsFixed(1)}°C', 'icon': Icons.water_drop,            'color': QColors.primary},
      {'label': 'Pressure',          'value': '1013 hPa',                                    'icon': Icons.compress,              'color': QColors.info},
      {'label': 'Visibility',        'value': '8.5 km',                                      'icon': Icons.visibility_outlined,   'color': QColors.accent},
      {'label': 'Cloud Cover',       'value': '45%',                                         'icon': Icons.cloud_outlined,        'color': QColors.textSecondary},
      {'label': 'Solar Radiation',   'value': '642 W/m²',                                    'icon': Icons.wb_sunny,              'color': QColors.warning},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QSectionHeader(title: 'Detailed Metrics'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
          children: metrics.map((m) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: QColors.bgCard,
              borderRadius: QRadius.md_,
              border: Border.all(color: QColors.border),
            ),
            child: Row(children: [
              Icon(m['icon'] as IconData, color: m['color'] as Color, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(m['value'] as String, style: QTextStyles.small.copyWith(fontWeight: FontWeight.w600)),
                Text(m['label'] as String, style: QTextStyles.caption),
              ])),
            ]),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildWeeklyForecast() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QSectionHeader(title: '7-Day Forecast'),
        const SizedBox(height: 12),
        ..._data!.daily.map((d) {
          final rc = _riskColor(d.riskLevel);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: QColors.bgCard, borderRadius: QRadius.md_, border: Border.all(color: QColors.border)),
            child: Row(children: [
              SizedBox(width: 40, child: Text(d.day, style: QTextStyles.small.copyWith(fontWeight: FontWeight.w600))),
              Icon(_conditionIcon(d.condition), color: rc, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(d.condition, style: QTextStyles.small)),
              QRiskBadge(level: d.riskLevel, showDot: false),
              const SizedBox(width: 12),
              Text('${d.low.toStringAsFixed(0)}° / ${d.high.toStringAsFixed(0)}°', style: QTextStyles.small),
            ]),
          );
        }),
      ],
    );
  }

  Color _riskColor(String level) {
    switch (level.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  IconData _conditionIcon(String c) {
    switch (c.toLowerCase()) {
      case 'sunny':        return Icons.wb_sunny;
      case 'partly cloudy': return Icons.wb_cloudy;
      case 'cloudy':       return Icons.cloud;
      case 'rainy':        return Icons.grain;
      case 'thunderstorm': return Icons.thunderstorm;
      default:             return Icons.wb_sunny_outlined;
    }
  }
}

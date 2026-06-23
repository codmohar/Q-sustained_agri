// ============================================================
// QBCRP Mobile App - Reports Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedPeriod = 'Week';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(
        title: 'Reports & Analytics',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.download_outlined, color: QColors.textSecondary, size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Period selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: ['Week', 'Month', 'Quarter', 'Year'].map((p) {
                final isActive = _selectedPeriod == p;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPeriod = p),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isActive ? QColors.primary.withOpacity(0.15) : QColors.bgCard,
                        borderRadius: QRadius.sm_,
                        border: Border.all(color: isActive ? QColors.primary : QColors.border),
                      ),
                      child: Text(p, textAlign: TextAlign.center, style: QTextStyles.caption.copyWith(
                        color: isActive ? QColors.primary : QColors.textSecondary,
                      )),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: QColors.bgCard, borderRadius: QRadius.sm_, border: Border.all(color: QColors.border)),
            child: TabBar(
              controller: _tabCtrl,
              labelColor: QColors.primary,
              unselectedLabelColor: QColors.textSecondary,
              indicator: BoxDecoration(
                color: QColors.primary.withOpacity(0.15),
                borderRadius: QRadius.sm_,
              ),
              labelStyle: QTextStyles.small.copyWith(fontWeight: FontWeight.w600),
              tabs: const [Tab(text: 'Climate'), Tab(text: 'Protein'), Tab(text: 'Impact')],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildClimateReport(),
                _buildProteinReport(),
                _buildImpactReport(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClimateReport() {
    final temps = [36.2, 37.8, 38.4, 40.1, 38.9, 37.2, 35.8];
    final spots = temps.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // KPI Row
        Row(children: [
          Expanded(child: _kpiCard('Avg Temp', '37.8°C', Icons.thermostat, QColors.riskHigh, '+2.1°C')),
          const SizedBox(width: 12),
          Expanded(child: _kpiCard('Max Risk', '78/100', Icons.radar, QColors.riskCritical, 'Thu')),
          const SizedBox(width: 12),
          Expanded(child: _kpiCard('Alerts', '12', Icons.notifications, QColors.warning, '5 new')),
        ]),

        const SizedBox(height: 16),

        QCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            QSectionHeader(title: 'Temperature Trend (°C)'),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: LineChart(LineChartData(
                gridData: FlGridData(drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: QColors.border, strokeWidth: 0.5)),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true, reservedSize: 24,
                    getTitlesWidget: (v, _) => Text(v.toInt() < days.length ? days[v.toInt()] : '', style: QTextStyles.caption),
                  )),
                  leftTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true, reservedSize: 36,
                    getTitlesWidget: (v, _) => Text('${v.toInt()}°', style: QTextStyles.caption),
                  )),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minY: 30, maxY: 45,
                lineBarsData: [LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: QColors.riskHigh,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(show: true, gradient: LinearGradient(
                    colors: [QColors.riskHigh.withOpacity(0.25), Colors.transparent],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  )),
                )],
              )),
            ),
          ]),
        ),

        const SizedBox(height: 16),

        QCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            QSectionHeader(title: 'Risk Distribution'),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: PieChart(PieChartData(
                sections: [
                  PieChartSectionData(value: 15, color: QColors.riskCritical, title: '15%', radius: 50, titleStyle: QTextStyles.caption.copyWith(color: Colors.white)),
                  PieChartSectionData(value: 30, color: QColors.riskHigh,     title: '30%', radius: 50, titleStyle: QTextStyles.caption.copyWith(color: Colors.white)),
                  PieChartSectionData(value: 35, color: QColors.riskModerate, title: '35%', radius: 50, titleStyle: QTextStyles.caption.copyWith(color: Colors.white)),
                  PieChartSectionData(value: 20, color: QColors.riskLow,      title: '20%', radius: 50, titleStyle: QTextStyles.caption.copyWith(color: Colors.white)),
                ],
                centerSpaceRadius: 30,
                sectionsSpace: 2,
              )),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 16, runSpacing: 8, children: [
              _legend('Critical', QColors.riskCritical),
              _legend('High', QColors.riskHigh),
              _legend('Moderate', QColors.riskModerate),
              _legend('Low', QColors.riskLow),
            ]),
          ]),
        ),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildProteinReport() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Expanded(child: _kpiCard('Analyzed', '4', Icons.biotech, QColors.secondary, 'proteins')),
          const SizedBox(width: 12),
          Expanded(child: _kpiCard('Avg Stability', '67%', Icons.analytics, QColors.primary, 'overall')),
          const SizedBox(width: 12),
          Expanded(child: _kpiCard('At Risk', '1', Icons.warning, QColors.riskCritical, 'RuBisCO')),
        ]),

        const SizedBox(height: 16),

        QCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            QSectionHeader(title: 'Stability Comparison'),
            const SizedBox(height: 16),
            ...[ ('RuBisCO',  42.0, QColors.riskCritical),
                 ('HSP70',    87.0, QColors.riskLow),
                 ('FNR',      63.0, QColors.riskModerate),
                 ('PYR1',     76.0, QColors.riskLow),
            ].map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(e.$1, style: QTextStyles.small)),
                  Text('${e.$2.toStringAsFixed(0)}%', style: QTextStyles.small.copyWith(color: e.$3, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 4),
                QProgressBar(value: e.$2 / 100, color: e.$3),
              ]),
            )),
          ]),
        ),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildImpactReport() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Expanded(child: _kpiCard('CO₂ Saved', '47.3t', Icons.eco, QColors.accent, 'this year')),
          const SizedBox(width: 12),
          Expanded(child: _kpiCard('Water Saved', '12,400L', Icons.water_drop, QColors.primary, 'per ha')),
          const SizedBox(width: 12),
          Expanded(child: _kpiCard('Yield Gain', '+18%', Icons.trending_up, QColors.riskLow, 'avg')),
        ]),

        const SizedBox(height: 16),

        QCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            QSectionHeader(title: 'Sustainability Metrics'),
            const SizedBox(height: 16),
            ...[
              ('Carbon Footprint Reduction', 0.72, QColors.accent),
              ('Water Efficiency',           0.85, QColors.primary),
              ('Biodiversity Score',         0.61, QColors.secondary),
              ('Soil Health Index',          0.78, QColors.riskLow),
              ('Resilience Rating',          0.67, QColors.warning),
            ].map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(e.$1, style: QTextStyles.small)),
                  Text('${(e.$2 * 100).toStringAsFixed(0)}%', style: QTextStyles.small.copyWith(color: e.$3, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 6),
                QProgressBar(value: e.$2, color: e.$3, height: 8),
              ]),
            )),
          ]),
        ),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color, String sub) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: QColors.bgCard,
        borderRadius: QRadius.md_,
        border: Border.all(color: QColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 8),
        Text(value, style: QTextStyles.h4.copyWith(color: color)),
        Text(title, style: QTextStyles.caption),
        Text(sub, style: QTextStyles.caption.copyWith(color: QColors.textMuted)),
      ]),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: QTextStyles.caption),
    ]);
  }
}

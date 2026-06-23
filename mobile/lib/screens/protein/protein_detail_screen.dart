// ============================================================
// QBCRP Mobile App - Protein Detail Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class ProteinDetailScreen extends StatefulWidget {
  final String id;
  const ProteinDetailScreen({super.key, required this.id});

  @override
  State<ProteinDetailScreen> createState() => _ProteinDetailScreenState();
}

class _ProteinDetailScreenState extends State<ProteinDetailScreen> {
  ProteinItem? _protein;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await MockDataService.instance.getProteins();
    if (mounted) {
      setState(() => _protein = all.firstWhere((p) => p.id == widget.id, orElse: () => all.first));
    }
  }

  Color _riskColor(String r) {
    switch (r.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'Protein Details', showBack: true),
      body: _protein == null
          ? const Center(child: CircularProgressIndicator(color: QColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  QCard(
                    gradient: LinearGradient(
                      colors: [QColors.secondary.withOpacity(0.15), QColors.bgCard],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderColor: QColors.secondary.withOpacity(0.3),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: QColors.secondary.withOpacity(0.2), borderRadius: QRadius.md_),
                          child: const Icon(Icons.biotech, color: QColors.secondary, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_protein!.name, style: QTextStyles.h3),
                          Text(_protein!.organism, style: QTextStyles.small.copyWith(color: QColors.primary)),
                        ])),
                        QRiskBadge(level: _protein!.riskLevel),
                      ]),
                      const SizedBox(height: 16),
                      Text('Function', style: QTextStyles.label),
                      const SizedBox(height: 6),
                      Text(_protein!.function, style: QTextStyles.bodySecondary.copyWith(height: 1.6)),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // Metrics radar-style (using bar chart)
                  QCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.analytics_outlined, color: QColors.primary, size: 18),
                        const SizedBox(width: 8),
                        Text('Performance Metrics', style: QTextStyles.h4),
                      ]),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 180,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: 100,
                            barTouchData: BarTouchData(enabled: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  const labels = ['Thermal', 'Quantum', 'Folding', 'Resilience'];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(v.toInt() < labels.length ? labels[v.toInt()] : '',
                                        style: QTextStyles.caption.copyWith(fontSize: 9), textAlign: TextAlign.center),
                                  );
                                },
                                reservedSize: 28,
                              )),
                              leftTitles: AxisTitles(sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (v, _) => Text('${v.toInt()}', style: QTextStyles.caption),
                              )),
                              topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) => FlLine(color: QColors.border, strokeWidth: 0.5),
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: _protein!.metrics.entries.toList().asMap().entries.map((e) {
                              final colors = [QColors.riskHigh, QColors.secondary, QColors.accent, QColors.primary];
                              return BarChartGroupData(
                                x: e.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: (e.value.value as num).toDouble(),
                                    color: colors[e.key % colors.length],
                                    width: 28,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // Climate impacts
                  QCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.cloud_outlined, color: QColors.warning, size: 18),
                        const SizedBox(width: 8),
                        Text('Climate Impact Factors', style: QTextStyles.h4),
                      ]),
                      const SizedBox(height: 12),
                      ..._protein!.climateImpacts.map((ci) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 6, height: 6, margin: const EdgeInsets.only(top: 6, right: 10),
                            decoration: BoxDecoration(color: QColors.warning, shape: BoxShape.circle),
                          ),
                          Expanded(child: Text(ci, style: QTextStyles.bodySecondary)),
                        ]),
                      )),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // Structure info
                  QCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.view_in_ar_outlined, color: QColors.secondary, size: 18),
                        const SizedBox(width: 8),
                        Text('Structural Details', style: QTextStyles.h4),
                      ]),
                      const SizedBox(height: 12),
                      _detailRow('Structure',   _protein!.structure),
                      _detailRow('Organism',    _protein!.organism),
                      _detailRow('Risk Level',  _protein!.riskLevel),
                      _detailRow('Stability',   '${_protein!.stabilityScore.toStringAsFixed(1)}%'),
                    ]),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(width: 90, child: Text(label, style: QTextStyles.caption.copyWith(color: QColors.textMuted))),
        Expanded(child: Text(value, style: QTextStyles.small)),
      ]),
    );
  }
}

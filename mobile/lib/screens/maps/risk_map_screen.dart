// ============================================================
// QBCRP Mobile App - Risk Map Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class RiskMapScreen extends StatefulWidget {
  const RiskMapScreen({super.key});

  @override
  State<RiskMapScreen> createState() => _RiskMapScreenState();
}

class _RiskMapScreenState extends State<RiskMapScreen> {
  String _selectedLayer = 'Heat';

  final List<String> _layers = ['Heat', 'Flood', 'Drought', 'Pathogen', 'UV'];
  final List<_HotSpot> _hotspots = const [
    _HotSpot('Delhi NCR',         0.3,  0.35, 'critical', 'Heat: 42°C, UV: 11'),
    _HotSpot('Punjab',            0.15, 0.22, 'high',     'Flood risk: 85mm rain/24h'),
    _HotSpot('Rajasthan',         0.2,  0.55, 'high',     'Drought: Soil moisture 18%'),
    _HotSpot('Maharashtra',       0.45, 0.62, 'moderate', 'Pathogen risk: Aspergillus'),
    _HotSpot('Andhra Pradesh',    0.55, 0.72, 'moderate', 'Moderate heat stress'),
    _HotSpot('West Bengal',       0.72, 0.42, 'low',      'Conditions normal'),
    _HotSpot('Karnataka',         0.48, 0.78, 'low',      'Good soil moisture'),
  ];

  Color _riskColor(String level) {
    switch (level) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'Risk Map'),
      body: Column(
        children: [
          // Layer selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: _layers.map((l) {
                final isActive = _selectedLayer == l;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedLayer = l),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive ? QColors.primary.withOpacity(0.15) : QColors.bgCard,
                        borderRadius: QRadius.full_,
                        border: Border.all(color: isActive ? QColors.primary : QColors.border),
                      ),
                      child: Row(children: [
                        Icon(_layerIcon(l), color: isActive ? QColors.primary : QColors.textMuted, size: 14),
                        const SizedBox(width: 6),
                        Text(l, style: QTextStyles.small.copyWith(color: isActive ? QColors.primary : QColors.textSecondary)),
                      ]),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Map area (simulated)
          Expanded(
            child: Stack(
              children: [
                // Map background
                Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: QColors.bgCard,
                    borderRadius: QRadius.lg_,
                    border: Border.all(color: QColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: QRadius.lg_,
                    child: Stack(
                      children: [
                        // Grid overlay
                        Positioned.fill(child: CustomPaint(painter: _MapGridPainter())),

                        // Heatmap overlay
                        Positioned.fill(child: CustomPaint(painter: _HeatmapPainter(_selectedLayer))),

                        // Hotspots
                        ..._hotspots.map((h) => Positioned(
                          left: MediaQuery.of(context).size.width * h.relX - 28,
                          top: (MediaQuery.of(context).size.height * 0.55) * h.relY - 20,
                          child: GestureDetector(
                            onTap: () => _showHotspotInfo(context, h),
                            child: Column(
                              children: [
                                Container(
                                  width: 14, height: 14,
                                  decoration: BoxDecoration(
                                    color: _riskColor(h.riskLevel),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(color: _riskColor(h.riskLevel).withOpacity(0.5), blurRadius: 8, spreadRadius: 2),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: QColors.bgDark.withOpacity(0.85),
                                    borderRadius: QRadius.sm_,
                                  ),
                                  child: Text(h.name, style: QTextStyles.caption.copyWith(fontSize: 9)),
                                ),
                              ],
                            ),
                          ),
                        )),

                        // India label
                        const Positioned(
                          top: 16, left: 16,
                          child: Text('INDIA', style: TextStyle(color: Color(0xFF1E3A5F), fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
                        ),
                      ],
                    ),
                  ),
                ),

                // Legend
                Positioned(
                  bottom: 32, right: 32,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: QColors.bgCard.withOpacity(0.95),
                      borderRadius: QRadius.md_,
                      border: Border.all(color: QColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Risk Level', style: QTextStyles.caption),
                        const SizedBox(height: 8),
                        ...[
                          ('Critical', QColors.riskCritical),
                          ('High',     QColors.riskHigh),
                          ('Moderate', QColors.riskModerate),
                          ('Low',      QColors.riskLow),
                        ].map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: e.$2, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(e.$1, style: QTextStyles.caption),
                          ]),
                        )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Stats bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: const BoxDecoration(
              color: QColors.bgCard,
              border: Border(top: BorderSide(color: QColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem('2', 'Critical',  QColors.riskCritical),
                _statItem('2', 'High',      QColors.riskHigh),
                _statItem('2', 'Moderate',  QColors.riskModerate),
                _statItem('3', 'Safe',      QColors.riskLow),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label, Color color) {
    return Column(children: [
      Text(value, style: QTextStyles.h3.copyWith(color: color)),
      Text(label, style: QTextStyles.caption),
    ]);
  }

  void _showHotspotInfo(BuildContext context, _HotSpot h) {
    showModalBottomSheet(
      context: context,
      backgroundColor: QColors.bgCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              QAlertIcon(severity: h.riskLevel),
              const SizedBox(width: 12),
              Expanded(child: Text(h.name, style: QTextStyles.h3)),
              QRiskBadge(level: h.riskLevel),
            ]),
            const SizedBox(height: 12),
            Text(h.detail, style: QTextStyles.bodySecondary),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  IconData _layerIcon(String l) {
    switch (l) {
      case 'Heat':     return Icons.thermostat;
      case 'Flood':    return Icons.water;
      case 'Drought':  return Icons.grass;
      case 'Pathogen': return Icons.bug_report_outlined;
      case 'UV':       return Icons.wb_sunny;
      default:         return Icons.map;
    }
  }
}

class _HotSpot {
  final String name;
  final double relX;
  final double relY;
  final String riskLevel;
  final String detail;
  const _HotSpot(this.name, this.relX, this.relY, this.riskLevel, this.detail);
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1E3A5F).withOpacity(0.2)..strokeWidth = 0.5;
    const step = 30.0;
    for (double x = 0; x < size.width; x += step) canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    for (double y = 0; y < size.height; y += step) canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }

  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeatmapPainter extends CustomPainter {
  final String layer;
  const _HeatmapPainter(this.layer);

  @override
  void paint(Canvas canvas, Size size) {
    final centers = [
      Offset(size.width * 0.3, size.height * 0.35),
      Offset(size.width * 0.15, size.height * 0.22),
      Offset(size.width * 0.2, size.height * 0.55),
    ];
    final colors = [
      QColors.riskCritical.withOpacity(0.15),
      QColors.riskHigh.withOpacity(0.12),
      QColors.riskHigh.withOpacity(0.10),
    ];
    for (int i = 0; i < centers.length; i++) {
      final paint = Paint()
        ..shader = RadialGradient(colors: [colors[i], Colors.transparent]).createShader(
            Rect.fromCircle(center: centers[i], radius: 80));
      canvas.drawCircle(centers[i], 80, paint);
    }
  }

  @override bool shouldRepaint(covariant CustomPainter o) => (o as _HeatmapPainter).layer != layer;
}

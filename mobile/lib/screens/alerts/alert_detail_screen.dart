// ============================================================
// QBCRP Mobile App - Alert Detail Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class AlertDetailScreen extends StatefulWidget {
  final String id;
  const AlertDetailScreen({super.key, required this.id});

  @override
  State<AlertDetailScreen> createState() => _AlertDetailScreenState();
}

class _AlertDetailScreenState extends State<AlertDetailScreen> {
  AlertItem? _alert;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await MockDataService.instance.getAlerts();
    if (mounted) {
      setState(() => _alert = all.firstWhere((a) => a.id == widget.id, orElse: () => all.first));
    }
  }

  Color get _color {
    switch (_alert?.severity.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'Alert Detail', showBack: true),
      body: _alert == null
          ? const Center(child: CircularProgressIndicator(color: QColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header card
                  QCard(
                    gradient: LinearGradient(
                      colors: [_color.withOpacity(0.15), QColors.bgCard],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderColor: _color.withOpacity(0.3),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        QAlertIcon(severity: _alert!.severity, size: 24),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_alert!.title, style: QTextStyles.h3)),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        QRiskBadge(level: _alert!.severity),
                        const SizedBox(width: 12),
                        Icon(Icons.location_on_outlined, color: QColors.textSecondary, size: 14),
                        const SizedBox(width: 4),
                        Text(_alert!.location, style: QTextStyles.small),
                        const Spacer(),
                        Text(_alert!.time, style: QTextStyles.caption),
                      ]),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // Description
                  QCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Description', style: QTextStyles.h4),
                      const SizedBox(height: 10),
                      Text(_alert!.description, style: QTextStyles.bodySecondary.copyWith(height: 1.7)),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // Recommendations
                  QCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.lightbulb_outline, color: QColors.accent, size: 18),
                        const SizedBox(width: 8),
                        Text('Recommended Actions', style: QTextStyles.h4),
                      ]),
                      const SizedBox(height: 12),
                      ..._alert!.recommendations.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 24, height: 24,
                            decoration: BoxDecoration(
                              color: QColors.accent.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: QColors.accent.withOpacity(0.3)),
                            ),
                            child: Center(child: Text('${e.key + 1}', style: QTextStyles.caption.copyWith(color: QColors.accent))),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(e.value, style: QTextStyles.bodySecondary.copyWith(height: 1.5))),
                        ]),
                      )),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // Actions
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share_outlined, size: 16),
                        label: const Text('Share'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: QColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.check_circle_outline, size: 16),
                        label: const Text('Mark Resolved'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QColors.accent,
                          foregroundColor: QColors.bgDark,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}

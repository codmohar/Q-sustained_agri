// ============================================================
// QBCRP Mobile App - Notification History Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class NotificationHistoryScreen extends StatelessWidget {
  const NotificationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      _NotifItem('Extreme Heat Warning', 'Temperatures reaching 42°C in Delhi NCR — heat stress protocols activated', 'critical', '2 hours ago'),
      _NotifItem('Protein Stability Alert', 'RuBisCO stability dropped below 45% threshold in monitored crops', 'high', '4 hours ago'),
      _NotifItem('Flood Risk Elevated', 'Punjab & Haryana: 85mm rainfall predicted in next 24 hours', 'high', '6 hours ago'),
      _NotifItem('AI Recommendation Ready', '3 new quantum-optimized recommendations generated for your region', 'info', '1 day ago'),
      _NotifItem('Drought Stress Detected', 'Soil moisture at 18% in Rajasthan border districts — irrigation advised', 'moderate', '1 day ago'),
      _NotifItem('Weekly Climate Report', 'Your weekly climate resilience summary is ready to view', 'info', '2 days ago'),
      _NotifItem('Pathogen Alert Resolved', 'Aspergillus flavus risk in Maharashtra has decreased to LOW', 'low', '3 days ago'),
      _NotifItem('Quantum Sensor Update', 'New sensor firmware v2.4.1 deployed across your monitored region', 'info', '4 days ago'),
    ];

    return Scaffold(
      appBar: QAppBar(
        title: 'Notification History',
        showBack: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () {},
              child: Text('Clear All', style: QTextStyles.small.copyWith(color: QColors.riskCritical)),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (ctx, i) {
          final n = notifications[i];
          return _NotifCard(item: n);
        },
      ),
    );
  }
}

class _NotifItem {
  final String title;
  final String body;
  final String severity;
  final String time;
  const _NotifItem(this.title, this.body, this.severity, this.time);
}

class _NotifCard extends StatelessWidget {
  final _NotifItem item;
  const _NotifCard({required this.item});

  Color get _color {
    switch (item.severity) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      case 'low':      return QColors.riskLow;
      default:         return QColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: QColors.bgCard,
        borderRadius: QRadius.md_,
        border: Border(
          left: BorderSide(color: _color, width: 3),
          right: const BorderSide(color: QColors.border),
          top: const BorderSide(color: QColors.border),
          bottom: const BorderSide(color: QColors.border),
        ),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        QAlertIcon(severity: item.severity, size: 16),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.title, style: QTextStyles.small.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(item.body, style: QTextStyles.caption.copyWith(height: 1.5)),
          const SizedBox(height: 6),
          Text(item.time, style: QTextStyles.caption.copyWith(color: QColors.textMuted)),
        ])),
      ]),
    );
  }
}

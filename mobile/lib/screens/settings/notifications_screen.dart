// ============================================================
// QBCRP Mobile App - Notifications Settings Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Map<String, bool> _toggles = {
    'extreme_heat':    true,
    'flood_risk':      true,
    'drought':         true,
    'pathogen':        true,
    'uv_alert':        false,
    'protein_risk':    true,
    'daily_summary':   false,
    'weekly_report':   true,
    'recommendations': true,
    'quantum_updates': false,
  };

  String _quietStart = '22:00';
  String _quietEnd   = '06:00';
  String _minSeverity = 'Moderate';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'Notification Settings', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Alert types
          QCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ALERT TYPES', style: QTextStyles.label),
              const SizedBox(height: 12),
              _toggle('Extreme Heat Warnings',    Icons.thermostat,          'extreme_heat',    QColors.riskCritical),
              _toggle('Flood & Water Alerts',     Icons.water,               'flood_risk',      QColors.info),
              _toggle('Drought Notifications',    Icons.grass_outlined,      'drought',         QColors.warning),
              _toggle('Pathogen Risk Alerts',     Icons.bug_report_outlined, 'pathogen',        QColors.secondary),
              _toggle('UV Index Warnings',        Icons.wb_sunny_outlined,   'uv_alert',        QColors.riskHigh),
              _toggle('Protein Stability Alerts', Icons.biotech_outlined,    'protein_risk',    QColors.primary),
            ]),
          ),

          const SizedBox(height: 16),

          // Report types
          QCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('REPORTS & UPDATES', style: QTextStyles.label),
              const SizedBox(height: 12),
              _toggle('Daily Climate Summary',     Icons.calendar_today,     'daily_summary',   QColors.textSecondary),
              _toggle('Weekly Risk Report',        Icons.assessment_outlined, 'weekly_report',  QColors.accent),
              _toggle('AI Recommendations',        Icons.psychology_outlined, 'recommendations', QColors.primary),
              _toggle('Quantum Sensor Updates',    Icons.sensors_outlined,   'quantum_updates', QColors.secondary),
            ]),
          ),

          const SizedBox(height: 16),

          // Quiet hours
          QCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('QUIET HOURS', style: QTextStyles.label),
              const SizedBox(height: 12),
              Text('Suppress non-critical alerts during quiet hours', style: QTextStyles.small),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _timeTile('Start', _quietStart, () {
                  setState(() => _quietStart = _quietStart == '22:00' ? '21:00' : '22:00');
                })),
                const SizedBox(width: 12),
                Expanded(child: _timeTile('End', _quietEnd, () {
                  setState(() => _quietEnd = _quietEnd == '06:00' ? '07:00' : '06:00');
                })),
              ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Minimum severity
          QCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MINIMUM SEVERITY', style: QTextStyles.label),
              const SizedBox(height: 12),
              Text('Only send alerts above this severity level', style: QTextStyles.small),
              const SizedBox(height: 16),
              Row(children: [
                ...['Low', 'Moderate', 'High', 'Critical'].map((s) {
                  final isActive = _minSeverity == s;
                  Color c;
                  switch (s) {
                    case 'Critical': c = QColors.riskCritical; break;
                    case 'High':     c = QColors.riskHigh;     break;
                    case 'Moderate': c = QColors.riskModerate; break;
                    default:         c = QColors.riskLow;
                  }
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _minSeverity = s),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isActive ? c.withOpacity(0.15) : QColors.bgCardLight,
                          borderRadius: QRadius.sm_,
                          border: Border.all(color: isActive ? c : QColors.border),
                        ),
                        child: Text(s, textAlign: TextAlign.center, style: QTextStyles.caption.copyWith(color: isActive ? c : QColors.textMuted, fontSize: 10)),
                      ),
                    ),
                  );
                }),
              ]),
            ]),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _toggle(String title, IconData icon, String key, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: QTextStyles.small)),
        Switch(
          value: _toggles[key] ?? false,
          onChanged: (v) => setState(() => _toggles[key] = v),
          activeColor: QColors.primary,
          inactiveThumbColor: QColors.textMuted,
          inactiveTrackColor: QColors.bgCardLight,
        ),
      ]),
    );
  }

  Widget _timeTile(String label, String time, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: QColors.bgCardLight, borderRadius: QRadius.sm_, border: Border.all(color: QColors.border)),
        child: Column(children: [
          Text(label, style: QTextStyles.caption),
          const SizedBox(height: 4),
          Text(time, style: QTextStyles.h4.copyWith(color: QColors.primary)),
        ]),
      ),
    );
  }
}

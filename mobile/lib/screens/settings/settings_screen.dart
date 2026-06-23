// ============================================================
// QBCRP Mobile App - Settings Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushAlerts    = true;
  bool _emailReports  = false;
  bool _smsAlerts     = true;
  bool _voiceAlerts   = false;
  bool _autoRefresh   = true;
  bool _offlineMode   = false;
  bool _highAccuracy  = true;
  String _refreshInterval = '15 min';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'Settings', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Notifications', [
            _switchTile('Push Alerts', 'Real-time risk notifications', Icons.notifications_outlined, _pushAlerts, (v) => setState(() => _pushAlerts = v)),
            _switchTile('Email Reports', 'Daily digest and weekly summaries', Icons.email_outlined, _emailReports, (v) => setState(() => _emailReports = v)),
            _switchTile('SMS Alerts', 'Critical alerts via SMS', Icons.sms_outlined, _smsAlerts, (v) => setState(() => _smsAlerts = v)),
            _switchTile('Voice Alerts', 'Multilingual audio alerts', Icons.volume_up_outlined, _voiceAlerts, (v) => setState(() => _voiceAlerts = v)),
          ]),

          const SizedBox(height: 16),

          _section('Data & Sync', [
            _switchTile('Auto Refresh', 'Automatically update sensor data', Icons.sync_outlined, _autoRefresh, (v) => setState(() => _autoRefresh = v)),
            _switchTile('Offline Mode', 'Cache data for offline access', Icons.offline_bolt_outlined, _offlineMode, (v) => setState(() => _offlineMode = v)),
            _switchTile('High Accuracy', 'Use quantum precision sensors', Icons.precision_manufacturing_outlined, _highAccuracy, (v) => setState(() => _highAccuracy = v)),
            _navTile('Refresh Interval', _refreshInterval, Icons.timer_outlined, () {
              showDialog(context: context, builder: (_) => AlertDialog(
                backgroundColor: QColors.bgCard,
                title: Text('Refresh Interval', style: QTextStyles.h4),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  ...['5 min', '15 min', '30 min', '1 hour'].map((interval) => RadioListTile<String>(
                    title: Text(interval, style: QTextStyles.body),
                    value: interval,
                    groupValue: _refreshInterval,
                    activeColor: QColors.primary,
                    onChanged: (v) { setState(() => _refreshInterval = v!); Navigator.pop(context); },
                  )),
                ]),
              ));
            }),
          ]),

          const SizedBox(height: 16),

          _section('Personalization', [
            _navTile('Language',      'English (EN)', Icons.language_outlined,      () => context.go('/settings/language')),
            _navTile('Region',        'South Asia',   Icons.public_outlined,         () {}),
            _navTile('Crop Profile',  'Wheat, Rice',  Icons.grass_outlined,          () {}),
            _navTile('Alert Radius',  '50 km',        Icons.radar_outlined,          () {}),
          ]),

          const SizedBox(height: 16),

          _section('Account', [
            _navTile('Change Password', '',  Icons.lock_outline,           () {}),
            _navTile('Privacy Settings', '', Icons.privacy_tip_outlined,   () {}),
            _navTile('Data Export', '',      Icons.download_outlined,       () {}),
            _navTile('Delete Account', '',   Icons.delete_outline,          () {}, color: QColors.riskCritical),
          ]),

          const SizedBox(height: 16),

          _section('About', [
            _navTile('App Version',     'v1.0.0', Icons.info_outline,         () {}),
            _navTile('Terms of Service', '',      Icons.article_outlined,      () {}),
            _navTile('Privacy Policy',   '',      Icons.shield_outlined,       () {}),
            _navTile('Open Source Licenses', '',  Icons.code_outlined,         () {}),
          ]),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return QCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.toUpperCase(), style: QTextStyles.label),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }

  Widget _switchTile(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Icon(icon, color: QColors.textSecondary, size: 18),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: QTextStyles.small.copyWith(fontWeight: FontWeight.w500)),
          if (subtitle.isNotEmpty) Text(subtitle, style: QTextStyles.caption),
        ])),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: QColors.primary,
          inactiveThumbColor: QColors.textMuted,
          inactiveTrackColor: QColors.bgCardLight,
        ),
      ]),
    );
  }

  Widget _navTile(String title, String value, IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Icon(icon, color: color ?? QColors.textSecondary, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: QTextStyles.small.copyWith(color: color ?? QColors.textPrimary))),
          if (value.isNotEmpty) Text(value, style: QTextStyles.caption),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_ios, color: QColors.textMuted, size: 12),
        ]),
      ),
    );
  }
}

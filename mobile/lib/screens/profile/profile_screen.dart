// ============================================================
// QBCRP Mobile App - Profile Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = MockDataService.instance.getMockProfile();
    return Scaffold(
      appBar: QAppBar(
        title: 'Profile',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.edit_outlined, color: QColors.textSecondary, size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile header
            QCard(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D4FF), Color(0xFF7B2FBE)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              child: Row(children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                  ),
                  child: Center(
                    child: Text(
                      profile.name.split(' ').map((n) => n[0]).take(2).join(),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(profile.name, style: QTextStyles.h3.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(profile.role, style: QTextStyles.small.copyWith(color: Colors.white.withOpacity(0.8))),
                  const SizedBox(height: 2),
                  Text(profile.organization, style: QTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.6))),
                ])),
              ]),
            ),

            const SizedBox(height: 16),

            // Info cards
            QCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Account Information', style: QTextStyles.h4),
                const SizedBox(height: 12),
                _infoRow(Icons.email_outlined,    'Email',        profile.email),
                _infoRow(Icons.location_on_outlined, 'Location',  profile.location),
                _infoRow(Icons.calendar_today_outlined, 'Joined', profile.joinDate),
              ]),
            ),

            const SizedBox(height: 16),

            // Stats
            QCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Activity Statistics', style: QTextStyles.h4),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12, mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                  children: [
                    _statTile('${profile.stats['analyses_run']}',       'Analyses Run',          QColors.primary),
                    _statTile('${profile.stats['alerts_resolved']}',    'Alerts Resolved',       QColors.accent),
                    _statTile('${profile.stats['recommendations_applied']}', 'Recs Applied',     QColors.secondary),
                    _statTile('${profile.stats['co2_saved_tonnes']}t',  'CO₂ Saved',             QColors.riskLow),
                  ],
                ),
              ]),
            ),

            const SizedBox(height: 16),

            // Menu items
            QCard(
              child: Column(children: [
                _menuItem(Icons.settings_outlined,       'Settings',              () => context.go('/settings')),
                _divider(),
                _menuItem(Icons.notifications_outlined,  'Notifications',         () => context.go('/settings/notifications')),
                _divider(),
                _menuItem(Icons.language_outlined,       'Language',              () => context.go('/settings/language')),
                _divider(),
                _menuItem(Icons.history_outlined,        'Notification History',  () => context.go('/notification-history')),
                _divider(),
                _menuItem(Icons.help_outline,            'Help & Support',        () {}),
                _divider(),
                _menuItem(Icons.logout_outlined,         'Sign Out',              () => context.go('/login'), color: QColors.riskCritical),
              ]),
            ),

            const SizedBox(height: 32),
            Center(child: Text('QBCRP v1.0.0 • Quantum Bio-Climate Platform', style: QTextStyles.caption)),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, color: QColors.textSecondary, size: 18),
        const SizedBox(width: 12),
        SizedBox(width: 70, child: Text(label, style: QTextStyles.caption)),
        Expanded(child: Text(value, style: QTextStyles.small)),
      ]),
    );
  }

  Widget _statTile(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: QRadius.sm_,
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: QTextStyles.h4.copyWith(color: color)),
        Text(label, style: QTextStyles.caption.copyWith(fontSize: 10)),
      ]),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Icon(icon, color: color ?? QColors.textSecondary, size: 20),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: QTextStyles.body.copyWith(color: color ?? QColors.textPrimary))),
          Icon(Icons.arrow_forward_ios, color: QColors.textMuted, size: 14),
        ]),
      ),
    );
  }

  Widget _divider() => const Divider(color: QColors.border, height: 1);
}

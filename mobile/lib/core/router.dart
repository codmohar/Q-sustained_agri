// ============================================================
// QBCRP Mobile App - Router (go_router)
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/climate/climate_screen.dart';
import '../screens/alerts/alerts_screen.dart';
import '../screens/alerts/alert_detail_screen.dart';
import '../screens/maps/risk_map_screen.dart';
import '../screens/protein/protein_screen.dart';
import '../screens/protein/protein_detail_screen.dart';
import '../screens/recommendations/recommendations_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/settings/language_screen.dart';
import '../screens/settings/notifications_screen.dart';
import '../screens/ai/ai_assistant_screen.dart';
import '../screens/notifications/notification_history_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash',        builder: (ctx, state) => const SplashScreen()),
    GoRoute(path: '/onboarding',    builder: (ctx, state) => const OnboardingScreen()),
    GoRoute(path: '/login',         builder: (ctx, state) => const LoginScreen()),
    GoRoute(path: '/register',      builder: (ctx, state) => const RegisterScreen()),

    // Main shell with bottom nav
    ShellRoute(
      builder: (ctx, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/dashboard',         builder: (ctx, state) => const DashboardScreen()),
        GoRoute(path: '/climate',           builder: (ctx, state) => const ClimateScreen()),
        GoRoute(path: '/alerts',            builder: (ctx, state) => const AlertsScreen()),
        GoRoute(path: '/alerts/:id',        builder: (ctx, state) => AlertDetailScreen(id: state.pathParameters['id']!)),
        GoRoute(path: '/risk-map',          builder: (ctx, state) => const RiskMapScreen()),
        GoRoute(path: '/protein',           builder: (ctx, state) => const ProteinScreen()),
        GoRoute(path: '/protein/:id',       builder: (ctx, state) => ProteinDetailScreen(id: state.pathParameters['id']!)),
        GoRoute(path: '/recommendations',   builder: (ctx, state) => const RecommendationsScreen()),
        GoRoute(path: '/reports',           builder: (ctx, state) => const ReportsScreen()),
        GoRoute(path: '/ai-assistant',      builder: (ctx, state) => const AiAssistantScreen()),
        GoRoute(path: '/profile',           builder: (ctx, state) => const ProfileScreen()),
        GoRoute(path: '/settings',          builder: (ctx, state) => const SettingsScreen()),
        GoRoute(path: '/settings/language', builder: (ctx, state) => const LanguageScreen()),
        GoRoute(path: '/settings/notifications', builder: (ctx, state) => const NotificationsScreen()),
        GoRoute(path: '/notification-history', builder: (ctx, state) => const NotificationHistoryScreen()),
      ],
    ),
  ],
  errorBuilder: (ctx, state) => Scaffold(
    backgroundColor: const Color(0xFF050B18),
    body: Center(
      child: Text('Page not found: ${state.error}',
          style: const TextStyle(color: Colors.white)),
    ),
  ),
);

// ---- Main Shell with Bottom Navigation ----
class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.dashboard_outlined,    activeIcon: Icons.dashboard,        label: 'Dashboard', path: '/dashboard'),
    _NavItem(icon: Icons.thermostat_outlined,   activeIcon: Icons.thermostat,       label: 'Climate',   path: '/climate'),
    _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications,   label: 'Alerts',    path: '/alerts'),
    _NavItem(icon: Icons.map_outlined,           activeIcon: Icons.map,             label: 'Risk Map',  path: '/risk-map'),
    _NavItem(icon: Icons.person_outline,         activeIcon: Icons.person,          label: 'Profile',   path: '/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D1B2E),
          border: Border(top: BorderSide(color: const Color(0xFF1E3A5F), width: 1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isActive = _currentIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() => _currentIndex = index);
                    context.go(item.path);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFF00D4FF).withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? item.activeIcon : item.icon,
                          color: isActive ? const Color(0xFF00D4FF) : const Color(0xFF4A6580),
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                            color: isActive ? const Color(0xFF00D4FF) : const Color(0xFF4A6580),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;
  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.path});
}

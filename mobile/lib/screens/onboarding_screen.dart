// ============================================================
// QBCRP Mobile App - Onboarding Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class _OnboardPage {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  const _OnboardPage({required this.title, required this.subtitle, required this.icon, required this.gradient});
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  final List<_OnboardPage> _pages = const [
    _OnboardPage(
      title: 'Quantum Climate Intelligence',
      subtitle: 'Real-time climate risk monitoring powered by quantum computing and AI — protecting your crops before threats strike.',
      icon: Icons.satellite_alt_outlined,
      gradient: [Color(0xFF00D4FF), Color(0xFF0099CC)],
    ),
    _OnboardPage(
      title: 'Bio-Molecular Resilience',
      subtitle: 'Track protein stability in your crops at the molecular level. Understand climate impact on plant biology like never before.',
      icon: Icons.biotech_outlined,
      gradient: [Color(0xFF7B2FBE), Color(0xFFAB5CF6)],
    ),
    _OnboardPage(
      title: 'AI-Powered Recommendations',
      subtitle: 'Receive personalized, quantum-optimized agricultural recommendations tailored to your region, crops, and risk profile.',
      icon: Icons.psychology_outlined,
      gradient: [Color(0xFF00FF9F), Color(0xFF00D4FF)],
    ),
    _OnboardPage(
      title: 'Early Warning Alerts',
      subtitle: 'Multi-channel alerts for extreme heat, floods, droughts, and pathogens — with detailed action plans for each event.',
      icon: Icons.notifications_active_outlined,
      gradient: [Color(0xFFFFB300), Color(0xFFFF6B35)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF050B18), Color(0xFF0D1B2E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text('Skip', style: QTextStyles.bodySecondary),
                  ),
                ),
              ),

              // Pages
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _pages.length,
                  itemBuilder: (ctx, i) {
                    final page = _pages[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Icon
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: page.gradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: page.gradient.first.withOpacity(0.4),
                                  blurRadius: 40,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Icon(page.icon, color: Colors.white, size: 60),
                          ),

                          const SizedBox(height: 40),

                          Text(page.title, textAlign: TextAlign.center, style: QTextStyles.h2),
                          const SizedBox(height: 16),
                          Text(
                            page.subtitle,
                            textAlign: TextAlign.center,
                            style: QTextStyles.bodySecondary.copyWith(height: 1.7),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) {
                  final isActive = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? QColors.primary : QColors.textMuted,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 40),

              // Next / Get Started button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _pageCtrl.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        context.go('/login');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: QRadius.md_),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF00D4FF), Color(0xFF7B2FBE)]),
                        borderRadius: QRadius.md_,
                      ),
                      child: Center(
                        child: Text(
                          _currentPage < _pages.length - 1 ? 'Next' : 'Get Started',
                          style: QTextStyles.button,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

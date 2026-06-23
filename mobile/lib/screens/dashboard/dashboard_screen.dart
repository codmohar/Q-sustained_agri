// ============================================================
// QBCRP Mobile App - Dashboard Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  ClimateData? _climate;
  List<AlertItem> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final climate = await MockDataService.instance.getClimateData();
    final alerts  = await MockDataService.instance.getAlerts();
    if (mounted) {
      setState(() {
        _climate   = climate;
        _alerts    = alerts;
        _isLoading = false;
      });
    }
  }

  Color _riskColor(String level) {
    switch (level.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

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
          child: RefreshIndicator(
            onRefresh: _loadData,
            color: QColors.primary,
            backgroundColor: QColors.bgCard,
            child: CustomScrollView(
              slivers: [
                // App Bar
                SliverToBoxAdapter(child: _buildHeader()),

                // Content
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: _isLoading
                      ? SliverList(delegate: SliverChildListDelegate([
                          const SizedBox(height: 16),
                          const QShimmerCard(height: 200),
                          const SizedBox(height: 16),
                          const QShimmerCard(height: 140),
                          const SizedBox(height: 16),
                          const QShimmerCard(height: 120),
                        ]))
                      : SliverList(
                          delegate: SliverChildListDelegate([
                            const SizedBox(height: 16),
                            _buildRiskOverview(),
                            const SizedBox(height: 16),
                            _buildClimateMetrics(),
                            const SizedBox(height: 16),
                            _buildAlertsSummary(),
                            const SizedBox(height: 16),
                            _buildQuickActions(),
                            const SizedBox(height: 16),
                            _buildWeekForecast(),
                            const SizedBox(height: 80),
                          ]),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Good Morning,', style: QTextStyles.small),
                Text('Dr. Arjun Sharma', style: QTextStyles.h3),
              ],
            ),
          ),
          Stack(
            children: [
              GestureDetector(
                onTap: () => context.go('/notification-history'),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: QColors.bgCard, borderRadius: QRadius.sm_, border: Border.all(color: QColors.border)),
                  child: const Icon(Icons.notifications_outlined, color: QColors.textPrimary, size: 22),
                ),
              ),
              Positioned(
                top: 6, right: 6,
                child: Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: QColors.riskCritical, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => context.go('/profile'),
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Color(0xFF00D4FF), Color(0xFF7B2FBE)]),
              ),
              child: const Center(child: Text('AS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskOverview() {
    if (_climate == null) return const SizedBox();
    final riskColor = _riskColor(_climate!.riskLevel);
    return QCard(
      padding: const EdgeInsets.all(20),
      gradient: LinearGradient(
        colors: [riskColor.withOpacity(0.15), QColors.bgCard],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: riskColor.withOpacity(0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.radar, color: riskColor, size: 20),
              const SizedBox(width: 8),
              Text('Today\'s Risk Assessment', style: QTextStyles.h4),
              const Spacer(),
              QRiskBadge(level: _climate!.riskLevel),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                '${_climate!.riskScore}',
                style: QTextStyles.h1.copyWith(fontSize: 56, color: riskColor),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('/100', style: QTextStyles.h3.copyWith(color: QColors.textSecondary)),
                Text('Risk Score', style: QTextStyles.small),
              ]),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_climate!.location, style: QTextStyles.small),
                  const SizedBox(height: 4),
                  Text(_climate!.condition, style: QTextStyles.bodySecondary),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          QProgressBar(value: _climate!.riskScore / 100, color: riskColor, height: 8),
        ],
      ),
    );
  }

  Widget _buildClimateMetrics() {
    if (_climate == null) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QSectionHeader(title: 'Climate Conditions'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            QMetricTile(label: 'Temperature', value: '${_climate!.temperature.toStringAsFixed(1)}', unit: '°C', icon: Icons.thermostat, color: QColors.riskHigh),
            QMetricTile(label: 'Humidity',    value: '${_climate!.humidity.toStringAsFixed(0)}',    unit: '%',  icon: Icons.water_drop_outlined, color: QColors.primary),
            QMetricTile(label: 'Rainfall',    value: '${_climate!.rainfall.toStringAsFixed(1)}',    unit: 'mm', icon: Icons.umbrella_outlined,   color: QColors.info),
            QMetricTile(label: 'UV Index',    value: '${_climate!.uvIndex.toStringAsFixed(1)}',     unit: '',   icon: Icons.wb_sunny_outlined,   color: QColors.warning),
          ],
        ),
      ],
    );
  }

  Widget _buildAlertsSummary() {
    final unread = _alerts.where((a) => !a.isRead).length;
    final critical = _alerts.where((a) => a.severity == 'critical').length;
    return QCard(
      onTap: () => context.go('/alerts'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.notifications_active_outlined, color: QColors.warning, size: 20),
            const SizedBox(width: 8),
            Text('Active Alerts', style: QTextStyles.h4),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, color: QColors.textMuted, size: 14),
          ]),
          const SizedBox(height: 16),
          Row(
            children: [
              _alertStat('$unread', 'Unread',   QColors.riskHigh),
              const SizedBox(width: 16),
              _alertStat('$critical', 'Critical', QColors.riskCritical),
              const SizedBox(width: 16),
              _alertStat('${_alerts.length}', 'Total', QColors.textSecondary),
            ],
          ),
          const SizedBox(height: 16),
          ..._alerts.take(2).map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              QAlertIcon(severity: a.severity, size: 16),
              const SizedBox(width: 10),
              Expanded(child: Text(a.title, style: QTextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text(a.time, style: QTextStyles.caption),
            ]),
          )),
        ],
      ),
    );
  }

  Widget _alertStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: QTextStyles.h3.copyWith(color: color)),
        Text(label, style: QTextStyles.caption),
      ],
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction('Climate',  Icons.thermostat,    QColors.riskHigh, '/climate'),
      _QuickAction('Proteins', Icons.biotech,        QColors.secondary, '/protein'),
      _QuickAction('AI Chat',  Icons.psychology,    QColors.accent, '/ai-assistant'),
      _QuickAction('Reports',  Icons.assessment,    QColors.info, '/reports'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QSectionHeader(title: 'Quick Access'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: actions.map((a) => GestureDetector(
            onTap: () => context.go(a.path),
            child: Column(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: a.color.withOpacity(0.15),
                  borderRadius: QRadius.md_,
                  border: Border.all(color: a.color.withOpacity(0.3)),
                ),
                child: Icon(a.icon, color: a.color, size: 26),
              ),
              const SizedBox(height: 8),
              Text(a.label, style: QTextStyles.caption.copyWith(fontSize: 12)),
            ]),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildWeekForecast() {
    if (_climate == null) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QSectionHeader(
          title: '7-Day Forecast',
          trailing: GestureDetector(
            onTap: () => context.go('/climate'),
            child: Text('See all', style: QTextStyles.small.copyWith(color: QColors.primary)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _climate!.daily.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (ctx, i) {
              final d = _climate!.daily[i];
              final rc = _riskColor(d.riskLevel);
              return Container(
                width: 80,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: QColors.bgCard,
                  borderRadius: QRadius.md_,
                  border: Border.all(color: i == 0 ? rc : QColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(d.day, style: QTextStyles.caption.copyWith(color: i == 0 ? QColors.primary : QColors.textSecondary)),
                    const SizedBox(height: 8),
                    Icon(_conditionIcon(d.condition), color: rc, size: 22),
                    const SizedBox(height: 8),
                    Text('${d.high.toStringAsFixed(0)}°', style: QTextStyles.small.copyWith(color: QColors.textPrimary, fontWeight: FontWeight.w600)),
                    Text('${d.low.toStringAsFixed(0)}°',  style: QTextStyles.caption),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _conditionIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':        return Icons.wb_sunny;
      case 'partly cloudy': return Icons.wb_cloudy;
      case 'cloudy':       return Icons.cloud;
      case 'rainy':        return Icons.grain;
      case 'thunderstorm': return Icons.thunderstorm;
      default:             return Icons.wb_sunny_outlined;
    }
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final Color color;
  final String path;
  const _QuickAction(this.label, this.icon, this.color, this.path);
}

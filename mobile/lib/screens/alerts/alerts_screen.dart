// ============================================================
// QBCRP Mobile App - Alerts Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<AlertItem> _alerts = [];
  List<AlertItem> _filtered = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Critical', 'High', 'Moderate', 'Low'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await MockDataService.instance.getAlerts();
    if (mounted) {
      setState(() {
        _alerts   = data;
        _filtered = data;
        _isLoading = false;
      });
    }
  }

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      _filtered = filter == 'All'
          ? _alerts
          : _alerts.where((a) => a.severity.toLowerCase() == filter.toLowerCase()).toList();
    });
  }

  Color _severityColor(String s) {
    switch (s.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(
        title: 'Alerts',
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: QColors.riskCritical.withOpacity(0.15),
              borderRadius: QRadius.sm_,
              border: Border.all(color: QColors.riskCritical.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.circle, color: QColors.riskCritical, size: 8),
              const SizedBox(width: 6),
              Text('${_alerts.where((a) => !a.isRead).length} New', style: QTextStyles.caption.copyWith(color: QColors.riskCritical)),
            ]),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: QColors.primary))
          : Column(
              children: [
                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: _filters.map((f) {
                      final isActive = _selectedFilter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => _applyFilter(f),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? QColors.primary.withOpacity(0.15) : QColors.bgCard,
                              borderRadius: QRadius.full_,
                              border: Border.all(color: isActive ? QColors.primary : QColors.border),
                            ),
                            child: Text(f, style: QTextStyles.small.copyWith(
                              color: isActive ? QColors.primary : QColors.textSecondary,
                              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                            )),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Alert list
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    color: QColors.primary,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final a = _filtered[i];
                        final sc = _severityColor(a.severity);
                        return GestureDetector(
                          onTap: () => context.go('/alerts/${a.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: QColors.bgCard,
                              borderRadius: QRadius.lg_,
                              border: Border.all(color: a.isRead ? QColors.border : sc.withOpacity(0.4)),
                              boxShadow: a.isRead ? [] : [
                                BoxShadow(color: sc.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  QAlertIcon(severity: a.severity, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(a.title, style: QTextStyles.h4.copyWith(fontSize: 14)),
                                    Text(a.location, style: QTextStyles.caption),
                                  ])),
                                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                    QRiskBadge(level: a.severity),
                                    const SizedBox(height: 4),
                                    Text(a.time, style: QTextStyles.caption),
                                  ]),
                                ]),
                                const SizedBox(height: 10),
                                Text(a.description, style: QTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                                if (!a.isRead) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: 8, height: 8,
                                    decoration: BoxDecoration(color: sc, shape: BoxShape.circle),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

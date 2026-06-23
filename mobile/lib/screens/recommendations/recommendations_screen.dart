// ============================================================
// QBCRP Mobile App - Recommendations Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  List<RecommendationItem> _items = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  final Set<String> _implemented = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await MockDataService.instance.getRecommendations();
    if (mounted) setState(() { _items = data; _isLoading = false; });
  }

  List<String> get _categories => ['All', ...{..._items.map((i) => i.category)}];

  List<RecommendationItem> get _filtered => _selectedCategory == 'All'
      ? _items
      : _items.where((i) => i.category == _selectedCategory).toList();

  Color _priorityColor(String p) {
    switch (p.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'medium':   return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  IconData _categoryIcon(String c) {
    switch (c) {
      case 'Water Management':     return Icons.water_drop_outlined;
      case 'Crop Management':      return Icons.grass_outlined;
      case 'Soil Management':      return Icons.landscape_outlined;
      case 'Biological Enhancement': return Icons.biotech_outlined;
      default:                     return Icons.lightbulb_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'AI Recommendations'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: QColors.primary))
          : Column(
              children: [
                // Category filters
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: _categories.map((c) {
                      final isActive = _selectedCategory == c;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedCategory = c),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? QColors.accent.withOpacity(0.15) : QColors.bgCard,
                              borderRadius: QRadius.full_,
                              border: Border.all(color: isActive ? QColors.accent : QColors.border),
                            ),
                            child: Text(c, style: QTextStyles.small.copyWith(
                              color: isActive ? QColors.accent : QColors.textSecondary,
                            )),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Impact banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: QGradientCard(
                    colors: [QColors.accent.withOpacity(0.2), QColors.bgCard],
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(children: [
                      const Icon(Icons.eco_outlined, color: QColors.accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(
                        '${_implemented.length} of ${_items.length} recommendations implemented',
                        style: QTextStyles.small.copyWith(color: QColors.accent),
                      )),
                      Text('${_items.isEmpty ? 0 : (_implemented.length * 100 / _items.length).toStringAsFixed(0)}%',
                          style: QTextStyles.h4.copyWith(color: QColors.accent)),
                    ]),
                  ),
                ),

                const SizedBox(height: 12),

                // List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final r = _filtered[i];
                      final pc = _priorityColor(r.priority);
                      final isImpl = _implemented.contains(r.id);

                      return QCard(
                        borderColor: isImpl ? QColors.accent.withOpacity(0.4) : QColors.border,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: pc.withOpacity(0.15), borderRadius: QRadius.sm_),
                                child: Icon(_categoryIcon(r.category), color: pc, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(r.title, style: QTextStyles.h4.copyWith(fontSize: 13)),
                                Text(r.category, style: QTextStyles.caption.copyWith(color: QColors.primary)),
                              ])),
                              QRiskBadge(level: r.priority),
                            ]),

                            const SizedBox(height: 10),
                            Text(r.description, style: QTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),

                            const SizedBox(height: 10),
                            Row(children: [
                              const Icon(Icons.access_time, color: QColors.textMuted, size: 14),
                              const SizedBox(width: 4),
                              Expanded(child: Text(r.timeframe, style: QTextStyles.caption)),
                              const Icon(Icons.trending_up, color: QColors.accent, size: 14),
                              const SizedBox(width: 4),
                              Expanded(child: Text(r.impact, style: QTextStyles.caption.copyWith(color: QColors.accent), maxLines: 1, overflow: TextOverflow.ellipsis)),
                            ]),

                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _showSteps(ctx, r),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: QColors.border),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: QRadius.sm_),
                                  ),
                                  child: Text('View Steps', style: QTextStyles.caption),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => setState(() {
                                    if (isImpl) _implemented.remove(r.id);
                                    else _implemented.add(r.id);
                                  }),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isImpl ? QColors.accent : QColors.primary,
                                    foregroundColor: QColors.bgDark,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: QRadius.sm_),
                                  ),
                                  child: Text(isImpl ? '✓ Applied' : 'Apply', style: QTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ]),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 80),
              ],
            ),
    );
  }

  void _showSteps(BuildContext context, RecommendationItem r) {
    showModalBottomSheet(
      context: context,
      backgroundColor: QColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: QColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text(r.title, style: QTextStyles.h3),
            const SizedBox(height: 6),
            Text(r.impact, style: QTextStyles.small.copyWith(color: QColors.accent)),
            const SizedBox(height: 20),
            ...r.steps.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [QColors.primary, QColors.secondary]),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
                ),
                const SizedBox(width: 14),
                Expanded(child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(e.value, style: QTextStyles.bodySecondary.copyWith(height: 1.5)),
                )),
              ]),
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

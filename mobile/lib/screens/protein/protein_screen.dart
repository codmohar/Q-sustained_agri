// ============================================================
// QBCRP Mobile App - Protein Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../services/mock_data_service.dart';
import '../../models/models.dart';

class ProteinScreen extends StatefulWidget {
  const ProteinScreen({super.key});

  @override
  State<ProteinScreen> createState() => _ProteinScreenState();
}

class _ProteinScreenState extends State<ProteinScreen> {
  List<ProteinItem> _proteins = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await MockDataService.instance.getProteins();
    if (mounted) setState(() { _proteins = data; _isLoading = false; });
  }

  List<ProteinItem> get _filtered => _proteins
      .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    p.organism.toLowerCase().contains(_searchQuery.toLowerCase()))
      .toList();

  Color _riskColor(String r) {
    switch (r.toLowerCase()) {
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
        title: 'Protein Analysis',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.tune, color: QColors.textSecondary, size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: QColors.primary))
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: QTextStyles.body,
                    decoration: InputDecoration(
                      hintText: 'Search proteins or organisms…',
                      prefixIcon: const Icon(Icons.search, color: QColors.textSecondary, size: 20),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),

                // Summary bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: QCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _summaryItem('${_proteins.length}', 'Total',    QColors.textSecondary),
                        _summaryItem('${_proteins.where((p) => p.riskLevel == 'critical').length}', 'Critical', QColors.riskCritical),
                        _summaryItem('${_proteins.where((p) => p.riskLevel == 'low').length}',      'Stable',   QColors.riskLow),
                        _summaryItem('${_proteins.where((p) => p.stabilityScore >= 70).length}',    'Healthy',  QColors.primary),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Protein list
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final p = _filtered[i];
                      final rc = _riskColor(p.riskLevel);
                      return GestureDetector(
                        onTap: () => context.go('/protein/${p.id}'),
                        child: QCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: QColors.secondary.withOpacity(0.15),
                                    borderRadius: QRadius.sm_,
                                  ),
                                  child: const Icon(Icons.biotech, color: QColors.secondary, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(p.name, style: QTextStyles.h4, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text(p.organism, style: QTextStyles.caption.copyWith(color: QColors.primary)),
                                ])),
                                QRiskBadge(level: p.riskLevel),
                              ]),
                              const SizedBox(height: 12),
                              Text(p.function, style: QTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 14),
                              Row(children: [
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    Text('Stability: ', style: QTextStyles.caption),
                                    Text('${p.stabilityScore.toStringAsFixed(0)}%', style: QTextStyles.caption.copyWith(color: rc, fontWeight: FontWeight.w700)),
                                  ]),
                                  const SizedBox(height: 6),
                                  QProgressBar(value: p.stabilityScore / 100, color: rc),
                                ])),
                                const SizedBox(width: 16),
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                  Text('Structure', style: QTextStyles.caption),
                                  Text(p.structure.split(',').first, style: QTextStyles.small.copyWith(color: QColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ]),
                              ]),
                            ],
                          ),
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

  Widget _summaryItem(String value, String label, Color color) {
    return Column(children: [
      Text(value, style: QTextStyles.h3.copyWith(color: color)),
      Text(label, style: QTextStyles.caption),
    ]);
  }
}

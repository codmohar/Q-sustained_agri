// ============================================================
// QBCRP Mobile App - Language Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selected = 'English';

  final List<_LangItem> _languages = const [
    _LangItem('English',    'EN', '🇬🇧', 'Default'),
    _LangItem('Hindi',      'HI', '🇮🇳', 'हिंदी'),
    _LangItem('Punjabi',    'PA', '🇮🇳', 'ਪੰਜਾਬੀ'),
    _LangItem('Bengali',    'BN', '🇧🇩', 'বাংলা'),
    _LangItem('Tamil',      'TA', '🇮🇳', 'தமிழ்'),
    _LangItem('Telugu',     'TE', '🇮🇳', 'తెలుగు'),
    _LangItem('Marathi',    'MR', '🇮🇳', 'मराठी'),
    _LangItem('Gujarati',   'GU', '🇮🇳', 'ગુજરાતી'),
    _LangItem('Kannada',    'KN', '🇮🇳', 'ಕನ್ನಡ'),
    _LangItem('Urdu',       'UR', '🇵🇰', 'اردو'),
    _LangItem('Nepali',     'NE', '🇳🇵', 'नेपाली'),
    _LangItem('Sinhala',    'SI', '🇱🇰', 'සිංහල'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(title: 'Language', showBack: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: QCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              gradient: LinearGradient(colors: [QColors.primary.withOpacity(0.15), QColors.bgCard]),
              child: Row(children: [
                const Icon(Icons.translate, color: QColors.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Alert Language', style: QTextStyles.h4),
                  Text('AI recommendations & alerts will be delivered in the selected language', style: QTextStyles.caption),
                ])),
              ]),
            ),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _languages.length,
              separatorBuilder: (_, __) => const Divider(color: QColors.border, height: 1),
              itemBuilder: (ctx, i) {
                final lang = _languages[i];
                final isSelected = _selected == lang.name;
                return GestureDetector(
                  onTap: () => setState(() => _selected = lang.name),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    color: Colors.transparent,
                    child: Row(children: [
                      Text(lang.flag, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(lang.name, style: QTextStyles.body.copyWith(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? QColors.primary : QColors.textPrimary)),
                        Text(lang.native, style: QTextStyles.caption.copyWith(color: QColors.textSecondary)),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: QColors.bgCardLight, borderRadius: QRadius.sm_),
                        child: Text(lang.code, style: QTextStyles.caption),
                      ),
                      const SizedBox(width: 12),
                      if (isSelected)
                        const Icon(Icons.check_circle, color: QColors.primary, size: 20)
                      else
                        const Icon(Icons.circle_outlined, color: QColors.textMuted, size: 20),
                    ]),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Apply Language', style: QTextStyles.button),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LangItem {
  final String name;
  final String code;
  final String flag;
  final String native;
  const _LangItem(this.name, this.code, this.flag, this.native);
}

// ============================================================
// QBCRP Mobile App - AI Assistant Screen
// ============================================================

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/shared_widgets.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _Message {
  final String text;
  final bool isUser;
  final DateTime time;
  const _Message({required this.text, required this.isUser, required this.time});
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _isTyping = false;

  final List<_Message> _messages = [
    _Message(
      text: 'Hello! I\'m your QBCRP AI Assistant powered by quantum-enhanced models. I can help you with climate risk analysis, protein stability queries, agricultural recommendations, and more. What would you like to know?',
      isUser: false,
      time: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
  ];

  final List<String> _suggestions = [
    'What\'s the heat stress risk for my crops this week?',
    'Explain RuBisCO protein denaturation',
    'Best irrigation strategy for 40°C forecast',
    'How does quantum sensing work for soil monitoring?',
  ];

  final Map<String, String> _autoReplies = {
    'heat': 'Based on current quantum sensor data, heat stress risk is HIGH (78/100) for the next 48 hours. Temperatures are expected to peak at 42°C. I recommend activating heat stress protocols immediately — consider increasing irrigation frequency by 30% and applying reflective mulch to reduce soil surface temperature by 5-8°C.',
    'rubisco': 'RuBisCO (Ribulose-1,5-bisphosphate carboxylase/oxygenase) is the primary carbon fixation enzyme in C3 plants. Our quantum molecular models show that above 35°C, its thermal stability drops to 42% (Critical risk). The L8S8 hexadecameric structure loses CO₂ affinity under drought conditions, and UV-B radiation causes oxidative damage to the active site. Monitoring HSP70 expression is key to detecting heat-induced RuBisCO degradation early.',
    'irrigation': 'For a 40°C forecast scenario, I recommend: (1) Switch to drip irrigation at 06:00-08:00 and 18:00-20:00 to minimize evaporation. (2) Increase irrigation cycles by 40% compared to baseline. (3) Apply soil moisture sensors to target below 25% threshold. (4) Use quantum-optimized scheduling with 7-day weather forecast integration. This approach can reduce water usage by 35% while maintaining yield.',
    'quantum': 'QBCRP quantum sensors use superconducting quantum interference devices (SQUIDs) to measure soil electromagnetic signatures with nanometer precision. This enables real-time monitoring of: soil moisture at 15cm depth (±0.5% accuracy), root zone ion concentrations, microbial activity biomarkers, and protein denaturation indicators. Data is processed through quantum-classical hybrid algorithms for sub-second risk assessment.',
  };

  String _generateReply(String query) {
    final q = query.toLowerCase();
    if (q.contains('heat') || q.contains('temperature')) return _autoReplies['heat']!;
    if (q.contains('rubisco') || q.contains('protein')) return _autoReplies['rubisco']!;
    if (q.contains('irrigation') || q.contains('water')) return _autoReplies['irrigation']!;
    if (q.contains('quantum') || q.contains('sensor')) return _autoReplies['quantum']!;
    return 'That\'s a great question! Based on current QBCRP data analysis, I can tell you that our quantum sensors are detecting moderate environmental stress indicators in your region. For a more specific analysis, please provide your crop type, location, and the specific concern you\'d like me to investigate. I can then generate a detailed report with personalized recommendations.';
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _inputCtrl.clear();

    setState(() {
      _messages.add(_Message(text: text, isUser: true, time: DateTime.now()));
      _isTyping = true;
    });

    _scroll();
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add(_Message(text: _generateReply(text), isUser: false, time: DateTime.now()));
      });
      _scroll();
    }
  }

  void _scroll() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QAppBar(
        title: 'AI Assistant',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: QColors.accent.withOpacity(0.15),
                borderRadius: QRadius.sm_,
                border: Border.all(color: QColors.accent.withOpacity(0.3)),
              ),
              child: Row(children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(color: QColors.accent, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text('Quantum AI', style: QTextStyles.caption.copyWith(color: QColors.accent)),
              ]),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0) + (_messages.length == 1 ? 1 : 0),
              itemBuilder: (ctx, i) {
                // Suggestions (after first message)
                if (i == 1 && _messages.length == 1) {
                  return _buildSuggestions();
                }

                final msgIdx = _messages.length == 1 ? i : i - (_messages.length == 1 ? 1 : 0);

                // Typing indicator
                if (_isTyping && i == _messages.length + (_messages.length == 1 ? 1 : 0)) {
                  return _buildTypingIndicator();
                }

                if (msgIdx >= _messages.length) return const SizedBox();
                final msg = _messages[msgIdx];
                return _buildBubble(msg);
              },
            ),
          ),

          // Input area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: QColors.bgCard,
              border: Border(top: BorderSide(color: QColors.border)),
            ),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _inputCtrl,
                  style: QTextStyles.body,
                  maxLines: 3,
                  minLines: 1,
                  onSubmitted: _sendMessage,
                  decoration: InputDecoration(
                    hintText: 'Ask about climate risk, proteins, crops…',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _sendMessage(_inputCtrl.text),
                child: Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [QColors.primary, QColors.secondary]),
                    borderRadius: QRadius.sm_,
                  ),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(_Message msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!msg.isUser) ...[
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [QColors.primary, QColors.secondary]),
              ),
              child: const Icon(Icons.psychology, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: msg.isUser
                    ? const LinearGradient(colors: [QColors.primary, QColors.secondary],
                        begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: msg.isUser ? null : QColors.bgCardLight,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
                  bottomRight: Radius.circular(msg.isUser ? 4 : 16),
                ),
                border: msg.isUser ? null : Border.all(color: QColors.border),
              ),
              child: Text(
                msg.text,
                style: msg.isUser
                    ? QTextStyles.body.copyWith(color: Colors.white)
                    : QTextStyles.bodySecondary.copyWith(height: 1.6),
              ),
            ),
          ),
          if (msg.isUser) ...[
            const SizedBox(width: 10),
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [QColors.warning, QColors.riskHigh]),
              ),
              child: const Center(child: Text('AS', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [QColors.primary, QColors.secondary])),
          child: const Icon(Icons.psychology, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: QColors.bgCardLight,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomRight: Radius.circular(16), bottomLeft: Radius.circular(4)),
            border: Border.all(color: QColors.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _dot(0), const SizedBox(width: 4), _dot(1), const SizedBox(width: 4), _dot(2),
          ]),
        ),
      ]),
    );
  }

  Widget _dot(int delay) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay * 150),
      builder: (_, v, __) => Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
          color: QColors.primary.withOpacity(0.4 + v * 0.6),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Suggested Questions', style: QTextStyles.caption),
        const SizedBox(height: 8),
        ..._suggestions.map((s) => GestureDetector(
          onTap: () => _sendMessage(s),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: QColors.bgCard,
              borderRadius: QRadius.md_,
              border: Border.all(color: QColors.primary.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.arrow_forward_ios, color: QColors.primary, size: 12),
              const SizedBox(width: 8),
              Expanded(child: Text(s, style: QTextStyles.small.copyWith(color: QColors.primary))),
            ]),
          ),
        )),
      ]),
    );
  }
}

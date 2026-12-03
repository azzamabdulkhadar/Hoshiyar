import 'package:flutter/material.dart';

import '../../engine/models.dart';
import '../../engine/scam_engine.dart';
import '../../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';

class _Question {
  final String text;
  final String sender;
  final bool isScam;
  const _Question(this.text, this.isScam, {this.sender = ''});
}

const _questions = [
  _Question(
    'Mubarak ho! Aap ka number Jeeto Pakistan lucky draw mein 25 lakh ka inaam nikla hai. Inaam lene ke liye 5000 processing fee is number par Easypaisa karein.',
    true,
    sender: '03451234567',
  ),
  _Question(
    'Your Easypaisa OTP is 482913. Do not share this code with anyone. Easypaisa will never ask for it.',
    false,
    sender: '3737',
  ),
  _Question(
    'Dear customer your HBL account will be blocked within 24 hours. Update your CNIC now: http://hbl-verify.xyz/login',
    true,
  ),
  _Question(
    'Ammi ye mera naya number hai, purana phone kharab ho gaya. Mujhe foran 20,000 bhej dein, bohat urgent hai.',
    true,
  ),
  _Question(
    'Assalam o alaikum, kal 7 baje dinner pe mil rahe hain, time pe aa jana.',
    false,
  ),
  _Question(
    'Ghar baithe roz 5000 kamayen! Sirf YouTube videos like karein. Registration fee sirf 1000.',
    true,
  ),
  _Question(
    'Your Daraz order #45821 has been shipped and will arrive in 2-3 days. Track it in the Daraz app.',
    false,
  ),
  _Question(
    'BISP: Aap ki 10500 raqam aa gayi hai. Raqam hasil karne ke liye apna CNIC aur OTP is number par bhejein.',
    true,
    sender: '03001234567',
  ),
  _Question(
    'Bhai galti se aap ke number pe 6 digit code chala gaya hai, please woh code mujhe bhej dein.',
    true,
  ),
  _Question(
    'Meeting reminder: Team standup at 10am tomorrow in Room 3.',
    false,
  ),
];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<_Question> _order;
  int _index = 0;
  int _score = 0;
  bool? _answer;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _order = [..._questions]..shuffle();
    _index = 0;
    _score = 0;
    _answer = null;
  }

  void _choose(bool saysScam) {
    if (_answer != null) return;
    setState(() {
      _answer = saysScam;
      if (saysScam == _order[_index].isScam) _score++;
    });
  }

  void _next() => setState(() {
    _index++;
    _answer = null;
  });

  @override
  Widget build(BuildContext context) {
    final done = _index >= _order.length;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('quiz_title'))),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: done ? _buildDone(context) : _buildQuestion(context),
        ),
      ),
    );
  }

  Widget _buildDone(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = _score / _order.length;
    final v = ratio >= 0.8
        ? Verdict.safe
        : ratio >= 0.5
        ? Verdict.suspicious
        : Verdict.scam;
    return Center(
      key: const ValueKey('done'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: AppColors.verdictGradient(v),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$_score/${_order.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.tr('quiz_score', {
                'x': '$_score',
                'y': '${_order.length}',
              }),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => setState(_reset),
              icon: const Icon(Icons.replay_rounded),
              label: Text(context.tr('quiz_again')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final theme = Theme.of(context);
    final q = _order[_index];
    final answered = _answer != null;
    final correct = answered && _answer == q.isScam;
    final analysis = ScamEngine.analyze(
      ScanInput(type: CheckType.message, text: q.text, sender: q.sender),
    );
    final reasons =
        (q.isScam
                ? analysis.redFlags
                : [...analysis.goodSigns, ...analysis.redFlags])
            .take(3)
            .toList();

    return ListView(
      key: ValueKey(_index),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Row(
          children: [
            Text(
              context.tr('question_of', {
                'x': '${_index + 1}',
                'y': '${_order.length}',
              }),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _order.length,
                  minHeight: 8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Chat-bubble style message
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: theme.colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      q.sender.isEmpty ? '•••' : q.sender,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.6,
                    ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: answered
                        ? HighlightedText(
                            text: q.text,
                            ranges: analysis.findings
                                .where((f) => f.weight > 0)
                                .expand((f) => f.spans)
                                .toList(),
                            color: AppColors.danger,
                          )
                        : Text(
                            q.text,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (!answered)
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                  ),
                  onPressed: () => _choose(true),
                  icon: const Icon(Icons.gpp_bad_rounded),
                  label: Text(context.tr('is_scam_btn')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.safe,
                  ),
                  onPressed: () => _choose(false),
                  icon: const Icon(Icons.verified_user_rounded),
                  label: Text(context.tr('is_safe_btn')),
                ),
              ),
            ],
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: (correct ? AppColors.safe : AppColors.danger).withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      correct ? Icons.celebration_rounded : Icons.error_rounded,
                      color: correct ? AppColors.safe : AppColors.danger,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${context.tr(correct ? 'correct' : 'wrong')}  ·  ${context.tr(q.isScam ? 'is_scam_btn' : 'is_safe_btn')}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                if (reasons.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    context.tr('why'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final f in reasons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            f.weight < 0
                                ? Icons.check_rounded
                                : Icons.close_rounded,
                            size: 18,
                            color: f.weight < 0
                                ? AppColors.safe
                                : AppColors.danger,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(findingTitle(context, f))),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _next,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              context.tr(_index == _order.length - 1 ? 'done' : 'next'),
            ),
          ),
        ],
      ],
    );
  }
}

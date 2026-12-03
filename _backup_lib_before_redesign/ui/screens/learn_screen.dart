import 'package:flutter/material.dart';

import '../../engine/models.dart';
import '../../l10n/l10n.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets.dart';
import 'quiz_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static const _types = [
    ('st_prize', Icons.card_giftcard_rounded, Color(0xFFE53935)),
    ('st_bank', Icons.account_balance_wallet_rounded, Color(0xFF6C47FF)),
    ('st_bisp', Icons.account_balance_rounded, Color(0xFF00A86B)),
    ('st_relative', Icons.family_restroom_rounded, Color(0xFFF79009)),
    ('st_job', Icons.work_rounded, Color(0xFF0091EA)),
    ('st_wrong', Icons.swap_horiz_rounded, Color(0xFFD81B60)),
    ('st_courier', Icons.local_shipping_rounded, Color(0xFF795548)),
    ('st_whatsapp', Icons.chat_rounded, Color(0xFF25D366)),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('learn_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Pressable(
            onTap: () =>
                Navigator.of(context).push(fadeSlideRoute(const QuizScreen())),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF7971E), Color(0xFFE53935)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('quiz_title'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('quiz_sub'),
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            context.tr('quiz_start'),
                            style: const TextStyle(
                              color: Color(0xFFE53935),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.quiz_rounded,
                    size: 72,
                    color: Colors.white54,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(context.tr('scam_types_title')),
          for (final (key, icon, color) in _types) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(72, 0, 16, 16),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color),
                  ),
                  title: Text(
                    context.tr(key),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.tr('${key}_d'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          SectionTitle(context.tr('tip_title')),
          for (var i = 1; i <= 8; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.safe,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr('tip$i'),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => openCheck(context, CheckType.message),
            icon: const Icon(Icons.radar_rounded),
            label: Text(context.tr('check_message_title')),
          ),
        ],
      ),
    );
  }
}

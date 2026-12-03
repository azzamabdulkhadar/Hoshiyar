import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/models.dart';
import '../l10n/l10n.dart';
import 'theme.dart';

String verdictLabel(BuildContext c, Verdict v) => c.tr('verdict_${v.name}');

String typeLabel(BuildContext c, CheckType t) => c.tr('type_${t.name}');

String findingTitle(BuildContext c, Finding f) =>
    c.tr('f_${f.id}', {'x': f.detail ?? ''});

String findingDesc(BuildContext c, Finding f) =>
    c.tr('f_${f.id}_d', {'x': f.detail ?? ''});

/// Small scale-down animation on press, used for tappable cards.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Animated semicircle gauge showing the 0–100 risk score.
class RiskGauge extends StatelessWidget {
  final int score;
  final Verdict verdict;
  final double size;
  final Color trackColor;
  const RiskGauge({
    super.key,
    required this.score,
    required this.verdict,
    this.size = 180,
    this.trackColor = const Color(0x33FFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size * 0.62,
        child: CustomPaint(
          painter: _GaugePainter(v, trackColor),
          child: Align(
            alignment: const Alignment(0, 0.75),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(v * 100).round()}',
                  style: TextStyle(
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                Text(
                  context.tr('risk_score'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final Color track;
  _GaugePainter(this.value, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.075;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.width - stroke,
    );
    final bg = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, bg);
    final fg = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    if (value > 0.005)
      canvas.drawArc(rect, math.pi, math.pi * value, false, fg);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value;
}

/// Shows [text] with red-flag ranges highlighted.
class HighlightedText extends StatelessWidget {
  final String text;
  final List<TextSpanRange> ranges;
  final Color color;
  final TextStyle? style;
  const HighlightedText({
    super.key,
    required this.text,
    required this.ranges,
    required this.color,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyLarge!;
    final sorted =
        ranges
            .where(
              (r) => r.start >= 0 && r.end <= text.length && r.end > r.start,
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final merged = <TextSpanRange>[];
    for (final r in sorted) {
      if (merged.isNotEmpty && r.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add(TextSpanRange(last.start, math.max(last.end, r.end)));
      } else {
        merged.add(r);
      }
    }
    final spans = <InlineSpan>[];
    var i = 0;
    for (final r in merged) {
      if (r.start > i) spans.add(TextSpan(text: text.substring(i, r.start)));
      spans.add(
        TextSpan(
          text: text.substring(r.start, r.end),
          style: TextStyle(
            backgroundColor: color.withValues(alpha: 0.18),
            color: color,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: color.withValues(alpha: 0.6),
          ),
        ),
      );
      i = r.end;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return SelectableText.rich(
      TextSpan(style: base.copyWith(height: 1.55), children: spans),
    );
  }
}

/// Image-friendly card that is captured and shared to warn family members.
class WarningCard extends StatelessWidget {
  final ScanResult result;
  const WarningCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final preview = result.input.preview;
    final flags = result.redFlags.take(3).toList();
    return Container(
      width: 360,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.verdictGradient(result.verdict),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppColors.verdictIcon(result.verdict),
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.verdict == Verdict.scam
                      ? context.tr('warning_card_title')
                      : verdictLabel(context, result.verdict),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${result.score}/100',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '"$preview"',
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF1D2030),
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final f in flags)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      findingTitle(context, f),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (result.verdict == Verdict.scam) ...[
            const SizedBox(height: 6),
            Text(
              context.tr('warning_card_body'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.shield_rounded, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.tr('warning_card_footer'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Brand logo: shield with gradient.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    // Depend on the theme so this (often const) widget rebuilds when the
    // color theme changes.
    Theme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.35),
            blurRadius: size * 0.4,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Icon(
        Icons.shield_moon_rounded,
        color: Colors.white,
        size: size * 0.58,
      ),
    );
  }
}

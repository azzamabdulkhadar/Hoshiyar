import 'call_analyzer.dart';
import 'email_analyzer.dart';
import 'link_analyzer.dart';
import 'models.dart';
import 'official_data.dart';
import 'rules.dart';

/// Offline scam detection engine. Pure Dart, no network, deterministic.
class ScamEngine {
  static const scamThreshold = 60;
  static const suspiciousThreshold = 25;

  /// Guesses what the user pasted and builds a [ScanInput] for it.
  static ScanInput autoDetect(String raw) {
    final text = raw.trim();
    final compact = text.replaceAll(RegExp(r'[\s\-().]'), '');
    if (RegExp(r'^\+?\d{3,15}$').hasMatch(compact)) {
      return ScanInput(type: CheckType.call, number: text);
    }
    final links = extractLinks(text);
    if (links.length == 1 && links.first.raw.length >= text.length - 2) {
      return ScanInput(type: CheckType.link, text: text);
    }
    final fromLine = RegExp(
      r'^from:\s*(.+)$',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(text);
    if (fromLine != null) {
      final subject =
          RegExp(
            r'^subject:\s*(.+)$',
            caseSensitive: false,
            multiLine: true,
          ).firstMatch(text)?.group(1) ??
          '';
      final replyTo =
          RegExp(
            r'^reply-to:\s*(.+)$',
            caseSensitive: false,
            multiLine: true,
          ).firstMatch(text)?.group(1) ??
          '';
      return ScanInput(
        type: CheckType.email,
        sender: fromLine.group(1)!.trim(),
        subject: subject.trim(),
        replyTo: replyTo.trim(),
        text: text,
      );
    }
    return ScanInput(type: CheckType.message, text: text);
  }

  static ScanResult analyze(ScanInput input) {
    final findings = <Finding>[];
    final text = input.text;

    // 1. Script rules on the main text (and email subject).
    findings.addAll(_runRules(text));
    if (input.type == CheckType.email && input.subject.trim().isNotEmpty) {
      for (final f in _runRules(input.subject)) {
        if (!findings.any((e) => e.id == f.id)) {
          findings.add(
            Finding(id: f.id, category: f.category, weight: f.weight),
          );
        }
      }
    }

    // 2. Links.
    findings.addAll(analyzeLinks(text));

    // 3. Brand being referenced.
    final mentionSource = '${input.subject} ${input.sender} $text';
    Brand? brand;
    for (final b in brands) {
      if (b.mention.hasMatch(mentionSource)) {
        brand = b;
        break;
      }
    }
    final lookalike = findings
        .where((f) => f.id == 'link_lookalike')
        .firstOrNull;
    if (lookalike != null) {
      brand =
          brands.where((b) => b.name == lookalike.detail).firstOrNull ?? brand;
    }
    if (brand != null) {
      final spans = brand.mention
          .allMatches(text)
          .map((m) => TextSpanRange(m.start, m.end))
          .toList();
      findings.add(
        Finding(
          id: 'brand',
          category: 'brand',
          weight: 5,
          detail: brand.name,
          spans: spans,
        ),
      );
    }

    // 4. Type-specific checks.
    switch (input.type) {
      case CheckType.message:
        findings.addAll(_senderChecks(input.sender, brand));
      case CheckType.email:
        findings.addAll(analyzeEmailHeaders(input));
      case CheckType.call:
        final mentionsOfficial =
            brand != null || findings.any((f) => f.category == 'authority');
        findings.addAll(
          analyzeCallNumber(input.number, mentionsOfficial: mentionsOfficial),
        );
      case CheckType.link:
        break;
    }

    // 5. Combination boosts.
    final hasSafety = findings.any((f) => f.category == 'safe');
    final riskyCategories = findings
        .where((f) => f.weight >= 15)
        .map((f) => f.category)
        .toSet();
    const platforms = {'whatsapp', 'google', 'facebook'};
    final impersonable =
        brand != null &&
        (!platforms.contains(brand.key) ||
            findings.any((f) => f.id == 'link_lookalike'));
    if (!hasSafety &&
        impersonable &&
        findings.any(
          (f) => const {
            'otp',
            'pin',
            'payment',
            'kyc',
            'wrong_transfer',
            'personal',
            'has_link',
          }.contains(f.id),
        )) {
      findings.add(
        Finding(
          id: 'impersonation',
          category: 'brand',
          weight: 15,
          detail: brand.name,
        ),
      );
    }
    if (!hasSafety && riskyCategories.length >= 3) {
      findings.add(const Finding(id: 'combo', category: 'combo', weight: 15));
    }

    final raw = findings.fold<int>(0, (s, f) => s + f.weight);
    final score = raw.clamp(0, 100);
    final verdict = score >= scamThreshold
        ? Verdict.scam
        : score >= suspiciousThreshold
        ? Verdict.suspicious
        : Verdict.safe;

    findings.sort((a, b) => b.weight.compareTo(a.weight));
    return ScanResult(
      input: input,
      score: score,
      verdict: verdict,
      findings: findings,
      advice: _advice(findings, verdict, input.type, brand),
      brandName: brand?.name,
      brandHelpline: brand?.helpline,
    );
  }

  static List<Finding> _runRules(String text) {
    final out = <Finding>[];
    if (text.trim().isEmpty) return out;
    for (final rule in textRules) {
      final spans = <TextSpanRange>[];
      for (final p in rule.patterns) {
        for (final m in p.allMatches(text)) {
          if (m.end > m.start) spans.add(TextSpanRange(m.start, m.end));
        }
      }
      if (spans.isNotEmpty) {
        out.add(
          Finding(
            id: rule.id,
            category: rule.category,
            weight: rule.weight,
            spans: spans,
          ),
        );
      }
    }
    return out;
  }

  static List<Finding> _senderChecks(String rawSender, Brand? brand) {
    final s = rawSender.trim().toLowerCase().replaceAll(RegExp(r'[\s\-]'), '');
    if (s.isEmpty) return const [];
    for (final b in brands) {
      if (b.senders.contains(s)) {
        return [
          Finding(
            id: 'official_sender',
            category: 'safe',
            weight: -15,
            detail: b.name,
          ),
        ];
      }
    }
    final n = normalizeNumber(rawSender);
    if (brand != null &&
        (isPakMobile(n) || (n.startsWith('+') && n.length > 8))) {
      return [
        Finding(
          id: 'fake_sender',
          category: 'brand',
          weight: 30,
          detail: brand.name,
        ),
      ];
    }
    if (n.startsWith('+') && !n.startsWith('+92')) {
      return const [
        Finding(id: 'call_international', category: 'call', weight: 10),
      ];
    }
    return const [];
  }

  static List<String> _advice(
    List<Finding> f,
    Verdict v,
    CheckType type,
    Brand? brand,
  ) {
    final ids = f.where((e) => e.weight > 0).map((e) => e.id).toSet();
    final cats = f.where((e) => e.weight > 0).map((e) => e.category).toSet();
    final out = <String>[];
    if (v == Verdict.safe) {
      out.add('a_safe');
      return out;
    }
    if (ids.contains('otp') ||
        ids.contains('pin') ||
        ids.contains('wa_hijack') ||
        ids.contains('personal')) {
      out.add('a_otp');
    }
    if (cats.contains('link') || ids.contains('has_link')) out.add('a_link');
    if (cats.contains('money') || ids.contains('prize')) out.add('a_pay');
    if (ids.contains('relative')) out.add('a_relative');
    if (ids.contains('remote')) out.add('a_remote');
    if (ids.contains('job') || ids.contains('crypto')) out.add('a_job');
    if (ids.contains('wrong_transfer')) out.add('a_wrong_transfer');
    if (type == CheckType.email) out.add('a_email');
    if (type == CheckType.call) out.add('a_call');
    if (brand != null) {
      out.add(brand.helpline != null ? 'a_brand_helpline' : 'a_brand');
    }
    if (v == Verdict.scam) {
      out.add('a_block');
      out.add('a_report');
    } else {
      out.add('a_suspicious');
    }
    return out;
  }
}

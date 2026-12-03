enum CheckType { message, link, email, call }

enum Verdict { safe, suspicious, scam }

/// A character range inside the main text of a [ScanInput], used to highlight red flags.
class TextSpanRange {
  final int start;
  final int end;
  const TextSpanRange(this.start, this.end);
}

/// One reason that raised (or lowered) the risk score.
/// [id] maps to the localization key `f_<id>`.
class Finding {
  final String id;
  final String category;
  final int weight;
  final String? detail;
  final List<TextSpanRange> spans;

  const Finding({
    required this.id,
    required this.category,
    required this.weight,
    this.detail,
    this.spans = const [],
  });

  bool get isPositive => weight < 0;
}

/// What the user wants checked. [text] is the main body (message, link, email body, or call script).
class ScanInput {
  final CheckType type;
  final String text;
  final String sender; // message sender / email From
  final String subject; // email subject
  final String number; // call number
  final String replyTo; // email Reply-To

  const ScanInput({
    required this.type,
    this.text = '',
    this.sender = '',
    this.subject = '',
    this.number = '',
    this.replyTo = '',
  });

  bool get isEmpty =>
      text.trim().isEmpty &&
      sender.trim().isEmpty &&
      subject.trim().isEmpty &&
      number.trim().isEmpty;

  /// Short label for history lists.
  String get preview {
    final parts = [
      number,
      sender,
      subject,
      text,
    ].map((e) => e.trim()).where((e) => e.isNotEmpty).join(' · ');
    final oneLine = parts.replaceAll(RegExp(r'\s+'), ' ');
    return oneLine.length > 120 ? '${oneLine.substring(0, 120)}…' : oneLine;
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'text': text,
    'sender': sender,
    'subject': subject,
    'number': number,
    'replyTo': replyTo,
  };

  factory ScanInput.fromJson(Map<String, dynamic> j) => ScanInput(
    type: CheckType.values.firstWhere(
      (t) => t.name == j['type'],
      orElse: () => CheckType.message,
    ),
    text: j['text'] ?? '',
    sender: j['sender'] ?? '',
    subject: j['subject'] ?? '',
    number: j['number'] ?? '',
    replyTo: j['replyTo'] ?? '',
  );
}

class ScanResult {
  final ScanInput input;
  final int score; // 0..100
  final Verdict verdict;
  final List<Finding> findings;
  final List<String> advice; // localization keys `a_<id>`
  final String? brandName; // impersonated brand, if any
  final String? brandHelpline;

  const ScanResult({
    required this.input,
    required this.score,
    required this.verdict,
    required this.findings,
    required this.advice,
    this.brandName,
    this.brandHelpline,
  });

  List<Finding> get redFlags => findings.where((f) => f.weight > 0).toList();
  List<Finding> get goodSigns => findings.where((f) => f.weight < 0).toList();
  List<Finding> get notes => findings.where((f) => f.weight == 0).toList();
}

/// Saved history entry. Findings are recomputed from [input] when opened.
class HistoryEntry {
  final String id;
  final ScanInput input;
  final int score;
  final Verdict verdict;
  final DateTime at;

  const HistoryEntry({
    required this.id,
    required this.input,
    required this.score,
    required this.verdict,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'input': input.toJson(),
    'score': score,
    'verdict': verdict.name,
    'at': at.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    id: j['id'],
    input: ScanInput.fromJson(Map<String, dynamic>.from(j['input'])),
    score: j['score'],
    verdict: Verdict.values.firstWhere(
      (v) => v.name == j['verdict'],
      orElse: () => Verdict.suspicious,
    ),
    at: DateTime.tryParse(j['at'] ?? '') ?? DateTime.now(),
  );
}

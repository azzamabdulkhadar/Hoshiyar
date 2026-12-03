import 'models.dart';
import 'official_data.dart';

String normalizeNumber(String raw) {
  var s = raw.trim().replaceAll(RegExp(r'[\s\-().]'), '');
  if (s.startsWith('00')) s = '+${s.substring(2)}';
  return s;
}

bool isPakMobile(String n) => RegExp(r'^(\+92|92|0)?3\d{9}$').hasMatch(n);

Brand? officialBrandForNumber(String n) {
  final digits = n.replaceAll(RegExp(r'\D'), '');
  for (final b in brands) {
    final h = b.helpline;
    if (h == null) continue;
    final hd = h.replaceAll(RegExp(r'\D'), '');
    if (digits == hd) return b;
    // UAN numbers are often dialed without the 021 area code.
    if (hd.startsWith('021') && digits == hd.substring(3)) return b;
  }
  return null;
}

/// Checks the caller's number. [mentionsOfficial] is true when the call script claims
/// to be a bank, wallet or government office.
List<Finding> analyzeCallNumber(String raw, {required bool mentionsOfficial}) {
  final out = <Finding>[];
  final s = raw.trim().toLowerCase();
  if (s.isEmpty) return out;
  if (RegExp(r'(private|unknown|hidden|no\s*caller|restricted)').hasMatch(s)) {
    out.add(const Finding(id: 'call_hidden', category: 'call', weight: 15));
    return out;
  }
  final n = normalizeNumber(raw);
  final digits = n.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 3 || digits.length > 15) {
    out.add(const Finding(id: 'call_invalid', category: 'call', weight: 10));
    return out;
  }

  final official = officialBrandForNumber(n);
  if (official != null) {
    out.add(
      Finding(
        id: 'call_official',
        category: 'call',
        weight: -10,
        detail: official.name,
      ),
    );
    out.add(const Finding(id: 'call_spoof_note', category: 'call', weight: 0));
    return out;
  }

  if (n.startsWith('+') && !n.startsWith('+92')) {
    final code = n.substring(1);
    final isWangiri = wangiriCodes.any((c) => code.startsWith(c));
    if (isWangiri) {
      out.add(
        Finding(
          id: 'call_wangiri',
          category: 'call',
          weight: 40,
          detail: '+${wangiriCodes.firstWhere((c) => code.startsWith(c))}',
        ),
      );
    } else {
      out.add(
        const Finding(id: 'call_international', category: 'call', weight: 15),
      );
    }
  }

  if (isPakMobile(n) && mentionsOfficial) {
    out.add(
      const Finding(id: 'call_mobile_official', category: 'call', weight: 30),
    );
  }
  return out;
}

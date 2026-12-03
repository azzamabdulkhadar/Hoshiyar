import 'models.dart';
import 'official_data.dart';

class FoundLink {
  final String raw;
  final int start;
  final int end;
  const FoundLink(this.raw, this.start, this.end);
}

final _urlPattern = RegExp(
  r'((https?://|www\.)[^\s<>"]+|\b[a-z0-9][a-z0-9-]*(\.[a-z0-9-]+)*\.[a-z]{2,24}(/[^\s<>"]*)?)',
  caseSensitive: false,
);

final _emailLike = RegExp(r'[^\s@]+@[^\s@]+\.[a-z]{2,}', caseSensitive: false);

const _knownTlds = {
  'com',
  'pk',
  'net',
  'org',
  'io',
  'me',
  'co',
  'ly',
  'gl',
  'cc',
  'in',
  'ae',
  'uk',
  'us',
  'app',
  'dev',
  'gov',
  'edu',
  'biz',
  'ru',
  'cn',
  'be',
  'to',
  'id',
  'ws',
  'fr',
  'de',
  'sa',
  'qa',
  'tv',
  'gd',
  'at',
  ...riskyTlds,
};

/// Finds URLs and bare domains in free text.
List<FoundLink> extractLinks(String text) {
  final emailRanges = _emailLike
      .allMatches(text)
      .map((m) => TextSpanRange(m.start, m.end))
      .toList();
  final out = <FoundLink>[];
  for (final m in _urlPattern.allMatches(text)) {
    if (emailRanges.any((r) => m.start >= r.start && m.start < r.end)) continue;
    var raw = m.group(0)!;
    raw = raw.replaceAll(RegExp(r'[.,;:!?)\]]+$'), '');
    final hasScheme =
        raw.toLowerCase().startsWith('http') ||
        raw.toLowerCase().startsWith('www.');
    if (!hasScheme) {
      // Bare words like "e.g" or "Rs.500" are not links: require a known TLD.
      final host = raw.split('/').first.toLowerCase();
      final tld = host.split('.').last;
      if (!_knownTlds.contains(tld)) continue;
      if (RegExp(r'^\d+(\.\d+)*$').hasMatch(host)) continue;
    }
    out.add(FoundLink(raw, m.start, m.start + raw.length));
  }
  return out;
}

String hostOf(String raw) {
  var s = raw.trim();
  if (!RegExp(r'^[a-z]+://', caseSensitive: false).hasMatch(s)) {
    s = 'http://$s';
  }
  final uri = Uri.tryParse(s);
  var host = (uri?.host ?? '').toLowerCase();
  if (host.isEmpty) {
    host = s
        .replaceFirst(RegExp(r'^[a-z]+://', caseSensitive: false), '')
        .split(RegExp(r'[/?#:]'))
        .first
        .toLowerCase();
  }
  if (host.startsWith('www.')) host = host.substring(4);
  return host;
}

bool isOfficialHost(String host, Brand b) =>
    b.domains.any((d) => host == d || host.endsWith('.$d'));

Brand? officialBrandForHost(String host) {
  for (final b in brands) {
    if (isOfficialHost(host, b)) return b;
  }
  return null;
}

/// Undo common look-alike tricks: hbI→hbl, 0→o, rn→m, vv→w.
String normalizeLookalike(String s) => s
    .toLowerCase()
    .replaceAll('0', 'o')
    .replaceAll('1', 'l')
    .replaceAll('3', 'e')
    .replaceAll('5', 's')
    .replaceAll('rn', 'm')
    .replaceAll('vv', 'w')
    .replaceAll('-', '');

int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Returns the brand that [host] appears to imitate, or null.
Brand? impersonatedBrand(String host) {
  if (officialBrandForHost(host) != null) return null;
  final labels = host.split('.');
  final normalizedHost = normalizeLookalike(host);
  final normLabels = normalizeLookalike(labels.join(' ')).split(' ');
  for (final b in brands) {
    for (final t in b.tokens) {
      if (t.length <= 4) {
        // Short tokens (hbl, pta, tcs): match whole label parts only.
        // Also try i→l, because a capital I looks like l (hbI.com).
        final variants = {
          ...normLabels,
          ...normLabels.map((l) => l.replaceAll('i', 'l')),
        };
        final suspiciousSuffix = RegExp(
          '^$t(secure|verify|verification|online|login|support|bank|app|pk|update|help|care|service|reward)',
        );
        if (variants.contains(t) ||
            variants.any((l) => suspiciousSuffix.hasMatch(l))) {
          return b;
        }
        continue;
      }
      if (normalizedHost.contains(t)) return b;
      for (final l in normLabels) {
        if (l.length >= t.length - 2 &&
            l.length <= t.length + 2 &&
            levenshtein(l, t) <= (t.length >= 8 ? 2 : 1)) {
          return b;
        }
      }
    }
  }
  return null;
}

/// Analyzes all links in [text]. Spans are relative to [text].
List<Finding> analyzeLinks(String text) {
  final links = extractLinks(text);
  final findings = <String, Finding>{};
  void add(String id, int w, FoundLink l, {String? detail}) {
    final existing = findings[id];
    final span = TextSpanRange(l.start, l.end);
    findings[id] = Finding(
      id: id,
      category: 'link',
      weight: w,
      detail: existing?.detail ?? detail,
      spans: [...?existing?.spans, span],
    );
  }

  for (final l in links) {
    final lower = l.raw.toLowerCase();
    final host = hostOf(l.raw);
    if (host.isEmpty) continue;
    final official = officialBrandForHost(host);
    if (official != null) {
      add('link_official', -15, l, detail: official.name);
      if (lower.startsWith('http://')) add('link_http', 10, l);
      continue;
    }
    add('has_link', 8, l, detail: host);

    if (urlShorteners.contains(host)) add('link_short', 20, l, detail: host);
    if (RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) {
      add('link_ip', 30, l);
    }
    if (host.contains('xn--') || RegExp(r'[^\x00-\x7F]').hasMatch(host)) {
      add('link_puny', 30, l);
    }
    final tld = host.split('.').last;
    if (riskyTlds.contains(tld)) add('link_tld', 20, l, detail: '.$tld');
    if (lower.startsWith('http://')) add('link_http', 10, l);
    if (l.raw.contains('@')) add('link_at', 25, l);
    if ('.'.allMatches(host).length >= 4) add('link_subdomains', 10, l);
    if (l.raw.length > 100) add('link_long', 5, l);
    if (RegExp(
      r'(login|signin|verify|secure|update|account|bonus|gift|claim|reward|prize|wallet|kyc|unlock|free)',
      caseSensitive: false,
    ).hasMatch(lower)) {
      add('link_keywords', 10, l);
    }
    final fake = impersonatedBrand(host);
    if (fake != null) add('link_lookalike', 45, l, detail: fake.name);
  }
  return findings.values.toList();
}

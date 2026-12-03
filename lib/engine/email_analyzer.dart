import 'link_analyzer.dart';
import 'models.dart';
import 'official_data.dart';

class ParsedSender {
  final String displayName;
  final String address;
  String get domain =>
      address.contains('@') ? address.split('@').last.toLowerCase() : '';
  const ParsedSender(this.displayName, this.address);
}

ParsedSender parseSender(String raw) {
  final s = raw.trim();
  final angle = RegExp(r'^(.*)<\s*([^>]+)\s*>').firstMatch(s);
  if (angle != null) {
    final name = angle.group(1)!.replaceAll('"', '').trim();
    return ParsedSender(name, angle.group(2)!.trim());
  }
  final addr = RegExp(r'[^\s<>"]+@[^\s<>"]+').firstMatch(s)?.group(0) ?? '';
  final name = s.replaceAll(addr, '').replaceAll('"', '').trim();
  return ParsedSender(name, addr);
}

/// Sender/header checks for emails. Body text is analyzed separately by the engine.
List<Finding> analyzeEmailHeaders(ScanInput input) {
  final out = <Finding>[];
  final from = parseSender(input.sender);
  final domain = from.domain;
  // Who the email claims to be: display name and subject (and the local part, e.g. hbl.support@gmail.com).
  final claimsText =
      '${from.displayName} ${input.subject} ${from.address.split('@').first.replaceAll(RegExp(r'[._-]'), ' ')}';

  Brand? claimed;
  for (final b in brands) {
    if (b.mention.hasMatch(claimsText)) {
      claimed = b;
      break;
    }
  }

  if (domain.isNotEmpty) {
    final official = officialBrandForHost(domain);
    final fake = impersonatedBrand(domain);
    if (freeMailDomains.contains(domain)) {
      if (claimed != null &&
          claimed.key != 'google' &&
          claimed.key != 'microsoft' &&
          claimed.key != 'apple') {
        out.add(
          Finding(
            id: 'email_freemail',
            category: 'email',
            weight: 35,
            detail: claimed.name,
          ),
        );
      }
    } else if (official != null) {
      out.add(
        Finding(
          id: 'email_official',
          category: 'email',
          weight: -15,
          detail: official.name,
        ),
      );
    } else if (fake != null) {
      out.add(
        Finding(
          id: 'email_lookalike',
          category: 'email',
          weight: 45,
          detail: '${fake.name} ($domain)',
        ),
      );
    } else if (claimed != null) {
      out.add(
        Finding(
          id: 'email_name_mismatch',
          category: 'email',
          weight: 25,
          detail: '${claimed.name} ≠ $domain',
        ),
      );
    }
    final tld = domain.split('.').last;
    if (riskyTlds.contains(tld)) {
      out.add(
        Finding(id: 'link_tld', category: 'email', weight: 15, detail: '.$tld'),
      );
    }
  }

  if (input.replyTo.trim().isNotEmpty && domain.isNotEmpty) {
    final reply = parseSender(input.replyTo).domain;
    if (reply.isNotEmpty && reply != domain) {
      out.add(
        Finding(
          id: 'email_replyto',
          category: 'email',
          weight: 20,
          detail: reply,
        ),
      );
    }
  }

  final all = '${input.subject}\n${input.text}';
  if (RegExp(
    r'\.(exe|apk|scr|bat|cmd|js|vbs|jar|iso|img|html?|docm|xlsm|zip|rar|7z)\b',
    caseSensitive: false,
  ).hasMatch(all)) {
    out.add(
      const Finding(id: 'email_attachment', category: 'email', weight: 25),
    );
  }
  if (RegExp(
    r'\b(dear\s+(customer|user|client|member|valued|account\s*holder|sir/madam)|hello\s+user)\b',
    caseSensitive: false,
  ).hasMatch(all)) {
    out.add(const Finding(id: 'email_generic', category: 'email', weight: 10));
  }
  if (RegExp(
    r'\b(spf|dkim|dmarc)\s*=\s*(fail|softfail|none)\b',
    caseSensitive: false,
  ).hasMatch(all)) {
    out.add(
      const Finding(id: 'email_auth_fail', category: 'email', weight: 40),
    );
  }
  return out;
}

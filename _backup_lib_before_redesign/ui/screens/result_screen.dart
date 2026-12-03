import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ai/ai_checker.dart';
import '../../app_state.dart';
import '../../engine/models.dart';
import '../../engine/official_data.dart';
import '../../l10n/l10n.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets.dart';
import 'check_screen.dart';

class ResultScreen extends StatefulWidget {
  final ScanResult result;
  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _tts = FlutterTts();
  bool _speaking = false;
  bool _aiLoading = false;
  AiVerdict? _ai;
  String? _aiError;

  ScanResult get r => widget.result;

  @override
  void initState() {
    super.initState();
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setErrorHandler((_) {
      if (mounted) setState(() => _speaking = false);
    });
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  String _adviceText(String key) =>
      context.tr(key, {'x': r.brandName ?? '', 'y': r.brandHelpline ?? ''});

  Future<void> _toggleSpeak() async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    final lang = AppScope.read(context).language;
    final parts = <String>[
      verdictLabel(context, r.verdict),
      context.tr('verdict_${r.verdict.name}_sub'),
      ...r.redFlags.take(4).map((f) => findingTitle(context, f)),
      ...r.advice.take(3).map(_adviceText),
    ];
    try {
      final available = await _tts.isLanguageAvailable(lang.ttsLocale);
      await _tts.setLanguage(available == true ? lang.ttsLocale : 'en-US');
      await _tts.setSpeechRate(0.45);
      setState(() => _speaking = true);
      await _tts.speak(parts.join('. '));
    } catch (_) {
      setState(() => _speaking = false);
    }
  }

  String _shareText() => context.tr('share_text', {
    'x': verdictLabel(context, r.verdict),
    'y': '${r.score}',
    'z': r.input.preview,
  });

  Future<void> _shareWarning() async {
    final key = GlobalKey();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                child: RepaintBoundary(
                  key: key,
                  child: StringsScope(
                    strings: StringsScope.of(context),
                    child: WarningCard(result: r),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  await _captureAndShare(key);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
                icon: const Icon(Icons.share_rounded),
                label: Text(context.tr('share_warning')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _captureAndShare(GlobalKey key) async {
    final text = _shareText();
    try {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/hoshiyar_alert.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: text,
        ),
      );
    } catch (_) {
      await SharePlus.instance.share(ShareParams(text: text));
    }
  }

  Future<void> _launch(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Uri _tel(String n) =>
      Uri(scheme: 'tel', path: n.replaceAll(RegExp(r'[^\d+]'), ''));

  void _report() {
    final i = r.input;
    final origin = i.number.isNotEmpty ? i.number : i.sender;
    final body = '${origin.isNotEmpty ? '$origin ' : ''}${i.text}'.trim();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                context.tr('report_title'),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.sms_rounded)),
              title: Text(context.tr('report_pta_sms')),
              onTap: () => _launch(
                Uri.parse(
                  'sms:$reportPtaSms?body=${Uri.encodeComponent(body)}',
                ),
              ),
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.call_rounded)),
              title: Text(context.tr('report_pta_call')),
              onTap: () => _launch(_tel(reportPtaCall)),
            ),
            ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.local_police_rounded),
              ),
              title: Text(context.tr('report_nccia_call')),
              onTap: () => _launch(_tel(reportNcciaCall)),
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.public_rounded)),
              title: Text(context.tr('report_nccia_web')),
              onTap: () => _launch(Uri.parse(reportNcciaWeb)),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _runAi() async {
    final state = AppScope.read(context);
    if (!state.hasAiKey) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('ai_need_key'))));
      return;
    }
    if (!state.aiConsent) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.auto_awesome_rounded),
          title: Text(context.tr('ai_privacy_title')),
          content: Text(context.tr('ai_privacy_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(context.tr('cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(c, true),
              child: Text(context.tr('continue')),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await state.setAiConsent(true);
    }
    setState(() {
      _aiLoading = true;
      _aiError = null;
    });
    try {
      final v = await AiChecker.check(
        apiKey: state.aiKey!,
        model: state.aiModel,
        input: r.input,
        languageName: state.language.aiName,
        offlineScore: r.score,
      );
      if (mounted) setState(() => _ai = v);
    } on AiException catch (e) {
      if (mounted) setState(() => _aiError = e.message);
    } finally {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.verdict(r.verdict);
    final simple = AppScope.of(context).simpleMode;
    final flags = simple ? r.redFlags.take(4).toList() : r.redFlags;
    final highlight = r.findings
        .where((f) => f.weight > 0)
        .expand((f) => f.spans)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(result: r)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            sliver: SliverList.list(
              children: [
                // Actions
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: color,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: _shareWarning,
                        icon: const Icon(Icons.family_restroom_rounded),
                        label: Text(
                          context.tr('share_warning'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _RoundAction(
                      icon: _speaking
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                      tooltip: context.tr(_speaking ? 'stop' : 'listen'),
                      onTap: _toggleSpeak,
                    ),
                    if (r.verdict != Verdict.safe) ...[
                      const SizedBox(width: 10),
                      _RoundAction(
                        icon: Icons.flag_rounded,
                        tooltip: context.tr('report'),
                        onTap: _report,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),

                // Red flags
                SectionTitle(context.tr('red_flags')),
                if (flags.isEmpty)
                  _InfoCard(
                    icon: Icons.check_circle_rounded,
                    color: AppColors.safe,
                    title: context.tr('no_red_flags'),
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < flags.length; i++) ...[
                          _FindingRow(
                            finding: flags[i],
                            color: _flagColor(flags[i]),
                          ),
                          if (i < flags.length - 1)
                            const Divider(height: 1, indent: 72),
                        ],
                      ],
                    ),
                  ),

                if (!simple &&
                    (r.goodSigns.isNotEmpty || r.notes.isNotEmpty)) ...[
                  const SizedBox(height: 20),
                  SectionTitle(context.tr('good_signs')),
                  Card(
                    child: Column(
                      children: [
                        for (final f in [...r.goodSigns, ...r.notes])
                          _FindingRow(
                            finding: f,
                            color: f.weight < 0
                                ? AppColors.safe
                                : AppColors.cyan,
                            iconOverride: f.weight < 0
                                ? Icons.check_circle_rounded
                                : Icons.info_rounded,
                          ),
                      ],
                    ),
                  ),
                ],

                // Advice
                const SizedBox(height: 20),
                SectionTitle(context.tr('what_to_do')),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        for (var i = 0; i < r.advice.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == r.advice.length - 1 ? 0 : 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _adviceText(r.advice[i]),
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (r.brandHelpline != null &&
                            r.verdict != Verdict.safe) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _launch(_tel(r.brandHelpline!)),
                              icon: const Icon(Icons.support_agent_rounded),
                              label: Text(
                                context.tr('call_helpline', {
                                  'x': r.brandName!,
                                  'y': r.brandHelpline!,
                                }),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // AI deep check
                const SizedBox(height: 20),
                _AiCard(
                  loading: _aiLoading,
                  verdict: _ai,
                  error: _aiError,
                  onRun: _runAi,
                ),

                // Checked text
                if (r.input.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SectionTitle(context.tr('your_text')),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (r.input.sender.isNotEmpty ||
                              r.input.number.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Chip(
                                avatar: Icon(
                                  checkTypeIcon(r.input.type),
                                  size: 16,
                                ),
                                label: Text(
                                  r.input.number.isNotEmpty
                                      ? r.input.number
                                      : r.input.sender,
                                ),
                              ),
                            ),
                          if (r.input.subject.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                r.input.subject,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          HighlightedText(
                            text: r.input.text,
                            ranges: highlight,
                            color: AppColors.danger,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _shareText()));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.tr('copied'))),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded),
                        label: Text(context.tr('copy_result')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          fadeSlideRoute(CheckScreen(type: r.input.type)),
                        ),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(context.tr('check_another')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('disclaimer'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _flagColor(Finding f) {
    if (f.weight >= 30) return AppColors.danger;
    if (f.weight >= 15) return AppColors.warn;
    return const Color(0xFF7A5AF8);
  }
}

class _Header extends StatelessWidget {
  final ScanResult result;
  const _Header({required this.result});

  @override
  Widget build(BuildContext context) {
    final v = result.verdict;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: _headerBody(context, v),
    );
  }

  Widget _headerBody(BuildContext context, Verdict v) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.verdictGradient(v),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 26),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const BackButtonIcon(),
                    color: Colors.white,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          checkTypeIcon(result.input.type),
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          typeLabel(context, result.input.type),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
              const SizedBox(height: 4),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, s, child) =>
                    Transform.scale(scale: s, child: child),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    AppColors.verdictIcon(v),
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                verdictLabel(context, v),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  context.tr('verdict_${v.name}_sub'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              RiskGauge(score: result.score, verdict: v, size: 170),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: scheme.primary),
          ),
        ),
      ),
    );
  }
}

class _FindingRow extends StatelessWidget {
  final Finding finding;
  final Color color;
  final IconData? iconOverride;
  const _FindingRow({
    required this.finding,
    required this.color,
    this.iconOverride,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              iconOverride ?? categoryIcon(finding.category),
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  findingTitle(context, finding),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  findingDesc(context, finding),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  const _InfoCard({
    required this.icon,
    required this.color,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiCard extends StatelessWidget {
  final bool loading;
  final AiVerdict? verdict;
  final String? error;
  final VoidCallback onRun;
  const _AiCard({
    required this.loading,
    required this.verdict,
    required this.error,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = verdict;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            AppColors.violet.withValues(alpha: 0.12),
            AppColors.cyan.withValues(alpha: 0.12),
          ],
        ),
        border: Border.all(color: AppColors.violet.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.all(18),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: AppColors.violet),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    v == null
                        ? context.tr('ai_check')
                        : context.tr('ai_result'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (v != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.verdict(v.verdict),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${verdictLabel(context, v.verdict)} · ${v.score}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (loading)
              Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                  const SizedBox(width: 12),
                  Text(context.tr('ai_checking')),
                ],
              )
            else if (v != null) ...[
              for (final reason in v.reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 7,
                        color: AppColors.verdict(v.verdict),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          reason,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (v.advice.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  v.advice,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ] else ...[
              Text(
                error != null
                    ? context.tr('ai_error', {'x': error!})
                    : context.tr('ai_offline_first'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: error != null
                      ? AppColors.danger
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
                onPressed: onRun,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(context.tr('ai_check')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

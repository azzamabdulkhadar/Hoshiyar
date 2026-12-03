import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../engine/models.dart';
import '../../l10n/l10n.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  CheckType? _type; // null = all types
  Verdict? _verdict; // null = all verdicts

  static const _typeFilters = [
    (CheckType.message, 'filter_messages'),
    (CheckType.link, 'filter_links'),
    (CheckType.email, 'filter_emails'),
    (CheckType.call, 'filter_calls'),
  ];

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('clear_history')),
        content: Text(context.tr('clear_history_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.tr('delete')),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await AppScope.read(context).clearHistory();
      setState(() {
        _type = null;
        _verdict = null;
      });
    }
  }

  String _groupKey(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    if (diff <= 0) return 'history_today';
    if (diff == 1) return 'history_yesterday';
    return 'history_earlier';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final all = state.history;
    final theme = Theme.of(context);

    final byType = all
        .where((h) => _type == null || h.input.type == _type)
        .toList();
    final filtered = byType
        .where((h) => _verdict == null || h.verdict == _verdict)
        .toList();

    // Group (already newest-first) into Today / Yesterday / Earlier.
    final groups = <String, List<HistoryEntry>>{};
    for (final h in filtered) {
      groups.putIfAbsent(_groupKey(h.at), () => []).add(h);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('history_title')),
        actions: [
          if (all.isNotEmpty)
            IconButton(
              tooltip: context.tr('clear_history'),
              onPressed: _confirmClear,
              icon: const Icon(Icons.delete_sweep_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: all.isEmpty
          ? const _EmptyHistory()
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: _VerdictSummary(
                      entries: byType,
                      selected: _verdict,
                      onSelect: (v) =>
                          setState(() => _verdict = _verdict == v ? null : v),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        _TypeChip(
                          label: context.tr('filter_all'),
                          icon: Icons.apps_rounded,
                          count: all.length,
                          selected: _type == null,
                          onTap: () => setState(() => _type = null),
                        ),
                        for (final (t, key) in _typeFilters)
                          _TypeChip(
                            label: context.tr(key),
                            icon: checkTypeIcon(t),
                            color: checkTypeColors(t).first,
                            count: all.where((h) => h.input.type == t).length,
                            selected: _type == t,
                            onTap: () =>
                                setState(() => _type = _type == t ? null : t),
                          ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _NoMatch(
                      onReset: () => setState(() {
                        _type = null;
                        _verdict = null;
                      }),
                    ),
                  )
                else
                  for (final entry in groups.entries) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                        child: Row(
                          children: [
                            Text(
                              context.tr(entry.key).toUpperCase(),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${entry.value.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverToBoxAdapter(
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0; i < entry.value.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    indent: 72,
                                    endIndent: 16,
                                  ),
                                Dismissible(
                                  key: ValueKey(entry.value[i].id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: AlignmentDirectional.centerEnd,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    color: AppColors.danger,
                                    child: const Icon(
                                      Icons.delete_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onDismissed: (_) =>
                                      state.deleteHistory(entry.value[i].id),
                                  child: HistoryTile(
                                    entry: entry.value[i],
                                    grouped: true,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 14,
                          color: AppColors.safe,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.tr('history_saved_local'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.safe,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Three tappable counters (scam / careful / safe) that double as a verdict filter.
class _VerdictSummary extends StatelessWidget {
  final List<HistoryEntry> entries;
  final Verdict? selected;
  final ValueChanged<Verdict> onSelect;
  const _VerdictSummary({
    required this.entries,
    required this.selected,
    required this.onSelect,
  });

  static const _items = [
    (Verdict.scam, 'filter_scam'),
    (Verdict.suspicious, 'filter_suspicious'),
    (Verdict.safe, 'filter_safe'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (var i = 0; i < _items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Builder(
              builder: (context) {
                final (v, key) = _items[i];
                final color = AppColors.verdict(v);
                final count = entries.where((e) => e.verdict == v).length;
                final isOn = selected == v;
                final dimmed = selected != null && !isOn;
                return Pressable(
                  onTap: () => onSelect(v),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: BoxDecoration(
                      gradient: isOn ? AppColors.verdictGradient(v) : null,
                      color: isOn
                          ? null
                          : color.withValues(alpha: dimmed ? 0.05 : 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              AppColors.verdictIcon(v),
                              size: 18,
                              color: isOn
                                  ? Colors.white
                                  : color.withValues(alpha: dimmed ? 0.5 : 1),
                            ),
                            const Spacer(),
                            if (isOn)
                              const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$count',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            height: 1,
                            color: isOn
                                ? Colors.white
                                : color.withValues(alpha: dimmed ? 0.5 : 1),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isOn
                                ? Colors.white
                                : theme.colorScheme.onSurfaceVariant.withValues(
                                    alpha: dimmed ? 0.5 : 1,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    final fg = selected ? Colors.white : theme.colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: selected ? accent : theme.colorScheme.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? accent
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: selected ? Colors.white : accent),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white24
                        : accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected ? Colors.white : accent,
                      fontWeight: FontWeight.w800,
                    ),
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

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.history_rounded,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('no_history'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  final VoidCallback onReset;
  const _NoMatch({required this.onReset});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.filter_alt_off_rounded,
            size: 44,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('history_no_match'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onReset,
            child: Text(context.tr('history_show_all')),
          ),
        ],
      ),
    );
  }
}

/// Compact one-row history item. With [grouped] it renders flat so it can sit
/// inside a shared card; otherwise it draws its own card (used on Home).
class HistoryTile extends StatelessWidget {
  final HistoryEntry entry;
  final bool grouped;
  const HistoryTile({super.key, required this.entry, this.grouped = false});

  String _when(BuildContext context, DateTime t) {
    final loc = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final sameDay =
        t.year == now.year && t.month == now.month && t.day == now.day;
    final time = loc.formatTimeOfDay(TimeOfDay.fromDateTime(t));
    return sameDay ? time : '${loc.formatShortDate(t)} · $time';
  }

  /// Main identifier: number, sender, subject or text.
  String _title(ScanInput i) {
    for (final s in [i.number, i.sender, i.subject, i.text]) {
      final v = s.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (v.isNotEmpty) return v;
    }
    return i.preview;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.verdict(entry.verdict);
    final typeColors = checkTypeColors(entry.input.type);

    final row = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: typeColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    checkTypeIcon(entry.input.type),
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                PositionedDirectional(
                  end: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      AppColors.verdictIcon(entry.verdict),
                      size: 16,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(entry.input),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: verdictLabel(context, entry.verdict),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: '  ·  ${_when(context, entry.at)}'),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            constraints: const BoxConstraints(minWidth: 40),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${entry.score}',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );

    void open() => openResult(context, entry.input, save: false);

    if (grouped) return InkWell(onTap: open, child: row);
    return Pressable(
      onTap: open,
      child: Card(child: row),
    );
  }
}

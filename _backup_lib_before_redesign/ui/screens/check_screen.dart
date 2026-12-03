import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../engine/models.dart';
import '../../l10n/l10n.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets.dart';

class CheckScreen extends StatefulWidget {
  final CheckType type;
  final ScanInput? initial;
  const CheckScreen({super.key, required this.type, this.initial});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  late final _text = TextEditingController(text: widget.initial?.text ?? '');
  late final _sender = TextEditingController(
    text: widget.initial?.sender ?? '',
  );
  late final _subject = TextEditingController(
    text: widget.initial?.subject ?? '',
  );
  late final _number = TextEditingController(
    text: widget.initial?.number ?? '',
  );
  late final _replyTo = TextEditingController(
    text: widget.initial?.replyTo ?? '',
  );
  bool _showReplyTo = false;

  @override
  void dispose() {
    for (final c in [_text, _sender, _subject, _number, _replyTo]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _paste(TextEditingController c) async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    final t = d?.text ?? '';
    if (t.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr('clipboard_empty'))));
      }
      return;
    }
    setState(() => c.text = t.trim());
  }

  void _submit() {
    final input = ScanInput(
      type: widget.type,
      text: _text.text.trim(),
      sender: _sender.text.trim(),
      subject: _subject.text.trim(),
      number: _number.text.trim(),
      replyTo: _replyTo.text.trim(),
    );
    final missing = switch (widget.type) {
      CheckType.call => input.number.isEmpty && input.text.isEmpty,
      CheckType.email =>
        input.text.isEmpty && input.sender.isEmpty && input.subject.isEmpty,
      _ => input.text.isEmpty,
    };
    if (missing) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('empty_input'))));
      return;
    }
    FocusScope.of(context).unfocus();
    openResult(context, input, replace: true);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.type;
    final colors = checkTypeColors(t);
    final simple = AppScope.of(context).simpleMode;
    final theme = Theme.of(context);

    final fields = <Widget>[];
    switch (t) {
      case CheckType.message:
        fields.addAll([
          _Field(
            controller: _text,
            hint: context.tr('hint_message'),
            lines: 7,
            onPaste: () => _paste(_text),
            autofocus: true,
          ),
          if (!simple) ...[
            const SizedBox(height: 12),
            _Field(
              controller: _sender,
              hint: context.tr('hint_sender'),
              icon: Icons.person_outline_rounded,
            ),
          ],
        ]);
      case CheckType.link:
        fields.add(
          _Field(
            controller: _text,
            hint: context.tr('hint_link'),
            lines: 3,
            onPaste: () => _paste(_text),
            keyboard: TextInputType.url,
            icon: Icons.link_rounded,
            autofocus: true,
          ),
        );
      case CheckType.email:
        fields.addAll([
          _Field(
            controller: _sender,
            hint: context.tr('hint_email_from'),
            icon: Icons.alternate_email_rounded,
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          if (_showReplyTo) ...[
            _Field(
              controller: _replyTo,
              hint: context.tr('hint_email_reply'),
              icon: Icons.reply_rounded,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
          ],
          _Field(
            controller: _subject,
            hint: context.tr('hint_email_subject'),
            icon: Icons.subject_rounded,
          ),
          const SizedBox(height: 12),
          _Field(
            controller: _text,
            hint: context.tr('hint_email_body'),
            lines: 8,
            onPaste: () => _paste(_text),
          ),
          if (!_showReplyTo)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _showReplyTo = true),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(context.tr('hint_email_reply')),
              ),
            ),
        ]);
      case CheckType.call:
        fields.addAll([
          _Field(
            controller: _number,
            hint: context.tr('hint_call_number'),
            icon: Icons.dialpad_rounded,
            keyboard: TextInputType.phone,
            onPaste: () => _paste(_number),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          _Field(
            controller: _text,
            hint: context.tr('hint_call_script'),
            lines: 5,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.first.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.tips_and_updates_rounded, color: colors.first),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('call_screen_note'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ]);
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('check_${t.name}_title'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: colors),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          checkTypeIcon(t),
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          context.tr('check_${t.name}_help'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ...fields,
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                        color: AppColors.safe,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          context.tr('privacy_promise'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.safe,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Pressable(
                onTap: _submit,
                child: Container(
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.violet.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.radar_rounded, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        context.tr('check_now'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int lines;
  final VoidCallback? onPaste;
  final IconData? icon;
  final TextInputType? keyboard;
  final bool autofocus;

  const _Field({
    required this.controller,
    required this.hint,
    this.lines = 1,
    this.onPaste,
    this.icon,
    this.keyboard,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        Widget? suffix;
        if (value.text.isNotEmpty) {
          suffix = IconButton(
            tooltip: context.tr('clear'),
            icon: const Icon(Icons.close_rounded),
            onPressed: controller.clear,
          );
        } else if (onPaste != null) {
          suffix = Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: ActionChip(
              avatar: const Icon(Icons.content_paste_rounded, size: 16),
              label: Text(context.tr('paste')),
              onPressed: onPaste,
            ),
          );
        }
        return TextField(
          controller: controller,
          autofocus: autofocus,
          minLines: lines,
          maxLines: lines == 1 ? 1 : lines + 6,
          keyboardType:
              keyboard ??
              (lines > 1 ? TextInputType.multiline : TextInputType.text),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null ? null : Icon(icon),
            suffixIcon: suffix,
            alignLabelWithHint: true,
          ),
        );
      },
    );
  }
}

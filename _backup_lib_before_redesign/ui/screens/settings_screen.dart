import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_state.dart';
import '../../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';

const appVersion = '1.0.0';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settings_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SectionTitle(context.tr('language')),
          Card(
            child: Column(
              children: [
                for (final lang in appLanguages)
                  ListTile(
                    onTap: () => state.setLanguage(lang.code),
                    title: Text(
                      lang.nativeName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: lang.nativeName == lang.englishName
                        ? null
                        : Text(lang.englishName),
                    trailing: state.language.code == lang.code
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: theme.colorScheme.primary,
                          )
                        : Icon(
                            Icons.circle_outlined,
                            color: theme.colorScheme.outlineVariant,
                          ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          SectionTitle(context.tr('theme')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.brightness_auto_rounded),
                        label: Text(context.tr('theme_system')),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_rounded),
                        label: Text(context.tr('theme_light')),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_rounded),
                        label: Text(context.tr('theme_dark')),
                      ),
                    ],
                    selected: {state.themeMode},
                    onSelectionChanged: (s) => state.setThemeMode(s.first),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    value: state.simpleMode,
                    onChanged: state.setSimpleMode,
                    secondary: const Icon(Icons.elderly_rounded),
                    title: Text(
                      context.tr('simple_mode'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(context.tr('simple_mode_sub')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          SectionTitle(context.tr('ai_settings')),
          const _AiSettingsCard(),
          const SizedBox(height: 20),

          SectionTitle(context.tr('privacy_title')),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.safe.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_rounded, color: AppColors.safe),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr('privacy_body'),
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          SectionTitle(context.tr('about')),
          Card(
            child: ListTile(
              leading: const AppLogo(size: 40),
              title: Text(
                context.tr('app_name'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${context.tr('tagline')} · ${context.tr('version', {'x': appVersion})}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('disclaimer'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiSettingsCard extends StatefulWidget {
  const _AiSettingsCard();

  @override
  State<_AiSettingsCard> createState() => _AiSettingsCardState();
}

class _AiSettingsCardState extends State<_AiSettingsCard> {
  final _key = TextEditingController();
  late final TextEditingController _model;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _model = TextEditingController(text: AppScope.read(context).aiModel);
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final state = AppScope.read(context);
    if (_key.text.trim().isNotEmpty) await state.setAiKey(_key.text);
    await state.setAiModel(_model.text);
    _key.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('saved'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  state.hasAiKey
                      ? Icons.verified_rounded
                      : Icons.key_off_rounded,
                  color: state.hasAiKey
                      ? AppColors.safe
                      : theme.colorScheme.outline,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr(state.hasAiKey ? 'ai_key_saved' : 'ai_key_none'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (state.hasAiKey)
                  TextButton(
                    onPressed: () => state.setAiKey(null),
                    child: Text(context.tr('remove')),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _key,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: context.tr('ai_key'),
                hintText: context.tr('ai_key_hint'),
                prefixIcon: const Icon(Icons.key_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _model,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: context.tr('ai_model'),
                prefixIcon: const Icon(Icons.memory_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse('https://aistudio.google.com/apikey'),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text(context.tr('ai_key_help')),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: Text(context.tr('save'))),
          ],
        ),
      ),
    );
  }
}

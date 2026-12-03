import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'l10n/l10n.dart';
import 'ui/nav.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load();
  runApp(HoshiyarApp(state: state));
}

class HoshiyarApp extends StatefulWidget {
  final AppState state;
  const HoshiyarApp({super.key, required this.state});

  @override
  State<HoshiyarApp> createState() => _HoshiyarAppState();
}

class _HoshiyarAppState extends State<HoshiyarApp> {
  /// Native channel implemented in android/.../MainActivity.kt.
  static const _shareChannel = MethodChannel('hoshiyar/share');

  @override
  void initState() {
    super.initState();
    _listenForSharedText();
  }

  /// Text shared from other apps (Android share menu) is checked right away.
  void _listenForSharedText() {
    if (!Platform.isAndroid) return;
    _shareChannel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedText' && call.arguments is String) {
        _handleShared(call.arguments as String);
      }
    });
    _shareChannel
        .invokeMethod<String>('getInitialText')
        .then((text) => _handleShared(text ?? ''))
        .catchError((_) {});
  }

  void _handleShared(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    void open() {
      final ctx = navigatorKey.currentContext;
      if (ctx == null) return;
      if (!widget.state.onboarded) widget.state.completeOnboarding();
      openSharedText(ctx, text);
    }

    if (navigatorKey.currentContext != null) {
      open();
    } else {
      // First launch: wait until the navigator exists.
      WidgetsBinding.instance.addPostFrameCallback((_) => open());
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final lang = state.language;
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Hoshiyar',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: state.themeMode,
            locale: lang.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ur'),
              Locale('hi'),
              Locale('ar'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final scale = state.simpleMode ? 1.22 : 1.0;
              return StringsScope(
                strings: state.strings,
                child: MediaQuery(
                  data: mq.copyWith(
                    textScaler: TextScaler.linear(
                      (mq.textScaler.scale(1) * scale).clamp(0.85, 1.6),
                    ),
                  ),
                  child: child!,
                ),
              );
            },
            home: state.onboarded ? const AppShell() : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}

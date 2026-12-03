import 'package:flutter/material.dart';

import '../app_state.dart';
import '../engine/models.dart';
import '../engine/scam_engine.dart';
import 'screens/check_screen.dart';
import 'screens/result_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Route<T> fadeSlideRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 320),
  reverseTransitionDuration: const Duration(milliseconds: 240),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, anim, _, child) {
    final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);

/// Runs the offline engine, saves to history and shows the result.
Future<void> openResult(
  BuildContext context,
  ScanInput input, {
  bool save = true,
  bool replace = false,
}) async {
  final result = ScamEngine.analyze(input);
  if (save) await AppScope.read(context).addToHistory(result);
  if (!context.mounted) return;
  final route = fadeSlideRoute(ResultScreen(result: result));
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}

void openSharedText(BuildContext context, String text) {
  openResult(context, ScamEngine.autoDetect(text));
}

void openCheck(BuildContext context, CheckType type, {ScanInput? initial}) {
  Navigator.of(
    context,
  ).push(fadeSlideRoute(CheckScreen(type: type, initial: initial)));
}

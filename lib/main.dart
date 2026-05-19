import 'package:flutter/material.dart';

import 'app.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.load();
  try {
    await appState.loadAIContext();
  } catch (e) {
    // Ignore errors loading AI context - user can configure later
    debugPrint('Could not load AI context: $e');
  }
  runApp(QueueCalcApp(appState: appState));
}

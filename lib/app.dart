import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/input_screen.dart';
import 'screens/model_selection_screen.dart';
import 'screens/result_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class QueueCalcApp extends StatelessWidget {
  final AppState appState;

  const QueueCalcApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appState,
      child: Consumer<AppState>(
        builder: (context, state, _) {
          return MaterialApp(
            title: 'QueueCalc',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            home: const HomeScreen(),
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case ModelSelectionScreen.routeName:
                  return MaterialPageRoute(
                    builder: (_) => const ModelSelectionScreen(),
                  );
                case InputScreen.routeName:
                  final args = settings.arguments as InputScreenArgs;
                  return MaterialPageRoute(
                    builder: (_) => InputScreen(args: args),
                  );
                case ResultScreen.routeName:
                  final args = settings.arguments as ResultScreenArgs;
                  return MaterialPageRoute(
                    builder: (_) => ResultScreen(args: args),
                  );
                case HistoryScreen.routeName:
                  return MaterialPageRoute(
                    builder: (_) => const HistoryScreen(),
                  );
                case SettingsScreen.routeName:
                  return MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  );
                default:
                  return null;
              }
            },
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:stamin/features/activity/presentation/pages/activity_history_screen.dart';
import 'package:stamin/features/home/presentation/pages/history_screen.dart';
import 'package:stamin/features/home/presentation/pages/main_screen.dart';
import 'package:stamin/features/run_tracking/presentation/pages/run_summary_screen.dart';
import 'package:stamin/features/settings/presentation/pages/settings_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const MainScreen());
      case '/history':
        return MaterialPageRoute(builder: (_) => const HistoryScreen());
      case '/activity_history':
        return MaterialPageRoute(builder: (_) => const ActivityHistoryScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/summary':
        final args = settings.arguments;
        final int sessionId = (args is int) ? args : 0;
        return MaterialPageRoute(
          builder: (_) => RunSummaryScreen(sessionId: sessionId),
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(
                  child: Text('No route defined for ${settings.name}'),
                ),
              ),
        );
    }
  }
}

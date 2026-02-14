import 'package:flutter/material.dart';
import 'package:stamin/features/home/presentation/pages/main_screen.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/presentation/pages/run_screen.dart'; // Mantener por si acaso, aunque MainScreen lo reemplaza
import 'package:stamin/features/run_tracking/presentation/pages/run_summary_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute<void>(
          builder: (_) => const MainScreen(),
        );

      case '/run':
         // Redundante con MainScreen, pero lo dejamos por compatibilidad
        return MaterialPageRoute<void>(
          builder: (_) => const RunScreen(),
        );

      case '/summary':
        final int sessionId = settings.arguments! as int;
        return MaterialPageRoute<void>(
          builder: (_) => RunSummaryScreen(sessionId: sessionId),
        );

      default:
        return MaterialPageRoute<void>(
          builder: (_) => const MainScreen(),
        );
    }
  }
}

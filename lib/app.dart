import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/config/app_router.dart';
import 'package:stamin/core/theme/app_theme.dart';
import 'package:stamin/core/theme/theme_provider.dart';

/// Widget raíz de la aplicación STAMIN.
///
/// Configura el [MaterialApp] con soporte de tema claro/oscuro
/// y el sistema de rutas.
class StaminApp extends ConsumerWidget {
  /// Crea la instancia de [StaminApp].
  const StaminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'STAMIN',
      debugShowCheckedModeBanner: false,

      // Tema claro (default).
      theme: AppTheme.lightTheme,

      // Tema oscuro.
      darkTheme: AppTheme.darkTheme,

      // Modo controlado por el provider.
      themeMode: themeMode,

      // Ruta inicial: Home con historial.
      initialRoute: '/',
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}

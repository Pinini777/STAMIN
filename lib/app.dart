import 'package:flutter/material.dart';
import 'package:stamin/core/config/app_router.dart';
import 'package:stamin/core/theme/app_theme.dart';

/// Widget raíz de la aplicación STAMIN.
///
/// Configura el [MaterialApp] con el tema oscuro
/// y el sistema de rutas (Home → Run → Summary).
class StaminApp extends StatelessWidget {
  /// Crea la instancia de [StaminApp].
  const StaminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STAMIN',
      debugShowCheckedModeBanner: false,

      // Tema oscuro principal (Pixel-Clean Hybrid).
      theme: AppTheme.lightTheme,

      // Ruta inicial: Home con historial.
      initialRoute: '/',
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}

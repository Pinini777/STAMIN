import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/app.dart';
import 'package:stamin/core/services/objectbox_service.dart';
import 'package:stamin/core/services/retro_sound_service.dart';

/// Punto de entrada principal de STAMIN.
///
/// Inicializa ObjectBox y envuelve la app en [ProviderScope]
/// con el override del servicio de base de datos.
void main() async {
  // Asegurar que los bindings de Flutter estén inicializados.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar servicio de sonido arcade para precargar Audioplayer
  RetroSoundService();

  // Inicializar ObjectBox (base de datos local).
  final objectBoxService = await ObjectBoxService.create();

  runApp(
    // ProviderScope con el override de ObjectBox.
    ProviderScope(
      overrides: [objectBoxServiceProvider.overrideWithValue(objectBoxService)],
      child: const StaminApp(),
    ),
  );
}

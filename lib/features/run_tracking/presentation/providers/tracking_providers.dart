import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/services/objectbox_service.dart';
import 'package:stamin/core/services/location_service.dart';
import 'package:stamin/features/run_tracking/data/repositories/tracking_repository_impl.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/domain/repositories/tracking_repository.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';

// ============================================================
// PROVIDERS — Inyección de dependencias con Riverpod
// ============================================================

// Provider movido a objectbox_service.dart
// final objectBoxServiceProvider...

/// Provider para el repositorio de tracking.
/// Depende de ObjectBoxService para obtener el Store.
final trackingRepositoryProvider = Provider<TrackingRepository>((Ref ref) {
  final ObjectBoxService objectBox = ref.watch(objectBoxServiceProvider);
  return TrackingRepositoryImpl(objectBox.store);
});

/// Provider de estado para el tracking.
/// Expone un [TrackingState] que la UI observa,
/// y un [TrackingController] que la UI controla via `.notifier`.
final trackingControllerProvider =
    NotifierProvider<TrackingNotifier, TrackingState>(TrackingNotifier.new);

/// Notifier de Riverpod que envuelve [TrackingController].
///
/// Usa el patrón moderno de Riverpod 3.x (Notifier en vez de StateNotifier).
class TrackingNotifier extends Notifier<TrackingState> {
  /// Controlador de lógica de negocio.
  late TrackingController _controller;

  @override
  TrackingState build() {
    final TrackingRepository repository = ref.watch(trackingRepositoryProvider);
    _controller = TrackingController(
      repository: repository,
      onStateChanged: (TrackingState newState) {
        state = newState;
      },
    );
    // Limpiar recursos cuando el provider se destruya.
    ref.onDispose(_controller.dispose);
    return const TrackingState();
  }

  /// Verifica y solicita permisos de ubicación.
  Future<void> checkPermissions() => _controller.checkPermissions();

  /// Inicia una nueva sesion de tracking.
  /// Pausa el GPS pasivo para evitar dos streams simultaneos.
  Future<void> startTracking({String sessionMode = 'RECORRIDO'}) {
    ref.read(locationServiceProvider.notifier).pausePassiveStream();
    return _controller.startTracking(sessionMode: sessionMode);
  }

  /// Pausa el tracking.
  void pauseTracking() => _controller.pauseTracking();

  /// Reanuda el tracking desde pausa.
  void resumeTracking() => _controller.resumeTracking();

  /// Detiene la sesion y retorna el ID de la carrera guardada.
  /// Reanuda el GPS pasivo al terminar.
  Future<int?> stopTracking({
    String activityType = 'RUN',
    String? sessionModeOverride,
  }) async {
    final id = await _controller.stopTracking(
      activityType: activityType,
      sessionModeOverride: sessionModeOverride,
    );
    ref.read(locationServiceProvider.notifier).resumePassiveStream();
    return id;
  }

  /// Resetea el estado del controlador completamente.
  /// Llamar cuando se vuelve al Home para poder iniciar una nueva carrera.
  void resetTracking() {
    _controller.dispose();
    _controller = TrackingController(
      repository: ref.read(trackingRepositoryProvider),
      onStateChanged: (TrackingState newState) {
        state = newState;
      },
    );
    state = const TrackingState();
  }
}

/// Provider que obtiene la lista de sesiones completadas.
/// Se invalida cuando se vuelve al Home para refrescar datos.
final sessionsListProvider = FutureProvider<List<RunSession>>((Ref ref) async {
  final TrackingRepository repository = ref.watch(trackingRepositoryProvider);
  return repository.getAllSessions();
});

/// Provider para cargar una sesión específica por ID.
final runSessionProvider = FutureProvider.family<RunSession?, int>((
  Ref ref,
  int id,
) async {
  final repository = ref.watch(trackingRepositoryProvider);
  return repository.getSession(id);
});

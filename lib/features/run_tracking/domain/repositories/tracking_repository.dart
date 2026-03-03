import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';

/// Contrato que define las operaciones de tracking y persistencia.
///
/// La capa de dominio depende de esta interfaz.
/// La capa de datos la implementa (inversión de dependencia — SOLID).
abstract class TrackingRepository {
  /// Inicia el stream de posición GPS.
  ///
  /// Retorna un [Stream] que emite [LocationPoint] cada vez
  /// que el dispositivo se mueve al menos [distanceFilter] metros.
  /// Lanza una excepción si los permisos no están concedidos.
  Stream<LocationPoint> watchPosition({int distanceFilter = 3});

  /// Guarda un punto de ubicación asociado a la sesión activa.
  Future<void> saveLocationPoint(LocationPoint point, int sessionId);

  /// Crea una nueva sesión de carrera y retorna su ID.
  Future<int> createSession({String sessionMode = 'RECORRIDO'});

  /// Finaliza la sesión con los datos finales.
  Future<void> finishSession({
    required int sessionId,
    required double totalDistanceMeters,
    required int elapsedSeconds,
    required double areaSqM,
    required String activityType,
    required String sessionMode,
  });

  /// Obtiene una sesión por su ID, incluyendo todos sus puntos.
  Future<RunSession?> getSession(int sessionId);

  /// Obtiene todas las sesiones completadas, ordenadas por fecha.
  Future<List<RunSession>> getAllSessions();

  /// Verifica si los permisos de ubicación están concedidos.
  Future<bool> hasLocationPermission();

  /// Solicita permisos de ubicación al usuario.
  /// Retorna true si fueron concedidos.
  Future<bool> requestLocationPermission();
}

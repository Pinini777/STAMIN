
import 'package:equatable/equatable.dart';
import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';

/// Entidad de dominio que representa una sesión de carrera completa.
///
/// Contiene la lista de puntos GPS capturados, métricas calculadas
/// y metadata de la sesión. No tiene dependencia con ObjectBox.
class RunSession extends Equatable {
  /// Identificador único de la sesión (generado por la DB).
  final int id;

  /// Momento en que se inició la sesión.
  final DateTime startTime;

  /// Momento en que se finalizó la sesión (null si está en curso).
  final DateTime? endTime;

  /// Distancia total recorrida en metros.
  final double totalDistanceMeters;

  /// Duración total en segundos (sin contar pausas).
  final int elapsedSeconds;

  /// Lista ordenada de puntos GPS capturados durante la sesión.
  final List<LocationPoint> routePoints;

  /// Estado de la sesión: true si fue completada y guardada.
  final bool isCompleted;

  /// Área cubierta por el polígono (Convex Hull) en m².
  final double areaSqM;

  /// XP ganado en esta sesión.
  final int xpEarned;

  /// Tipo de actividad ('RUN', 'WALK', 'CYCLE').
  final String activityType;

  /// Modo de sesion: 'RECORRIDO' (clasico) o 'DOMINIO' (conquista de territorio).
  final String sessionMode;

  /// Crea una [RunSession].
  const RunSession({
    this.id = 0,
    required this.startTime,
    this.endTime,
    this.totalDistanceMeters = 0.0,
    this.elapsedSeconds = 0,
    this.routePoints = const [],
    this.isCompleted = false,
    this.xpEarned = 0,
    this.areaSqM = 0.0,
    this.activityType = 'RUN',
    this.sessionMode = 'RECORRIDO',
  });

  /// Crea una copia con los campos modificados.
  RunSession copyWith({
    int? id,
    DateTime? startTime,
    DateTime? endTime,
    double? totalDistanceMeters,
    int? elapsedSeconds,
    List<LocationPoint>? routePoints,
    bool? isCompleted,
    int? xpEarned,
    double? areaSqM,
    String? activityType,
    String? sessionMode,
  }) {
    return RunSession(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalDistanceMeters: totalDistanceMeters ?? this.totalDistanceMeters,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      routePoints: routePoints ?? this.routePoints,
      isCompleted: isCompleted ?? this.isCompleted,
      xpEarned: xpEarned ?? this.xpEarned,
      areaSqM: areaSqM ?? this.areaSqM,
      activityType: activityType ?? this.activityType,
      sessionMode: sessionMode ?? this.sessionMode,
    );
  }

  /// Ritmo promedio en minutos por kilómetro.
  /// Retorna 0 si la distancia es insuficiente.
  double get paceMinPerKm {
    if (totalDistanceMeters < 10) return 0;
    final km = totalDistanceMeters / 1000;
    final minutes = elapsedSeconds / 60;
    return minutes / km;
  }

  /// Velocidad promedio en km/h.
  double get avgSpeedKmh {
    if (elapsedSeconds < 1) return 0;
    final km = totalDistanceMeters / 1000;
    final hours = elapsedSeconds / 3600;
    return km / hours;
  }

  /// Ritmo formateado como "M:SS min/km".
  String get paceFormatted {
    if (paceMinPerKm <= 0) return '--:--';
    final paceMin = paceMinPerKm.floor();
    final paceSec = ((paceMinPerKm - paceMin) * 60).floor();
    return '$paceMin:${paceSec.toString().padLeft(2, '0')}';
  }

  /// Distancia formateada en km con 2 decimales.
  String get distanceFormatted {
    return (totalDistanceMeters / 1000).toStringAsFixed(2);
  }

  /// Tiempo transcurrido formateado como HH:MM:SS o MM:SS.
  String get timeFormatted {
    final hours = elapsedSeconds ~/ 3600;
    final minutes = (elapsedSeconds % 3600) ~/ 60;
    final seconds = elapsedSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        startTime,
        endTime,
        totalDistanceMeters,
        elapsedSeconds,
        routePoints,
        isCompleted,
        xpEarned,
        areaSqM,
        activityType,
        sessionMode,
      ];
}

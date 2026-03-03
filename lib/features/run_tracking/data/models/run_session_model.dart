import 'package:objectbox/objectbox.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';

/// Modelo de ObjectBox para una sesión de carrera.
///
/// Almacena metadata de la sesión. Los puntos de ubicación
/// se relacionan vía [sessionId] en [LocationPointModel].
@Entity()
class RunSessionModel {
  /// ID autoincremental de ObjectBox.
  @Id()
  int id;

  /// Momento en que se inició la sesión.
  @Property(type: PropertyType.date)
  DateTime startTime;

  /// Momento en que se finalizó la sesión (epoch 0 si está en curso).
  @Property(type: PropertyType.date)
  DateTime? endTime;

  /// Distancia total recorrida en metros.
  double totalDistanceMeters;

  /// Duración total en segundos (sin contar pausas).
  int elapsedSeconds;

  /// Indica si la sesión fue completada y guardada.
  bool isCompleted;

  /// XP ganado en esta sesión.
  int xpEarned;

  /// Compuesto de datos: areaSqM y activityType.
  double areaSqM;
  String activityType;

  /// Modo de sesion: 'RECORRIDO' o 'DOMINIO'.
  String sessionMode;

  /// Constructor por defecto requerido por ObjectBox.
  RunSessionModel({
    this.id = 0,
    required this.startTime,
    this.endTime,
    this.totalDistanceMeters = 0.0,
    this.elapsedSeconds = 0,
    this.isCompleted = false,
    this.xpEarned = 0,
    this.areaSqM = 0.0,
    this.activityType = 'RUN',
    this.sessionMode = 'RECORRIDO',
  });

  /// Convierte este modelo a la entidad de dominio (sin puntos).
  /// Los puntos se cargan por separado para mayor eficiencia.
  RunSession toDomain() {
    return RunSession(
      id: id,
      startTime: startTime,
      endTime: endTime,
      totalDistanceMeters: totalDistanceMeters,
      elapsedSeconds: elapsedSeconds,
      isCompleted: isCompleted,
      xpEarned: xpEarned,
      areaSqM: areaSqM,
      activityType: activityType,
      sessionMode: sessionMode,
    );
  }

  /// Crea un modelo de datos a partir de la entidad de dominio.
  factory RunSessionModel.fromDomain(RunSession session) {
    return RunSessionModel(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      totalDistanceMeters: session.totalDistanceMeters,
      elapsedSeconds: session.elapsedSeconds,
      isCompleted: session.isCompleted,
      xpEarned: session.xpEarned,
      areaSqM: session.areaSqM,
      activityType: session.activityType,
      sessionMode: session.sessionMode,
    );
  }
}

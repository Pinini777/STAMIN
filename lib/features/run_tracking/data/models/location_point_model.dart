import 'package:objectbox/objectbox.dart';
import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';

/// Modelo de ObjectBox para un punto de ubicación GPS.
///
/// Mapea la entidad de dominio [LocationPoint] a la base de datos.
/// Cada punto pertenece a una [RunSessionModel] vía relación ToOne.
@Entity()
class LocationPointModel {
  /// ID autoincremental de ObjectBox.
  @Id()
  int id;

  /// Latitud en grados decimales.
  double latitude;

  /// Longitud en grados decimales.
  double longitude;

  /// Altitud en metros sobre el nivel del mar.
  double altitude;

  /// Velocidad instantánea en m/s.
  double speed;

  /// Timestamp como milisegundos desde epoch (ObjectBox no soporta DateTime directamente).
  @Property(type: PropertyType.date)
  DateTime timestamp;

  /// ID de la sesión a la que pertenece este punto.
  int sessionId;

  /// Constructor por defecto requerido por ObjectBox.
  LocationPointModel({
    this.id = 0,
    required this.latitude,
    required this.longitude,
    this.altitude = 0.0,
    this.speed = 0.0,
    required this.timestamp,
    this.sessionId = 0,
  });

  /// Convierte este modelo de datos a la entidad de dominio.
  LocationPoint toDomain() {
    return LocationPoint(
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
      speed: speed,
      timestamp: timestamp,
    );
  }

  /// Crea un modelo de datos a partir de la entidad de dominio.
  factory LocationPointModel.fromDomain(
    LocationPoint point, {
    int sessionId = 0,
  }) {
    return LocationPointModel(
      latitude: point.latitude,
      longitude: point.longitude,
      altitude: point.altitude,
      speed: point.speed,
      timestamp: point.timestamp,
      sessionId: sessionId,
    );
  }
}

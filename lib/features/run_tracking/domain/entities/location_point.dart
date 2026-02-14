import 'package:equatable/equatable.dart';

/// Entidad de dominio que representa un punto de ubicación GPS.
///
/// Es un objeto de valor inmutable. No tiene dependencia
/// con ObjectBox ni ningún framework externo.
class LocationPoint extends Equatable {
  /// Latitud en grados decimales.
  final double latitude;

  /// Longitud en grados decimales.
  final double longitude;

  /// Altitud en metros sobre el nivel del mar.
  final double altitude;

  /// Velocidad instantánea en m/s.
  final double speed;

  /// Momento exacto en que se capturó este punto.
  final DateTime timestamp;

  /// Crea un [LocationPoint] con coordenadas y metadata.
  const LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.speed,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        altitude,
        speed,
        timestamp,
      ];
}

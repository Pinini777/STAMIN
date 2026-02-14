/// Calculadora de XP para el sistema de gamificación.
///
/// Lógica MVP simple:
/// - **1 km recorrido = 100 XP**
/// - **1 minuto de actividad = 5 XP**
///
/// El XP total es la suma de ambas fuentes.
/// En futuras versiones se pueden agregar multiplicadores,
/// bonificaciones por velocidad, streaks, etc.
abstract final class XpCalculator {
  /// Calcula el XP ganado para una sesión de carrera.
  ///
  /// [distanceMeters] — distancia total en metros.
  /// [elapsedSeconds] — duración total en segundos.
  ///
  /// Retorna el XP total como entero (redondeado hacia abajo).
  static int calculate({
    required double distanceMeters,
    required int elapsedSeconds,
  }) {
    // XP por distancia: 100 XP por cada kilómetro.
    final distanceXp = (distanceMeters / 1000) * 100;

    // XP por tiempo: 5 XP por cada minuto de actividad.
    final timeXp = (elapsedSeconds / 60) * 5;

    return (distanceXp + timeXp).floor();
  }
}

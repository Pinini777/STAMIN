import 'package:objectbox/objectbox.dart';

/// Persiste el estado interno del sensor de pasos para calcular
/// los pasos diarios correctamente (SensorValue - Offset).
@Entity()
class DevicePedometerState {
  /// ID único (Singleton, siempre 1).
  @Id()
  int id;

  /// Último valor crudo leído del sensor de hardware.
  int lastSensorValue;

  /// Valor del sensor a las 00:00 del día actual.
  /// StepsToday = lastSensorValue - stepsAtMidnightOffset.
  int stepsAtMidnightOffset;

  /// La fecha del último registro guardado (para detectar cambio de día).
  DateTime lastSavedDate;

  DevicePedometerState({
    this.id = 0,
    this.lastSensorValue = 0,
    this.stepsAtMidnightOffset = 0,
    required this.lastSavedDate,
  });
}

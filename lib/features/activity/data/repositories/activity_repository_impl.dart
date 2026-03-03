import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stamin/core/services/objectbox_service.dart';
import 'package:stamin/features/activity/data/models/daily_activity_model.dart';
import 'package:stamin/features/activity/data/models/device_pedometer_state.dart';
import 'package:stamin/features/activity/domain/entities/daily_step_record.dart';
import 'package:stamin/features/activity/domain/repositories/activity_repository.dart';
import 'package:stamin/objectbox.g.dart';

/// Implementación del repositorio de actividad usando Pedometer y ObjectBox.
class ActivityRepositoryImpl implements ActivityRepository {
  final Box<DailyActivityModel> _dailyBox;
  final Box<DevicePedometerState> _stateBox;

  final _stepsController = StreamController<int>.broadcast();
  StreamSubscription<StepCount>? _pedometerSubscription;
  int _currentStepsToday = 0;

  /// Flag de calibración: true cuando el estado es nuevo y necesitamos
  /// el primer valor del sensor para establecer el offset correcto.
  /// Sin esto, un fresh install cuenta TODOS los pasos desde el último boot.
  bool _needsCalibration = false;

  /// Máximo razonable de pasos diarios. Si se supera, recalibramos.
  /// El récord mundial es ~100K en 24h. 150K da margen.
  static const int _maxReasonableDailySteps = 150000;

  ActivityRepositoryImpl(ObjectBoxService objectBox)
    : _dailyBox = objectBox.store.box<DailyActivityModel>(),
      _stateBox = objectBox.store.box<DevicePedometerState>();

  @override
  Stream<int> get dailySteps => _stepsController.stream;

  @override
  int get currentDailySteps => _currentStepsToday;

  @override
  Future<void> initialize() async {
    // 0. Solicitar permiso explícitamente (Android 10+)
    var status = await Permission.activityRecognition.status;
    if (!status.isGranted) {
      status = await Permission.activityRecognition.request();
    }

    // Si sigue denegado, no podemos hacer mucho más que logear
    if (status.isDenied || status.isPermanentlyDenied) {
      print('[STEP_COUNTER] Permission ACTIVITY_RECOGNITION denied');
      // Intentar proceder de todos modos por si acaso, algunos dispositivos viejos no lo requieren así
    }

    // 1. Obtener o crear estado inicial
    var state = _stateBox.get(1); // Singleton ID 1
    if (state == null) {
      // ── FRESH INSTALL ──
      // El sensor acumula pasos desde el último boot del dispositivo.
      // NO podemos asumir que empieza en 0. Marcamos para calibrar
      // con el primer valor real que recibamos del hardware.
      state = DevicePedometerState(lastSavedDate: DateTime.now());
      _stateBox.put(state);
      _needsCalibration = true;
      print(
        '[STEP_COUNTER] Fresh install — waiting for first sensor reading to calibrate',
      );
    } else {
      // ── ESTADO EXISTENTE ──
      if (_isSameDay(state.lastSavedDate, DateTime.now())) {
        _currentStepsToday =
            state.lastSensorValue - state.stepsAtMidnightOffset;
        if (_currentStepsToday < 0) _currentStepsToday = 0;
        // Sanity check: si los pasos restaurados son absurdos, recalibrar
        if (_currentStepsToday > _maxReasonableDailySteps) {
          print(
            '[STEP_COUNTER] Restored steps ($_currentStepsToday) exceed sanity limit — will recalibrate',
          );
          _needsCalibration = true;
          _currentStepsToday = 0;
        }
        _stepsController.add(_currentStepsToday);
      } else {
        // Nuevo día detectado al inicio
        _handleDayChange(state, DateTime.now(), state.lastSensorValue);
      }
    }

    // 2. Escuchar cambios del sensor
    try {
      _pedometerSubscription = Pedometer.stepCountStream.listen(
        (event) => _onStepCount(event),
        onError: (Object error) {
          print('[STEP_COUNTER] Error: $error');
        },
      );
    } catch (e) {
      print('[STEP_COUNTER] Exception: $e');
    }
  }

  void _onStepCount(StepCount event) {
    final now = DateTime.now();
    final state = _stateBox.get(1)!;

    // ── CALIBRACIÓN INICIAL ──
    // En fresh install o tras detectar datos corruptos, usamos el
    // primer valor del sensor como punto cero. Esto evita que el
    // acumulado desde el último boot se interprete como pasos de hoy.
    if (_needsCalibration) {
      print(
        '[STEP_COUNTER] Calibrating: sensor=${event.steps}, setting as midnight offset',
      );
      state.stepsAtMidnightOffset = event.steps;
      state.lastSensorValue = event.steps;
      state.lastSavedDate = now;
      _stateBox.put(state);
      _needsCalibration = false;
      _currentStepsToday = 0;
      _stepsController.add(0);
      return;
    }

    // ── CAMBIO DE DÍA ──
    if (!_isSameDay(state.lastSavedDate, now)) {
      _handleDayChange(state, now, event.steps);
    }
    // ── REBOOT DEL DISPOSITIVO (sensor se reinició a 0) ──
    else if (event.steps < state.lastSensorValue) {
      print(
        '[STEP_COUNTER] Device reboot detected (sensor=${event.steps} < last=${state.lastSensorValue})',
      );
      state.stepsAtMidnightOffset = event.steps;
      state.lastSensorValue = event.steps;
      _stateBox.put(state);
      // Tras reboot, contamos desde 0 para hoy (no hay forma de recuperar los previos)
      _currentStepsToday = 0;
      _stepsController.add(0);
      return;
    }

    // ── ACTUALIZAR ESTADO ──
    state.lastSensorValue = event.steps;
    _stateBox.put(state);

    // Calcular pasos de HOY
    int stepsToday = event.steps - state.stepsAtMidnightOffset;
    if (stepsToday < 0) stepsToday = 0;

    // Sanity check: si supera un máximo razonable, recalibrar
    if (stepsToday > _maxReasonableDailySteps) {
      print(
        '[STEP_COUNTER] Sanity check failed: $stepsToday steps — recalibrating',
      );
      state.stepsAtMidnightOffset = event.steps;
      _stateBox.put(state);
      stepsToday = 0;
    }

    _currentStepsToday = stepsToday;
    _stepsController.add(_currentStepsToday);
  }

  void _handleDayChange(
    DevicePedometerState state,
    DateTime now,
    int sensorSteps,
  ) {
    // Guardar pasos de "ayer"
    int stepsYesterday = state.lastSensorValue - state.stepsAtMidnightOffset;
    if (stepsYesterday < 0) stepsYesterday = 0;

    _saveDailyRecord(state.lastSavedDate, stepsYesterday);

    // Resetear para hoy
    state.stepsAtMidnightOffset = sensorSteps;
    state.lastSavedDate = now;
    _currentStepsToday = 0;

    // Guardar estado actualizado inmediatamente
    _stateBox.put(state);
    _stepsController.add(0);
  }

  void _saveDailyRecord(DateTime date, int steps) {
    // Normalizar a medianoche para queries consistentes
    final midnight = DateTime(date.year, date.month, date.day);

    // Buscar si ya existe registro para ese día (idempotencia)
    final existingParams =
        _dailyBox
            .query(
              DailyActivityModel_.date.equals(midnight.millisecondsSinceEpoch),
            )
            .build();

    final existing = existingParams.findFirst();
    existingParams.close();

    if (existing != null) {
      existing.steps = steps;
      _dailyBox.put(existing);
    } else {
      _dailyBox.put(DailyActivityModel(date: midnight, steps: steps));
    }
  }

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  @override
  Future<List<DailyStepRecord>> getHistory({int days = 7}) async {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: days));

    // Consultar últimos 7 días
    final query =
        _dailyBox
            .query(
              DailyActivityModel_.date.greaterThan(
                start.millisecondsSinceEpoch,
              ),
            )
            .order(DailyActivityModel_.date)
            .build();

    final records = query.find();
    query.close();

    return records.map((e) => e.toDomain()).toList();
  }
}

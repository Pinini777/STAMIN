import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';
import 'package:stamin/core/utils/territory_helper.dart';
import 'package:stamin/features/run_tracking/domain/repositories/tracking_repository.dart';

// ============================================================
// ESTADOS DEL TRACKING
// ============================================================

enum TrackingStatus { idle, tracking, paused }

/// Estado completo e INMUTABLE del controlador de tracking.
///
/// Cada cambio produce una instancia NUEVA vía [copyWith].
/// Riverpod detecta `state = newState` porque es otra referencia.
class TrackingState {
  final TrackingStatus status;
  final int sessionId;

  /// Lista de puntos GPS capturados — SIEMPRE una nueva instancia.
  final List<LocationPoint> routePoints;

  final double totalDistanceMeters;
  final int elapsedSeconds;
  final double currentSpeed;
  final bool hasPermission;
  final String? errorMessage;

  const TrackingState({
    this.status = TrackingStatus.idle,
    this.sessionId = 0,
    this.routePoints = const [],
    this.totalDistanceMeters = 0.0,
    this.elapsedSeconds = 0,
    this.currentSpeed = 0.0,
    this.hasPermission = false,
    this.errorMessage,
  });

  TrackingState copyWith({
    TrackingStatus? status,
    int? sessionId,
    List<LocationPoint>? routePoints,
    double? totalDistanceMeters,
    int? elapsedSeconds,
    double? currentSpeed,
    bool? hasPermission,
    String? errorMessage,
  }) {
    return TrackingState(
      status: status ?? this.status,
      sessionId: sessionId ?? this.sessionId,
      routePoints: routePoints ?? this.routePoints,
      totalDistanceMeters: totalDistanceMeters ?? this.totalDistanceMeters,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      hasPermission: hasPermission ?? this.hasPermission,
      errorMessage: errorMessage,
    );
  }

  // --- Formatters ---

  String get paceFormatted {
    if (totalDistanceMeters < 100 || elapsedSeconds < 1) return '--:--';
    final km = totalDistanceMeters / 1000;
    final minutes = elapsedSeconds / 60;
    final pace = minutes / km;
    if (pace > 30) return '--:--';
    final paceMin = pace.floor();
    final paceSec = ((pace - paceMin) * 60).round();
    return '${paceMin.toString().padLeft(2, '0')}:${paceSec.toString().padLeft(2, '0')}';
  }

  String get distanceFormatted {
    return (totalDistanceMeters / 1000).toStringAsFixed(2);
  }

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
}

// ============================================================
// CONTROLADOR
// ============================================================

/// Controlador principal de tracking GPS.
///
/// Gestiona el ciclo de vida: Idle → Tracking → (Paused) → Idle.
///
/// INVARIANTE: Cada mutación de estado llama [_updateState] que crea
/// una instancia NUEVA de [TrackingState] y la pasa al callback
/// del Riverpod Notifier (`state = newState`).
class TrackingController {
  final TrackingRepository _repository;
  final void Function(TrackingState) _onStateChanged;

  TrackingState _state;
  StreamSubscription<LocationPoint>? _positionSubscription;
  Timer? _stopwatch;

  TrackingState get state => _state;

  TrackingController({
    required TrackingRepository repository,
    required void Function(TrackingState) onStateChanged,
  })  : _repository = repository,
        _onStateChanged = onStateChanged,
        _state = const TrackingState();

  // ------------------------------------------------------------------
  // State management
  // ------------------------------------------------------------------

  void _updateState(TrackingState newState) {
    _state = newState;
    _onStateChanged(newState);
  }

  // ------------------------------------------------------------------
  // Permissions
  // ------------------------------------------------------------------

  Future<void> checkPermissions() async {
    final hasPermission = await _repository.hasLocationPermission();
    if (hasPermission) {
      _updateState(_state.copyWith(hasPermission: true));
      return;
    }
    final granted = await _repository.requestLocationPermission();
    _updateState(_state.copyWith(hasPermission: granted));
    if (!granted) {
      _updateState(_state.copyWith(
        errorMessage: 'Se necesitan permisos de ubicación para rastrear.',
      ));
    }
  }

  // ------------------------------------------------------------------
  // Start
  // ------------------------------------------------------------------

  Future<void> startTracking() async {
    debugPrint('▶ [TrackingController] startTracking() called');

    // 1. Permisos
    if (!_state.hasPermission) {
      await checkPermissions();
      if (!_state.hasPermission) {
        debugPrint('✘ [TrackingController] Permisos denegados. Abortando.');
        return;
      }
    }

    // 2. Crear sesión en DB
    final sessionId = await _repository.createSession();
    debugPrint('✔ [TrackingController] Sesión creada: ID=$sessionId');

    // 3. Estado → tracking con lista VACÍA explícita
    _updateState(TrackingState(
      status: TrackingStatus.tracking,
      sessionId: sessionId,
      routePoints: const <LocationPoint>[],
      totalDistanceMeters: 0.0,
      elapsedSeconds: 0,
      currentSpeed: 0.0,
      hasPermission: true,
    ));

    // 4. Cronómetro (1 tick/seg)
    _stopwatch?.cancel();
    _stopwatch = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state.status == TrackingStatus.tracking) {
        _updateState(_state.copyWith(
          elapsedSeconds: _state.elapsedSeconds + 1,
        ));
      }
    });

    // 5. Suscripción al GPS stream
    debugPrint('🛰️ [TrackingController] Suscribiendo al GPS stream...');
    _positionSubscription?.cancel();
    _positionSubscription = _repository
        .watchPosition(distanceFilter: 3)
        .listen(
          _onLocationReceived,
          onError: _onLocationError,
          cancelOnError: false,
        );
    debugPrint('✔ [TrackingController] GPS stream activo');
  }

  // ------------------------------------------------------------------
  // GPS callbacks
  // ------------------------------------------------------------------

  void _onLocationReceived(LocationPoint point) {
    if (_state.status != TrackingStatus.tracking) {
      debugPrint('⚠️ [GPS] Punto recibido pero status=${_state.status}. Ignorado.');
      return;
    }

    // Distancia incremental
    double newTotalDistance = _state.totalDistanceMeters;
    if (_state.routePoints.isNotEmpty) {
      final lastPoint = _state.routePoints.last;
      final increment = _haversineDistance(
        lastPoint.latitude, lastPoint.longitude,
        point.latitude, point.longitude,
      );
      newTotalDistance += increment;
    }

    // *** CRÍTICO: NUEVA LISTA para inmutabilidad Riverpod ***
    final newPoints = List<LocationPoint>.unmodifiable(
      [..._state.routePoints, point],
    );

    debugPrint(
      '📍 GPS [${newPoints.length}]: '
      'Lat=${point.latitude.toStringAsFixed(6)}, '
      'Lng=${point.longitude.toStringAsFixed(6)} | '
      'Dist=${(newTotalDistance / 1000).toStringAsFixed(3)}km | '
      'Speed=${point.speed.toStringAsFixed(1)}m/s',
    );

    _updateState(_state.copyWith(
      routePoints: newPoints,
      totalDistanceMeters: newTotalDistance,
      currentSpeed: point.speed,
    ));

    // Persistir punto (fire-and-forget)
    _repository.saveLocationPoint(point, _state.sessionId);
  }

  void _onLocationError(Object error) {
    debugPrint('🔴 [GPS ERROR]: $error');
    _updateState(_state.copyWith(
      errorMessage: 'Error GPS: $error',
    ));
  }

  // ------------------------------------------------------------------
  // Pause / Resume
  // ------------------------------------------------------------------

  void pauseTracking() {
    debugPrint('⏸️ [TrackingController] pauseTracking()');
    _positionSubscription?.pause();
    _updateState(_state.copyWith(status: TrackingStatus.paused));
  }

  void resumeTracking() {
    debugPrint('▶️ [TrackingController] resumeTracking()');
    _positionSubscription?.resume();
    _updateState(_state.copyWith(
      status: TrackingStatus.tracking,
      errorMessage: null,
    ));
  }

  // ------------------------------------------------------------------
  // ------------------------------------------------------------------
  /// Detiene y finaliza la sesión de tracking.
  ///
  /// Calcula el territorio (Convex Hull) y el área cubierta.
  /// Retorna el [sessionId] de la carrera guardada en la base de datos.
  Future<int?> stopTracking({String activityType = 'RUN'}) async {
    debugPrint('⏹️ [TrackingController] stopTracking($activityType)');

    try {
      // Capturar métricas ANTES de cancelar todo
      final finalSessionId = _state.sessionId;
      final finalDistance = _state.totalDistanceMeters;
      final finalSeconds = _state.elapsedSeconds;
      final finalPoints = _state.routePoints;

      // 1. Calcular Territorio (Convex Hull + Area)
      final hull = TerritoryHelper.calculateConvexHull(finalPoints);
      final areaSqM = TerritoryHelper.calculateArea(hull);

      debugPrint(
        '💾 SAVING SESSION: '
        'id=$finalSessionId, '
        '${(finalDistance / 1000).toStringAsFixed(2)}km, '
        '${finalPoints.length} points, '
        'Area: ${areaSqM.toStringAsFixed(1)}m², '
        '${finalSeconds}s',
      );

      // 2. Cancelar streams
      await _positionSubscription?.cancel();
      _positionSubscription = null;
      _stopwatch?.cancel();
      _stopwatch = null;

      // 3. Guardar en DB (ANTES de resetear el estado)
      if (finalSessionId > 0) {
        await _repository.finishSession(
          sessionId: finalSessionId,
          totalDistanceMeters: finalDistance,
          elapsedSeconds: finalSeconds,
          areaSqM: areaSqM,
          activityType: activityType,
        );
        debugPrint('✔ [TrackingController] Sesión $finalSessionId FINALIZADA en DB');
      } else {
        debugPrint('⚠️ [TrackingController] SessionId es 0. No se guardó nada.');
        return null;
      }

      // 4. Resetear el estado para limpiar la pantalla
      _updateState(_state.copyWith(
        status: TrackingStatus.idle,
        sessionId: 0,
        errorMessage: null,
        routePoints: const [],
        totalDistanceMeters: 0,
        elapsedSeconds: 0,
      ));

      debugPrint('✔ [TrackingController] Estado reseteado. Retornando ID: $finalSessionId');
      return finalSessionId;

    } catch (e, stack) {
      debugPrint('🔴 [TrackingController] EXCEPTION in stopTracking: $e');
      debugPrint(stack.toString());
      // No reseteamos estado para no perder datos en UI si falla guardado
      _updateState(_state.copyWith(
        errorMessage: 'Error saving session: $e',
      ));
      return null;
    }
  }
      status: TrackingStatus.idle,
      sessionId: 0,
      errorMessage: null,
      routePoints: const [], // Limpiar mapa
      totalDistanceMeters: 0,
      elapsedSeconds: 0,
    ));

    debugPrint('✔ [TrackingController] Estado reseteado. Retornando ID: $finalSessionId');
    return finalSessionId;
  }

  // ------------------------------------------------------------------
  // Haversine
  // ------------------------------------------------------------------

  double _haversineDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180;

  // ------------------------------------------------------------------
  // Dispose
  // ------------------------------------------------------------------

  void dispose() {
    debugPrint('🗑️ [TrackingController] dispose()');
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _stopwatch?.cancel();
    _stopwatch = null;
  }
}

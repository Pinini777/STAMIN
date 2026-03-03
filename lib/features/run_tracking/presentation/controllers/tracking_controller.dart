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
class TrackingState {
  final TrackingStatus status;
  final int sessionId;

  /// Lista de puntos GPS capturados.
  final List<LocationPoint> routePoints;

  final double totalDistanceMeters;
  final int elapsedSeconds;
  final double currentSpeed;
  final bool hasPermission;
  final String? errorMessage;

  /// Modo de sesion: 'RECORRIDO' o 'DOMINIO'.
  final String sessionMode;

  const TrackingState({
    this.status = TrackingStatus.idle,
    this.sessionId = 0,
    this.routePoints = const [],
    this.totalDistanceMeters = 0.0,
    this.elapsedSeconds = 0,
    this.currentSpeed = 0.0,
    this.hasPermission = false,
    this.errorMessage,
    this.sessionMode = 'RECORRIDO',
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
    String? sessionMode,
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
      sessionMode: sessionMode ?? this.sessionMode,
    );
  }

  /// Distancia en metros entre el primer y ultimo punto GPS.
  /// Usado para validar el cierre de un Dominio.
  double get distanceToStart {
    if (routePoints.length < 2) return double.infinity;
    final first = routePoints.first;
    final last = routePoints.last;
    const r = 6371000.0;
    const p = pi / 180;
    final a =
        0.5 -
        cos((last.latitude - first.latitude) * p) / 2 +
        cos(first.latitude * p) *
            cos(last.latitude * p) *
            (1 - cos((last.longitude - first.longitude) * p)) /
            2;
    return 2 * r * asin(sqrt(a));
  }

  /// True si estamos en modo DOMINIO.
  bool get isDominio => sessionMode == 'DOMINIO';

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
class TrackingController {
  final TrackingRepository _repository;
  final void Function(TrackingState) _onStateChanged;

  TrackingState _state;

  // Suscripcion al stream GPS del repositorio (con Foreground Service)
  StreamSubscription<LocationPoint>? _gpsSubscription;
  Timer? _stopwatch;

  TrackingState get state => _state;

  TrackingController({
    required TrackingRepository repository,
    required void Function(TrackingState) onStateChanged,
  }) : _repository = repository,
       _onStateChanged = onStateChanged,
       _state = const TrackingState();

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
      _updateState(
        _state.copyWith(
          errorMessage: 'Se necesitan permisos de ubicación para rastrear.',
        ),
      );
    }
  }

  // ------------------------------------------------------------------

  Future<void> startTracking({String sessionMode = 'RECORRIDO'}) async {
    debugPrint('▶ [TrackingController] startTracking(mode=$sessionMode)');

    // 1. Limpieza preventiva (Stop pre-arranque)
    await _stopStreams();
    _resetState();

    // 2. Permisos
    if (!_state.hasPermission) {
      await checkPermissions();
      if (!_state.hasPermission) return;
    }

    // 3. Crear sesion en DB
    final sessionId = await _repository.createSession(
      sessionMode: sessionMode,
    );

    // 4. Estado Inicial Tracking
    _updateState(
      TrackingState(
        status: TrackingStatus.tracking,
        sessionId: sessionId,
        routePoints: const <LocationPoint>[],
        totalDistanceMeters: 0.0,
        elapsedSeconds: 0,
        currentSpeed: 0.0,
        hasPermission: true,
        sessionMode: sessionMode,
      ),
    );

    // 5. Cronometro
    _stopwatch = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state.status == TrackingStatus.tracking) {
        _updateState(
          _state.copyWith(elapsedSeconds: _state.elapsedSeconds + 1),
        );
      }
    });

    // 6. Suscripcion al stream GPS del repositorio.
    _gpsSubscription = _repository
        .watchPosition(distanceFilter: 3)
        .listen(
          (LocationPoint point) {
            _onLocationReceived(point);
          },
          onError: (Object error) {
            debugPrint('[GPS ERROR]: $error');
          },
        );

    debugPrint(
      '[TrackingController] Tracking iniciado con Foreground Service (mode=$sessionMode).',
    );
  }

  // ------------------------------------------------------------------
  // Stop & Finish (EL FIX DE ORO)
  // ------------------------------------------------------------------

  /// Detiene la ejecucion, guarda y devuelve el ID.
  /// NO resetea el estado visual inmediatamente para evitar parpadeos antes de navegar.
  Future<int> stopTracking({
    String activityType = 'RUN',
    String? sessionModeOverride,
  }) async {
    final finalMode = sessionModeOverride ?? _state.sessionMode;
    debugPrint('⏹️ [TrackingController] stopTracking($activityType, mode=$finalMode)');

    // 1. Pausar logica (Matar streams inmediatamente)
    await _stopStreams();

    try {
      // 2. Calcular Datos Finales (Territorio) en memoria
      final finalPoints = _state.routePoints;
      double areaSqM = 0.0;

      // Solo calculamos area para el modo DOMINIO Y SOLO SI EL MODO FINAL ES DOMINIO
      final isFinalDominio = finalMode == 'DOMINIO';
      if (isFinalDominio && finalPoints.length >= 10) {
        final hull = TerritoryHelper.calculateConvexHull(finalPoints);
        areaSqM = TerritoryHelper.calculateArea(hull);
      }

      debugPrint(
        '💾 Calculando: ${finalPoints.length} pts -> Area: $areaSqM m² (mode=$finalMode)',
      );

      // 3. Persistir sesion
      if (_state.sessionId > 0) {
        await _repository.finishSession(
          sessionId: _state.sessionId,
          totalDistanceMeters: _state.totalDistanceMeters,
          elapsedSeconds: _state.elapsedSeconds,
          areaSqM: areaSqM,
          activityType: activityType,
          sessionMode: finalMode,
        );
        debugPrint('✔ Session Saved: ${_state.sessionId}');
        return _state.sessionId;
      }
      return 0;
    } catch (e) {
      debugPrint('🔴 Error saving session: $e');
      rethrow;
    }
  }

  /// Limpia el estado visual (llamar después de navegar).
  void resetTracking() {
    _resetState();
  }

  Future<void> _stopStreams() async {
    _stopwatch?.cancel();
    _stopwatch = null;
    await _gpsSubscription?.cancel();
    _gpsSubscription = null;
  }

  void _resetState() {
    _updateState(const TrackingState());
  }

  // ------------------------------------------------------------------
  // Logic
  // ------------------------------------------------------------------

  void _onLocationReceived(LocationPoint point) {
    if (_state.status != TrackingStatus.tracking) return;

    // Distancia
    double newDist = _state.totalDistanceMeters;
    if (_state.routePoints.isNotEmpty) {
      final last = _state.routePoints.last;
      newDist += _haversineDistance(
        last.latitude,
        last.longitude,
        point.latitude,
        point.longitude,
      );
    }

    // Update State (Inmutable)
    final newPoints = List<LocationPoint>.unmodifiable([
      ..._state.routePoints,
      point,
    ]);

    _updateState(
      _state.copyWith(
        routePoints: newPoints,
        totalDistanceMeters: newDist,
        currentSpeed: point.speed,
      ),
    );

    // Persistir punto
    _repository.saveLocationPoint(point, _state.sessionId);
  }

  void _updateState(TrackingState newState) {
    _state = newState;
    _onStateChanged(newState);
  }

  void pauseTracking() {
    _gpsSubscription?.pause();
    _updateState(_state.copyWith(status: TrackingStatus.paused));
  }

  void resumeTracking() {
    _gpsSubscription?.resume();
    _updateState(_state.copyWith(status: TrackingStatus.tracking));
  }

  double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371000.0;
    const p = pi / 180;
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 2 * r * asin(sqrt(a));
  }

  void dispose() {
    _stopStreams();
  }
}

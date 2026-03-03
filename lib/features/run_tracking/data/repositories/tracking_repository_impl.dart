import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stamin/features/gamification/domain/services/xp_calculator.dart';
import 'package:stamin/features/run_tracking/data/models/location_point_model.dart';
import 'package:stamin/features/run_tracking/data/models/run_session_model.dart';
import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/domain/repositories/tracking_repository.dart';
import 'package:stamin/objectbox.g.dart';

/// Implementación concreta del [TrackingRepository].
///
/// Usa [Geolocator] para el stream GPS y [ObjectBox] para persistencia.
class TrackingRepositoryImpl implements TrackingRepository {
  final Store _store;
  late final Box<LocationPointModel> _pointBox;
  late final Box<RunSessionModel> _sessionBox;

  TrackingRepositoryImpl(this._store) {
    _pointBox = _store.box<LocationPointModel>();
    _sessionBox = _store.box<RunSessionModel>();
  }

  @override
  Stream<LocationPoint> watchPosition({int distanceFilter = 3}) {
    debugPrint(
      '🛰️ [Repository] watchPosition(distanceFilter=$distanceFilter)',
    );

    final locationSettings = AndroidSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
      forceLocationManager:
          false, // FusedLocationProvider: mejor precision y bateria
      intervalDuration: const Duration(seconds: 2),
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'STAMIN - Tracking Activo',
        notificationText: 'Registrando tu sesion de entrenamiento.',
        notificationChannelName: 'STAMIN GPS Tracking',
        notificationIcon: AndroidResource(
          name: 'launcher_icon',
          defType: 'mipmap',
        ),
        enableWakeLock: true,
        setOngoing: true,
      ),
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings)
        .map((Position position) {
          debugPrint(
            '🛰️ [Repository] Raw Position: '
            '${position.latitude.toStringAsFixed(6)}, '
            '${position.longitude.toStringAsFixed(6)} | '
            'speed=${position.speed.toStringAsFixed(1)}m/s | '
            'accuracy=${position.accuracy.toStringAsFixed(0)}m',
          );
          return LocationPoint(
            latitude: position.latitude,
            longitude: position.longitude,
            altitude: position.altitude,
            speed: position.speed,
            timestamp: position.timestamp,
          );
        })
        .handleError((Object error, StackTrace stackTrace) {
          // NO tragar silenciosamente — loguear siempre
          debugPrint('🔴 [Repository] GPS Stream Error: $error');
          debugPrint('🔴 [Repository] StackTrace: $stackTrace');
        });
  }

  @override
  Future<void> saveLocationPoint(LocationPoint point, int sessionId) async {
    final model = LocationPointModel.fromDomain(point, sessionId: sessionId);
    _pointBox.put(model);
  }

  @override
  Future<int> createSession({String sessionMode = 'RECORRIDO'}) async {
    final session = RunSessionModel(
      startTime: DateTime.now(),
      sessionMode: sessionMode,
    );
    return _sessionBox.put(session);
  }

  @override
  Future<void> finishSession({
    required int sessionId,
    required double totalDistanceMeters,
    required int elapsedSeconds,
    required double areaSqM,
    required String activityType,
    required String sessionMode,
  }) async {
    final session = _sessionBox.get(sessionId);
    if (session == null) return;

    session
      ..endTime = DateTime.now()
      ..totalDistanceMeters = totalDistanceMeters
      ..elapsedSeconds = elapsedSeconds
      ..isCompleted = true
      ..xpEarned = XpCalculator.calculate(
        distanceMeters: totalDistanceMeters,
        elapsedSeconds: elapsedSeconds,
      )
      ..areaSqM = areaSqM
      ..activityType = activityType
      ..sessionMode = sessionMode;

    _sessionBox.put(session);
    debugPrint(
      '💾 [Repo] Session $sessionId updated with Area=$areaSqM, Type=$activityType, Mode=$sessionMode',
    );
  }

  @override
  Future<RunSession?> getSession(int sessionId) async {
    final session = _sessionBox.get(sessionId);
    if (session == null) return null;

    // Cargar los puntos asociados a esta sesión.
    final query =
        _pointBox
            .query(LocationPointModel_.sessionId.equals(sessionId))
            .order<int>(LocationPointModel_.timestamp)
            .build();
    final points = query.find();
    query.close();

    return session.toDomain().copyWith(
      routePoints: points.map((p) => p.toDomain()).toList(),
    );
  }

  @override
  Future<List<RunSession>> getAllSessions() async {
    final query =
        _sessionBox
            .query(RunSessionModel_.isCompleted.equals(true))
            .order<int>(RunSessionModel_.startTime, flags: Order.descending)
            .build();
    final sessions = query.find();
    query.close();

    // Purgar sesiones con 0 metros — no deberían existir en memoria.
    final zeroDistIds = <int>[];
    final validSessions = <RunSession>[];
    for (final s in sessions) {
      if (s.totalDistanceMeters < 1.0) {
        zeroDistIds.add(s.id);
      } else {
        validSessions.add(s.toDomain());
      }
    }
    if (zeroDistIds.isNotEmpty) {
      _sessionBox.removeMany(zeroDistIds);
      debugPrint('🗑️ Purged ${zeroDistIds.length} zero-distance session(s)');
    }

    return validSessions;
  }

  @override
  Future<bool> hasLocationPermission() async {
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  @override
  Future<bool> requestLocationPermission() async {
    // Primero verificar si el servicio de ubicación está activo.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Intentar abrir configuración del sistema.
      await Geolocator.openLocationSettings();
      return false;
    }

    // Solicitar permiso de ubicación.
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }
}

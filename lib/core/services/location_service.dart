import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Estado de la ubicacion pasiva del usuario.
///
/// Provee la posicion GPS actual de forma continua para que el mapa
/// este centrado en tiempo real sin necesidad de pulsar "recentrar".
class LocationState {
  final LatLng? position;
  final bool isLoading;
  final bool hasPermission;
  final double? heading;

  const LocationState({
    this.position,
    this.isLoading = true,
    this.hasPermission = false,
    this.heading,
  });

  LocationState copyWith({
    LatLng? position,
    bool? isLoading,
    bool? hasPermission,
    double? heading,
  }) {
    return LocationState(
      position: position ?? this.position,
      isLoading: isLoading ?? this.isLoading,
      hasPermission: hasPermission ?? this.hasPermission,
      heading: heading ?? this.heading,
    );
  }
}

/// Servicio global de ubicacion pasiva.
///
/// Mantiene un stream GPS de frecuencia moderada (cada 10 metros de
/// desplazamiento) para que la pantalla de inicio muestre la posicion
/// del usuario en tiempo real. Cuando el tracking activo inicia, el
/// stream pasivo se pausa para evitar dos lecturas GPS simultaneas.
class LocationNotifier extends Notifier<LocationState> {
  StreamSubscription<Position>? _passiveSubscription;

  @override
  LocationState build() {
    ref.onDispose(_dispose);
    _initPassiveTracking();
    return const LocationState();
  }

  void _dispose() {
    _passiveSubscription?.cancel();
    _passiveSubscription = null;
  }

  Future<void> _initPassiveTracking() async {
    // 1. Verificar que el servicio de ubicacion este habilitado.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      state = state.copyWith(isLoading: false, hasPermission: false);
      return;
    }

    // 2. Verificar permisos.
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      state = state.copyWith(isLoading: false, hasPermission: false);
      return;
    }

    state = state.copyWith(hasPermission: true);

    // 3. Obtener posicion inicial rapida (one-shot).
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );
      state = state.copyWith(
        position: LatLng(pos.latitude, pos.longitude),
        heading: pos.heading,
        isLoading: false,
      );
    } catch (e) {
      debugPrint('[LocationService] Posicion inicial timeout: $e');
      state = state.copyWith(isLoading: false);
    }

    // 4. Iniciar stream pasivo (balanceado: emitir solo si se mueve 10+ metros).
    _startPassiveStream();
  }

  void _startPassiveStream() {
    const settings = LocationSettings(
      accuracy: LocationAccuracy.medium,
      distanceFilter: 10,
    );

    _passiveSubscription = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen(
      (Position pos) {
        state = state.copyWith(
          position: LatLng(pos.latitude, pos.longitude),
          heading: pos.heading,
          isLoading: false,
        );
      },
      onError: (Object error) {
        debugPrint('[LocationService] Error stream pasivo: $error');
      },
    );
  }

  /// Pausa el stream pasivo. Llamar cuando inicia el tracking activo
  /// para evitar dos streams GPS simultaneos (ahorro de bateria).
  void pausePassiveStream() {
    _passiveSubscription?.cancel();
    _passiveSubscription = null;
    debugPrint('[LocationService] Stream pasivo pausado (tracking activo)');
  }

  /// Reanuda el stream pasivo. Llamar cuando termina el tracking activo.
  void resumePassiveStream() {
    if (_passiveSubscription != null) return;
    _startPassiveStream();
    debugPrint('[LocationService] Stream pasivo reanudado');
  }
}

/// Provider global de ubicacion pasiva.
///
/// Se inicializa automaticamente al primer acceso y mantiene
/// la posicion actualizada mientras la app este en primer plano.
final locationServiceProvider =
    NotifierProvider<LocationNotifier, LocationState>(LocationNotifier.new);

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/run_controls.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/run_metrics_bar.dart';

/// Pantalla principal de tracking de carrera.
///
/// Muestra el mapa con tiles CartoDB Dark Matter,
/// la polyline del recorrido en tiempo real,
/// y los controles de Start/Pause/Stop.
class RunScreen extends ConsumerStatefulWidget {
  /// Crea la instancia de [RunScreen].
  const RunScreen({super.key});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  /// Controlador del mapa para centrar/mover programáticamente.
  final MapController _mapController = MapController();

  /// Flag para centrar en el usuario solo la primera vez.
  bool _hasCentered = false;

  @override
  void initState() {
    super.initState();
    // Verificar permisos al entrar a la pantalla.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(trackingControllerProvider.notifier).checkPermissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final TrackingState trackingState =
        ref.watch(trackingControllerProvider);

    // Centrar mapa en el último punto si estamos trackeando.
    _autoCenterMap(trackingState);

    return Scaffold(
      body: Stack(
        children: [
          // === MAPA ===
          _buildMap(trackingState),

          // === BARRA DE MÉTRICAS (arriba) ===
          if (trackingState.status != TrackingStatus.idle)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              child: RunMetricsBar(state: trackingState),
            ),

          // === CONTROLES (abajo) ===
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 24,
            left: 0,
            right: 0,
            child: RunControls(
              state: trackingState,
              onStart: _onStartPressed,
              onPause: _onPausePressed,
              onResume: _onResumePressed,
              onStop: _onStopPressed,
            ),
          ),

          // === MENSAJE DE ERROR ===
          if (trackingState.errorMessage != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              left: 24,
              right: 24,
              child: _buildErrorBanner(trackingState.errorMessage!),
            ),
        ],
      ),
    );
  }

  /// Construye el widget del mapa con flutter_map.
  Widget _buildMap(TrackingState trackingState) {
    // Puntos de la ruta convertidos a LatLng para flutter_map.
    final List<LatLng> routeLatLngs = trackingState.routePoints
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();

    return FlutterMap(
      mapController: _mapController,
      options: const MapOptions(
        // Centro por defecto: Buenos Aires (se moverá al primer punto GPS).
        initialCenter: LatLng(-34.6037, -58.3816),
        initialZoom: 16.0,
        maxZoom: 19.0,
        minZoom: 5.0,
      ),
      children: [
        // Capa de tiles — CartoDB Dark Matter (gratis, oscuro).
        TileLayer(
          urlTemplate:
              'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
          userAgentPackageName: 'com.stamin.app',
          maxZoom: 19,
        ),

        // Capa de polyline — ruta del recorrido.
        if (routeLatLngs.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: routeLatLngs,
                color: AppColors.primaryOrange,
                strokeWidth: 5.0,
                // Borde brillante tipo neon para estética RPG.
                borderColor: AppColors.primaryOrange.withAlpha(80),
                borderStrokeWidth: 10.0,
              ),
            ],
          ),

        // Marcador de posición actual.
        if (routeLatLngs.isNotEmpty)
          MarkerLayer(
            markers: [
              Marker(
                point: routeLatLngs.last,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryOrange.withAlpha(150),
                        blurRadius: 12,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Banner de error semi-transparente.
  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(40),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.redAccent, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  /// Centra el mapa automáticamente en la posición actual del usuario.
  void _autoCenterMap(TrackingState trackingState) {
    if (trackingState.routePoints.isEmpty) return;
    final lastPoint = trackingState.routePoints.last;
    final target = LatLng(lastPoint.latitude, lastPoint.longitude);

    if (!_hasCentered) {
      // Centrar la primera vez con zoom cercano.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(target, 17.0);
      });
      _hasCentered = true;
    } else if (trackingState.status == TrackingStatus.tracking) {
      // Seguir al usuario mientras trackea (cada punto nuevo).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(target, _mapController.camera.zoom);
      });
    }
  }

  // === CALLBACKS DE CONTROLES ===

  void _onStartPressed() {
    ref.read(trackingControllerProvider.notifier).startTracking();
  }

  void _onPausePressed() {
    ref.read(trackingControllerProvider.notifier).pauseTracking();
  }

  void _onResumePressed() {
    ref.read(trackingControllerProvider.notifier).resumeTracking();
  }

  Future<void> _onStopPressed() async {
    final session =
        await ref.read(trackingControllerProvider.notifier).stopTracking();
    if (session != null && mounted) {
      _hasCentered = false;
      // Resetear el controlador para la siguiente carrera.
      ref.read(trackingControllerProvider.notifier).resetTracking();
      // Navegar a la pantalla de resumen con la sesión.
      await Navigator.of(context).pushReplacementNamed(
        '/summary',
        arguments: session,
      );
    }
  }
}

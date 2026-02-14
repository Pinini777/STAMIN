import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/features/gamification/domain/entities/user_profile.dart';
import 'package:stamin/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';
import 'package:stamin/core/widgets/pixel_button.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/run_controls.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/run_metrics_bar.dart';

// ---------------------------------------------------------------------------
// Tipo de actividad local
// ---------------------------------------------------------------------------

enum ActivityType { walk, run, bike }

/// Pantalla Principal Map-First.
///
/// El [FlutterMap] ocupa toda la pantalla como capa 0.
/// Encima flotan: Header, FAB de ubicación y Action Sheet.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();

  // Estado local
  bool _isLoadingLocation = false;
  LatLng? _userPosition; // Posición GPS real (independiente de tracking)
  ActivityType _selectedActivity = ActivityType.run;

  // Animación del pulso del marcador
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  // -----------------------------------------------------------------------
  // Lifecycle
  // -----------------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    // Pulso animado para el marcador de usuario
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _locateUser();
      ref.read(trackingControllerProvider.notifier).checkPermissions();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // -----------------------------------------------------------------------
  // GPS helpers
  // -----------------------------------------------------------------------

  Future<void> _locateUser() async {
    if (_isLoadingLocation) return; // Evitar doble-tap
    setState(() => _isLoadingLocation = true);

    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) return;
      }
      if (perm == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final ll = LatLng(pos.latitude, pos.longitude);
      _mapController.move(ll, 16.0);
      setState(() => _userPosition = ll);
    } catch (e) {
      debugPrint('[MainScreen] _locateUser error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  // -----------------------------------------------------------------------
  // build
  // -----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final ts = ref.watch(trackingControllerProvider);
    final profile = ref.watch(userProfileProvider);

    // Auto-follow durante tracking
    _autoFollow(ts);

    // Derivar la posición "visible" del marcador:
    // Prioridad tracking > GPS idle  (nunca null → mapa arranca en Bs.As.)
    final LatLng markerPos = ts.routePoints.isNotEmpty
        ? LatLng(
            ts.routePoints.last.latitude,
            ts.routePoints.last.longitude,
          )
        : _userPosition ?? LatLng(-34.6037, -58.3816);

    return Scaffold(
      // Sin fondo blanco visible – el mapa ocupa todo
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ============ CAPA 0 — MAPA (fondo absoluto) ============
          Positioned.fill(child: _buildMap(ts, markerPos)),

          // ============ CAPA 1 — Loading bar ============
          if (_isLoadingLocation)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: Colors.transparent,
                  color: AppColors.primaryOrange,
                ),
              ),
            ),

          // ============ CAPA 2 — Header (solo idle) ============
          if (ts.status == TrackingStatus.idle)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: _buildHeader(profile),
                ),
              ),
            ),

          // ============ CAPA 3 — Metrics (solo tracking/paused) ============
          if (ts.status != TrackingStatus.idle)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: RunMetricsBar(state: ts),
                ),
              ),
            ),

          // ============ CAPA 4 — FAB Recentrar ============
          Positioned(
            right: 16,
            bottom: ts.status == TrackingStatus.idle ? 240 : 140,
            child: _buildRecenterFab(),
          ),

          // ============ CAPA 5 — Bottom Panel (Idle) ============
          if (ts.status == TrackingStatus.idle)
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: _buildActionCard(),
            ),

          // ============ CAPA 5b — Controls (Tracking/Paused) ============
          if (ts.status != TrackingStatus.idle)
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: RunControls(
                state: ts,
                onStart: () {},
                onPause: () => ref
                    .read(trackingControllerProvider.notifier)
                    .pauseTracking(),
                onResume: () => ref
                    .read(trackingControllerProvider.notifier)
                    .resumeTracking(),
                onStop: _onStopPressed,
              ),
            ),

          // ============ CAPA 6 — DEBUG OVERLAY (GPS telemetry) ============
          if (ts.status != TrackingStatus.idle)
            Positioned(
              top: 0,
              left: 0,
              child: SafeArea(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'PTS: ${ts.routePoints.length} | '
                    'LAT: ${markerPos.latitude.toStringAsFixed(4)} | '
                    'DIST: ${ts.distanceFormatted}km',
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 10,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Map widget
  // -----------------------------------------------------------------------

  Widget _buildMap(TrackingState ts, LatLng markerPos) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _userPosition ?? LatLng(-34.6037, -58.3816),
        initialZoom: 16.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        // 1. Tiles
        TileLayer(
          urlTemplate:
              'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
        ),

        // 2. Polyline (ruta) – solo cuando hay ≥ 2 puntos
        if (ts.routePoints.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: ts.routePoints
                    .map((p) => LatLng(p.latitude, p.longitude))
                    .toList(),
                color: AppColors.primaryOrange,
                strokeWidth: 5.0,
              ),
            ],
          ),

        // 3. Marcador de usuario — SIEMPRE visible si tenemos posición
        MarkerLayer(
          markers: [
            Marker(
              point: markerPos,
              width: 48,
              height: 48,
              child: _buildUserMarker(),
            ),
          ],
        ),
      ],
    );
  }

  // -----------------------------------------------------------------------
  // User Marker (pulsing avatar)
  // -----------------------------------------------------------------------

  Widget _buildUserMarker() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        final glow = _pulseAnim.value;
        return SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Capa 1: Pulso exterior (glow animado)
              Container(
                width: 44 + (glow * 4),
                height: 44 + (glow * 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryOrange
                      .withValues(alpha: 0.15 + (glow * 0.1)),
                ),
              ),
              // Capa 2: Anillo blanco sólido (borde del token)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryOrange
                          .withValues(alpha: 0.4 + (glow * 0.2)),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
              // Capa 3: Círculo interior naranja (el "token" del jugador)
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryOrange,
                ),
                child: const Icon(
                  Icons.navigation_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // -----------------------------------------------------------------------
  // Header overlay
  // -----------------------------------------------------------------------

  Widget _buildHeader(AsyncValue<UserProfile> profile) {
    // Título dinámico basado en la actividad seleccionada
    final roleTitle = switch (_selectedActivity) {
      ActivityType.run => 'RUNNER',
      ActivityType.bike => 'CYCLIST',
      ActivityType.walk => 'WALKER',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: profile.when(
        data: (p) => Row(
          children: [
            // Avatar con borde naranja
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryOrange, width: 2),
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey[200],
                backgroundImage: const AssetImage('assets/icon/app_icon.png'),
                onBackgroundImageError: (_, __) {},
                child: const Icon(Icons.person, size: 20, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 12),
            // Info Principal
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // TÍTULO DE ROL (Reactivo)
                  Text(
                    roleTitle,
                    style: GoogleFonts.pressStart2p(
                      fontSize: 10,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Nombre + Nivel
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          p.name.toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'LVL ${p.level}',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 8,
                            color: AppColors.xpGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // XP minibar
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${p.xpInCurrentLevel} XP',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 60,
                  height: 6,
                  child: LinearProgressIndicator(
                    value: p.levelProgress,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.primaryOrange),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ],
        ),
        loading: () => const SizedBox(
          height: 40,
          child: Center(
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primaryOrange)),
        ),
        error: (_, __) => const SizedBox.shrink(),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Action Card (Bottom — floating)
  // -----------------------------------------------------------------------

  Widget _buildActionCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- Row 1: Activity Selector ---
            _buildActivitySelector(),
            const SizedBox(height: 20),
            // --- Row 2: Big Start Button ---
            _buildStartButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: ActivityType.values.map((type) {
        final selected = type == _selectedActivity;
        return GestureDetector(
          onTap: () => setState(() => _selectedActivity = type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primaryOrange.withOpacity(0.1)
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.primaryOrange : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _iconFor(type),
                  size: 20,
                  color: selected ? AppColors.primaryOrange : Colors.grey[500],
                ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Text(
                    _labelFor(type),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStartButton() {
    return PixelButton(
      text: 'INICIAR',
      onPressed: () {
        ref.read(trackingControllerProvider.notifier).startTracking();
      },
      color: AppColors.primaryOrange,
      textColor: Colors.white,
      height: 60,
      fontSize: 16,
      icon: Icons.play_arrow_rounded,
    );
  }

  Widget _buildRecenterFab() {
    return FloatingActionButton.small(
      heroTag: 'recenter_fab',
      onPressed: _locateUser,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textDark,
      elevation: 4,
      child: _isLoadingLocation
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.my_location_rounded, size: 20),
    );
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  IconData _iconFor(ActivityType t) => switch (t) {
        ActivityType.walk => Icons.directions_walk_rounded,
        ActivityType.run => Icons.directions_run_rounded,
        ActivityType.bike => Icons.directions_bike_rounded,
      };

  String _labelFor(ActivityType t) => switch (t) {
        ActivityType.walk => 'Walk',
        ActivityType.run => 'Run',
        ActivityType.bike => 'Bike',
      };

  /// Auto-follow: mueve la cámara al último punto del tracking.
  void _autoFollow(TrackingState ts) {
    if (ts.routePoints.isEmpty) return;
    final last = LatLng(
      ts.routePoints.last.latitude,
      ts.routePoints.last.longitude,
    );
    // Actualizar _userPosition siempre que recibimos un punto real
    _userPosition = last;

    if (ts.status == TrackingStatus.tracking) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _mapController.move(last, _mapController.camera.zoom);
        } catch (_) {}
      });
    }
  }

  Future<void> _onStopPressed() async {
    // 1. Mostrar Loading Dialog (Bloqueante)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryOrange),
      ),
    );

    try {
      final activityTypeStr = _selectedActivity.name.toUpperCase();
      
      // 2. Await Persistencia real
      final sessionId = await ref
          .read(trackingControllerProvider.notifier)
          .stopTracking(activityType: activityTypeStr);
          
      // 3. Cerrar Loading
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // 4. Navegar o Mostrar Error
      if (sessionId != null && sessionId > 0 && mounted) {
        // Limpiar estado visual de tracking
        ref.read(trackingControllerProvider.notifier).resetTracking();
        
        // Navegar con ID seguro
        Navigator.of(context).pushNamed('/summary', arguments: sessionId);
      } else {
        throw Exception("Guardado fallido (ID inválido)");
      }
    } catch (e) {
      // Asegurar cierre de loading ante error
      if (mounted) {
         Navigator.of(context, rootNavigator: true).maybePop();
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ERROR CRÍTICO: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'REINTENTAR', onPressed: _onStopPressed),
          ),
        );
      }
    }
  }
}

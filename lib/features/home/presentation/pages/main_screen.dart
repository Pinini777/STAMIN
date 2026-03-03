import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/app_text_styles.dart';
import 'package:stamin/core/services/retro_sound_service.dart';
import 'package:stamin/core/services/location_service.dart';
import 'package:stamin/core/services/cached_tile_provider.dart';
import 'package:stamin/core/theme/theme_extensions.dart';
import 'package:stamin/core/widgets/pixel_container.dart';
import 'package:stamin/features/gamification/domain/entities/user_profile.dart';
import 'package:stamin/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';
import 'package:stamin/core/widgets/pixel_button.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/run_controls.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/run_metrics_bar.dart';
import 'package:stamin/features/activity/presentation/widgets/pixel_step_counter.dart';
import 'package:stamin/core/widgets/pixel_icon.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/session_mode_dialog.dart';
import 'package:stamin/features/run_tracking/presentation/widgets/domain_warning_dialog.dart';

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
  LatLng? _userPosition; // Posicion GPS real (independiente de tracking)
  ActivityType _selectedActivity = ActivityType.run;
  bool _hasInitialCentered = false; // Centrar mapa solo la primera vez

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
      // Inicializar el servicio de ubicacion pasiva (auto-centra el mapa).
      ref.read(locationServiceProvider);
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

  /// Centra el mapa en la posicion actual del LocationService.
  /// Respuesta instantanea: no hace llamadas de red, solo lee el estado.
  void _recenterMap() {
    final pos = ref.read(locationServiceProvider).position;
    if (pos != null) {
      _mapController.move(pos, 16.0);
      setState(() => _userPosition = pos);
    }
  }

  // -----------------------------------------------------------------------
  // build
  // -----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final ts = ref.watch(trackingControllerProvider);
    final profile = ref.watch(userProfileProvider);
    final locationState = ref.watch(locationServiceProvider);

    // Auto-follow durante tracking
    _autoFollow(ts);

    // Auto-centrar en la primera posicion pasiva recibida (una sola vez).
    if (!_hasInitialCentered &&
        ts.status == TrackingStatus.idle &&
        locationState.position != null) {
      _hasInitialCentered = true;
      _userPosition = locationState.position;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _mapController.move(locationState.position!, 16.0);
        } catch (_) {}
      });
    }

    // Actualizar posicion pasiva (sin forzar centrado del mapa).
    if (ts.status == TrackingStatus.idle && locationState.position != null) {
      _userPosition = locationState.position;
    }

    // Derivar la posicion "visible" del marcador:
    // Prioridad tracking > GPS idle (nunca null -> mapa arranca en Bs.As.)
    final LatLng markerPos =
        ts.routePoints.isNotEmpty
            ? LatLng(
              ts.routePoints.last.latitude,
              ts.routePoints.last.longitude,
            )
            : _userPosition ?? const LatLng(-34.6037, -58.3816);

    return Scaffold(
      // Sin fondo blanco visible – el mapa ocupa todo
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ============ CAPA 0 — MAPA (fondo absoluto) ============
          Positioned.fill(child: _buildMap(ts, markerPos)),

          // ============ CAPA 2 — Header (solo idle) ============
          if (ts.status == TrackingStatus.idle)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(profile),
                      const SizedBox(height: 12),
                      const SizedBox(height: 12),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            RetroSoundService().playButtonPress();
                            Navigator.of(
                              context,
                            ).pushNamed('/activity_history');
                          },
                          child: const PixelStepCounter(),
                        ),
                      ),
                    ],
                  ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: RunMetricsBar(state: ts),
                ),
              ),
            ),

          // ============ CAPA 4 — Floating Controls (History & Recenter) ============
          Positioned(
            right: 16,
            bottom: ts.status == TrackingStatus.idle ? 240 : 140,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ts.status == TrackingStatus.idle) ...[
                  _buildPixelFab(
                    heroTag: 'settings_btn',
                    onPressed:
                        () => Navigator.of(context).pushNamed('/settings'),
                    assetName: 'setting',
                    fallbackIcon: Icons.settings_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildPixelFab(
                    heroTag: 'history_btn',
                    onPressed:
                        () => Navigator.of(context).pushNamed('/history'),
                    assetName: 'history',
                    fallbackIcon: Icons.history,
                  ),
                  const SizedBox(height: 12),
                ],
                _buildRecenterFab(),
              ],
            ),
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
                onPause:
                    () =>
                        ref
                            .read(trackingControllerProvider.notifier)
                            .pauseTracking(),
                onResume:
                    () =>
                        ref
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(color: Colors.black87),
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
        initialCenter: _userPosition ?? const LatLng(-34.6037, -58.3816),
        initialZoom: 16.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        // 1. Tiles
        TileLayer(
          urlTemplate: context.mapTileUrl,
          subdomains: const ['a', 'b', 'c', 'd'],
          tileProvider: CachedTileProvider(),
        ),

        // 2. Polyline (ruta) – solo cuando hay ≥ 2 puntos
        if (ts.routePoints.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points:
                    ts.routePoints
                        .map((p) => LatLng(p.latitude, p.longitude))
                        .toList(),
                color: AppColors.primary,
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
                  color: AppColors.primary.withValues(
                    alpha: 0.15 + (glow * 0.1),
                  ),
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
                      color: AppColors.primary.withValues(
                        alpha: 0.4 + (glow * 0.2),
                      ),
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
                  color: AppColors.primary,
                ),
                child: const Icon(
                  Icons.navigation_rounded,
                  color: Color(0xFF1A1A1A),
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

    return PixelContainer(
      padding: const EdgeInsets.all(14),
      child: profile.when(
        data:
            (p) => Row(
              children: [
                // Avatar con borde pixel
                DecoratedBox(
                  decoration: const BoxDecoration(),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.none,
                      errorBuilder:
                          (_, __, ___) => Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.person,
                              size: 20,
                              color: Colors.grey,
                            ),
                          ),
                    ),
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
                          color: AppColors.primary,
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
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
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
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.primary,
                        ),
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        loading:
            () => const SizedBox(
              height: 40,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
        error: (_, __) => const SizedBox.shrink(),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Action Card (Bottom — floating)
  // -----------------------------------------------------------------------

  Widget _buildActionCard() {
    return PixelContainer(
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
    );
  }

  Widget _buildActivitySelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIdx = _selectedActivity.index;

    return LayoutBuilder(
      builder: (context, constraints) {
        final selectorWidth = constraints.maxWidth;
        final itemWidth = selectorWidth / ActivityType.values.length;

        return SizedBox(
          height: 78,
          child: Stack(
            children: [
              // ── Fondo base ─────────────────────────────────
              Row(
                children:
                    ActivityType.values.map((type) {
                      return Expanded(
                        child: Container(
                          height: 78,
                          decoration: BoxDecoration(
                            color:
                                isDark
                                    ? AppColors.surfaceVariantDark.withValues(
                                      alpha: 0.4,
                                    )
                                    : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.5),
                          ),
                        ),
                      );
                    }).toList(),
              ),

              // ── Sliding highlight ──────────────────────────
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                left: selectedIdx * itemWidth + 3,
                top: 3,
                width: itemWidth - 6,
                height: 72,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  decoration: const ShapeDecoration(
                    color: AppColors.primary,
                    shape: BeveledRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                    ),
                  ),
                ),
              ),

              // ── Pixel border animado del seleccionado ──────
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                left: selectedIdx * itemWidth + 3,
                top: 3,
                width: itemWidth - 6,
                height: 72,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _PixelBorderPainter(color: AppColors.primary),
                    size: Size(itemWidth - 6, 72),
                  ),
                ),
              ),

              // ── Tap targets + icon/label ───────────────────
              Row(
                children:
                    ActivityType.values.map((type) {
                      final selected = type == _selectedActivity;
                      const activeColor = AppColors.accent; // MORADO
                      final inactiveColor =
                          isDark
                              ? AppColors.textSecondaryDark
                              : Theme.of(context).colorScheme.onSurfaceVariant;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (_selectedActivity != type) {
                              // Play arcade sound
                              RetroSoundService().playMenuSelect();
                              setState(() => _selectedActivity = type);
                            }
                          },
                          child: SizedBox(
                            height: 78,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Ícono con scale-bounce
                                TweenAnimationBuilder<double>(
                                  tween: Tween(
                                    begin: selected ? 0.85 : 1.0,
                                    end: selected ? 1.0 : 0.85,
                                  ),
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.elasticOut,
                                  builder: (_, scale, child) {
                                    return Transform.scale(
                                      scale: scale,
                                      child: child,
                                    );
                                  },
                                  child: PixelIcon(
                                    assetName: _iconAssetNameFor(type),
                                    fallbackIcon: _iconFor(type),
                                    size: 32,
                                    color:
                                        selected ? activeColor : inactiveColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                // Label con opacidad animada
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 250),
                                  style: AppTextStyles.pixel7.copyWith(
                                    color:
                                        selected
                                            ? activeColor
                                            : inactiveColor.withValues(
                                              alpha: 0.7,
                                            ),
                                  ),
                                  child: Text(_labelFor(type).toUpperCase()),
                                ),
                                // Barra indicadora pixel bajo el seleccionado
                                const SizedBox(height: 4),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                  width: selected ? 20 : 0,
                                  height: 2,
                                  decoration: ShapeDecoration(
                                    color:
                                        selected
                                            ? activeColor
                                            : Colors.transparent,
                                    shape: const BeveledRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(1),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStartButton() {
    return PixelButton(
      text: 'INICIAR',
      onPressed: _onStartPressed,
      color: AppColors.primary,
      textColor: AppColors.accent,
      height: 60,
      fontSize: 16,
      iconWidget: const PixelIcon(
        assetName: 'run',
        fallbackIcon: Icons.play_arrow_rounded,
        size: 30,
        color: AppColors.accent,
      ),
    );
  }

  Future<void> _onStartPressed() async {
    RetroSoundService().playActionStart();
    
    // 1. Mostrar selector de modo
    final mode = await SessionModeDialog.show(context);
    if (mode == null || !mounted) return;

    // 2. Iniciar tracking con el modo seleccionado
    ref.read(trackingControllerProvider.notifier).startTracking(
      sessionMode: mode,
    );
  }

  /// FAB pixelado con estilo arcade — fondo coloreado, icono contrastante.
  Widget _buildPixelFab({
    required String heroTag,
    required VoidCallback onPressed,
    required String assetName,
    required IconData fallbackIcon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceLight;
    final iconColor = isDark ? AppColors.primary : AppColors.accent;

    return GestureDetector(
      onTap: () {
        RetroSoundService().playButtonPress();
        onPressed();
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.10),
              offset: const Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(
          child: PixelIcon(
            assetName: assetName,
            fallbackIcon: fallbackIcon,
            size: 28,
            color: iconColor,
          ),
        ),
      ),
    );
  }

  Widget _buildRecenterFab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.accent : AppColors.primary;
    final iconColor = isDark ? AppColors.primary : const Color(0xFF1A1A1A);

    return GestureDetector(
      onTap: () {
        RetroSoundService().playButtonPress();
        _recenterMap();
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15),
              offset: const Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(
          child: PixelIcon(
            assetName: 'location',
            fallbackIcon: Icons.my_location_rounded,
            size: 28,
            color: iconColor,
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  String _iconAssetNameFor(ActivityType t) => switch (t) {
    ActivityType.walk => 'walk',
    ActivityType.run => 'run',
    ActivityType.bike => 'bike',
  };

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
    final currentState = ref.read(trackingControllerProvider);
    String? sessionModeOverride;

    // ── Guardia: Validación Dominio Cerrado ──────────────────────
    if (currentState.isDominio && currentState.status != TrackingStatus.idle) {
      if (currentState.routePoints.isNotEmpty && currentState.distanceToStart > 10.0) {
        // Pausar momentáneamente mientras decide
        if (currentState.status == TrackingStatus.tracking) {
          ref.read(trackingControllerProvider.notifier).pauseTracking();
        }

        final action = await DomainWarningDialog.show(
          context,
          distanceToStart: currentState.distanceToStart,
        );

        if (action == false) {
          // Reanudar tracking si el usuario decidió seguir caminando
          ref.read(trackingControllerProvider.notifier).resumeTracking();
          return;
        } else if (action == true) {
          // Si decide terminar igual, cambiamos el modo a RECORRIDO
          sessionModeOverride = 'RECORRIDO';
        } else {
          // Si cerró el dialog sin elegir nada (backdrop tap), continuamos pausados.
          return;
        }
      }
    }

    // ── Guardia: sesión sin movimiento ──────────────────────────
    if (currentState.totalDistanceMeters < 1.0) {
      final shouldSave = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder:
            (ctx) => Dialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: const BeveledRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '¡ESPERA!',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 14,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No te has movido ni un metro.\n¡Deberías salir a explorar un poco!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 8,
                        color: AppColors.textPrimary,
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '¿Guardar la sesión de todas formas?',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: PixelButton(
                            text: 'VOLVER',
                            color: AppColors.primary,
                            onPressed: () => Navigator.of(ctx).pop(false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PixelButton(
                            text: 'GUARDAR',
                            color: AppColors.accent,
                            onPressed: () => Navigator.of(ctx).pop(true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      );

      if (shouldSave != true) {
        // El usuario decidió seguir — reanudar tracking
        if (currentState.status == TrackingStatus.paused) {
          ref.read(trackingControllerProvider.notifier).resumeTracking();
        }
        return;
      }
    }

    // ── Flujo normal de guardado ────────────────────────────────
    // 1. Mostrar Loading Dialog (Bloqueante)
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
    );

    try {
      final activityTypeStr = _selectedActivity.name.toUpperCase();

      // 2. Await Persistencia real
      final sessionId = await ref
          .read(trackingControllerProvider.notifier)
          .stopTracking(
            activityType: activityTypeStr,
            sessionModeOverride: sessionModeOverride,
          );

      // 3. Cerrar Loading (siempre)
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // 4. Navegación Blindada
      if (sessionId != null && sessionId > 0 && mounted) {
        ref.read(trackingControllerProvider.notifier).resetTracking();
        Navigator.of(context).pushNamed('/summary', arguments: sessionId);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo guardar la sesión (datos insuficientes?)'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ERROR CRÍTICO: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// PIXEL BORDER PAINTER — borde pixelado animado para selector
// ═══════════════════════════════════════════════════════════════

class _PixelBorderPainter extends CustomPainter {
  final Color color;
  final Paint _paint;

  _PixelBorderPainter({required this.color}) : _paint = Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    const px = 2.0; // tamaño de "pixel" del borde

    // Borde superior
    for (double x = px; x < size.width - px; x += px) {
      canvas.drawRect(Rect.fromLTWH(x, 0, px, px), _paint);
    }
    // Borde inferior
    for (double x = px; x < size.width - px; x += px) {
      canvas.drawRect(Rect.fromLTWH(x, size.height - px, px, px), _paint);
    }
    // Borde izquierdo
    for (double y = px; y < size.height - px; y += px) {
      canvas.drawRect(Rect.fromLTWH(0, y, px, px), _paint);
    }
    // Borde derecho
    for (double y = px; y < size.height - px; y += px) {
      canvas.drawRect(Rect.fromLTWH(size.width - px, y, px, px), _paint);
    }
  }

  @override
  bool shouldRepaint(_PixelBorderPainter oldDelegate) =>
      color != oldDelegate.color;
}

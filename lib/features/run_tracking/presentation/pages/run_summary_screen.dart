import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/theme_extensions.dart';
import 'package:stamin/core/utils/territory_helper.dart';
import 'package:stamin/core/widgets/pixel_button.dart';
import 'package:stamin/core/services/retro_sound_service.dart';
import 'package:stamin/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';

/// Pantalla de resumen post-carrera estilo "Mission Report" con mapa de territorio.
/// REDISEÑO: Split View (Mapa Arriba / Datos Abajo) para evitar superposiciones.
class RunSummaryScreen extends ConsumerStatefulWidget {
  final int sessionId;

  const RunSummaryScreen({super.key, required this.sessionId});

  @override
  ConsumerState<RunSummaryScreen> createState() => _RunSummaryScreenState();
}

class _RunSummaryScreenState extends ConsumerState<RunSummaryScreen>
    with TickerProviderStateMixin {
  late final AnimationController _xpBarController;
  int _displayedXp = 0;
  Timer? _xpCounterTimer;
  bool _animationsStarted = false;

  // Calculados
  List<LatLng> _routeLatLngs = [];
  List<LatLng> _territoryLatLngs = [];
  double _calculatedAreaSqM = 0;
  LatLngBounds? _mapBounds;

  @override
  void initState() {
    super.initState();
    _xpBarController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  void _calculateTerritory(RunSession session) {
    if (_routeLatLngs.isNotEmpty) return; // Ya calculado

    final points = session.routePoints;
    if (points.isEmpty) return;

    // 1. Convertir a LatLng para mapa
    _routeLatLngs = points.map((p) => LatLng(p.latitude, p.longitude)).toList();

    // 2. Calcular Convex Hull (Territorio)
    final hullPoints = TerritoryHelper.calculateConvexHull(points);
    _territoryLatLngs =
        hullPoints.map((p) => LatLng(p.latitude, p.longitude)).toList();

    // 3. Calcular Área Real (m²)
    _calculatedAreaSqM = TerritoryHelper.calculateArea(hullPoints);

    // 4. Calcular Bounds para centrar mapa
    _mapBounds = LatLngBounds.fromPoints(_routeLatLngs);
  }

  void _startAnimations(RunSession session) {
    if (_animationsStarted) return;
    _animationsStarted = true;
    _xpBarController.forward();

    final totalXp = session.xpEarned;
    if (totalXp > 0) {
      const duration = Duration(milliseconds: 1500);
      const interval = Duration(milliseconds: 30);
      final steps = duration.inMilliseconds ~/ interval.inMilliseconds;
      final stepXp = totalXp / steps;
      double current = 0;

      _xpCounterTimer = Timer.periodic(interval, (timer) {
        current += stepXp;
        if (current >= totalXp) {
          if (mounted) setState(() => _displayedXp = totalXp);
          timer.cancel();
        } else {
          if (mounted) setState(() => _displayedXp = current.floor());
        }
      });
    }
  }

  @override
  void dispose() {
    _xpBarController.dispose();
    _xpCounterTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(runSessionProvider(widget.sessionId));

    return Scaffold(
      body: sessionAsync.when(
        loading:
            () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (session) {
          if (session == null) {
            // == TESTING MODE (ID 0) ==
            if (widget.sessionId == 0) {
              return _buildLayout(null, isTestMode: true);
            }
            return const Center(child: Text('SESSION NOT FOUND'));
          }

          // Calcular geometría una vez
          final hasPoints = session.routePoints.isNotEmpty;
          if (hasPoints) {
            _calculateTerritory(session);
          }

          // Iniciar animaciones post-build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _startAnimations(session);
          });

          return _buildLayout(session, isTestMode: false);
        },
      ),
    );
  }

  Widget _buildLayout(RunSession? session, {required bool isTestMode}) {
    // Si estamos en test mode, generamos datos fake
    if (isTestMode && session == null) {
      _generateTestData();
      session = RunSession(
        id: 0,
        startTime: DateTime.now(),
        totalDistanceMeters: 5000,
        elapsedSeconds: 1800,
        xpEarned: 500,
        areaSqM: 1500,
      );
    }

    return Column(
      children: [
        // ============================================
        // 1. ZONA MAPA (Superior - 55%)
        // ============================================
        Expanded(
          flex: 55,
          child: Stack(
            children: [
              // El Mapa
              FlutterMap(
                options: MapOptions(
                  initialCenter: _mapBounds!.center,
                  initialZoom: 15.0,
                  initialCameraFit: CameraFit.bounds(
                    bounds: _mapBounds!,
                    // Padding extra arriba para el título flotante, y abajo para que no pegue al borde
                    padding: const EdgeInsets.only(
                      top: 100,
                      bottom: 40,
                      left: 40,
                      right: 40,
                    ),
                  ),
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none, // Mapa estático
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: context.mapTileUrl,
                    subdomains: const ['a', 'b', 'c'],
                  ),
                  // Territorio (Polígono) - ESTILO PIXEL RETRO
                  PolygonLayer(
                    polygons: [
                      Polygon(
                        points: _territoryLatLngs,
                        // Relleno: Naranja semitransparente un poco más fuerte
                        color: AppColors.primary.withValues(alpha: 0.4),
                        // Borde: "Pixeleado" (Punteado grueso)
                        borderColor: AppColors.primary,
                        borderStrokeWidth: 6, // Grueso para simular blocks
                        isDotted: true, // Efecto punteado/digital
                        isFilled: true,
                      ),
                    ],
                  ),
                  // PolylineLayer ELIMINADA (Ruta blanca) a petición del usuario
                ],
              ),

              // Overlay Título (Gradiente superior + Texto)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 140, // Espacio para el título
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(
                          context,
                        ).scaffoldBackgroundColor.withValues(alpha: 0.95),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: SafeArea(child: _buildTitleOverlay()),
                ),
              ),
            ],
          ),
        ),

        // ============================================
        // 2. ZONA DATOS (Inferior - 45%)
        // ============================================
        Expanded(
          flex: 45,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              // Borde superior estilo pixel art
              border: const Border(
                top: BorderSide(color: AppColors.xpGold, width: 4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // XP Bar prominentemente
                  _buildXpSection(session!),

                  // Grid de Stats
                  _buildStatsGrid(session),

                  // Botón Final
                  PixelButton(
                    text: isTestMode ? 'SALIR (TEST)' : 'GUARDAR Y SALIR',
                    onPressed:
                        isTestMode
                            ? () => Navigator.of(context).pop()
                            : () => _onSaveAndExit(session!),
                    color: isTestMode ? Colors.red : AppColors.primary,
                    textColor: Colors.white,
                    icon: Icons.save_alt_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _generateTestData() {
    if (_routeLatLngs.isNotEmpty) return;
    const center = LatLng(-34.6037, -58.3816);
    final offsets = [
      const LatLng(-0.005, -0.005),
      const LatLng(-0.005, 0.005),
      const LatLng(0.005, 0.005),
      const LatLng(0.005, -0.005),
    ];
    final route =
        offsets
            .map(
              (o) => LatLng(
                center.latitude + o.latitude,
                center.longitude + o.longitude,
              ),
            )
            .toList();

    _routeLatLngs = route;
    _territoryLatLngs = route;
    _mapBounds = LatLngBounds.fromPoints(route);
    _calculatedAreaSqM = 1500;
    _displayedXp = 500;
  }

  Widget _buildTitleOverlay() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flag_rounded, color: AppColors.primary, size: 24),
            const SizedBox(width: 10),
            Text(
              'TERRITORIO',
              style: GoogleFonts.pressStart2p(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.flag_rounded, color: AppColors.primary, size: 24),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'CONQUISTADO',
          style: GoogleFonts.pressStart2p(
            fontSize: 20,
            color: AppColors.primary,
            shadows: [const Shadow(color: AppColors.primary, blurRadius: 15)],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(RunSession session) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'DISTANCIA',
                value: session.distanceFormatted,
                unit: 'km',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'TIEMPO',
                value: session.timeFormatted,
                unit: '',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'RITMO',
                value: session.paceFormatted,
                unit: 'min/km',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'DOMINIO',
                value: _calculatedAreaSqM.toStringAsFixed(0),
                unit: 'm²',
                isHighlight: true, // Destacar el dominio
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildXpSection(RunSession session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'XP OBTENIDA',
              style: GoogleFonts.pressStart2p(
                fontSize: 10,
                color: AppColors.xpGold,
              ),
            ),
            Text(
              '+$_displayedXp',
              style: GoogleFonts.pressStart2p(
                fontSize: 16,
                color: AppColors.xpGold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 16, // Barra más compacta
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _xpBarController,
            builder: (context, child) {
              return FractionallySizedBox(
                widthFactor: _xpBarController.value.clamp(0.0, 1.0),
                child: Container(color: AppColors.xpGold),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _onSaveAndExit(RunSession session) async {
    RetroSoundService().playMenuSelect(); // Sonido interactivo
    final userRepo = ref.read(userProfileRepositoryProvider);
    final oldProfile = await userRepo.getProfile();
    final oldLevel = oldProfile.level;

    final newProfile = await userRepo.addSessionData(
      xpGained: session.xpEarned,
      distanceMeters: session.totalDistanceMeters,
    );

    ref.invalidate(sessionsListProvider);
    ref.invalidate(userProfileProvider);

    if (newProfile.level > oldLevel && mounted) {
      RetroSoundService().playSuccess(); // Fanfarria mayor por nivel arriba
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accentViolet,
          duration: const Duration(seconds: 3),
          content: Text(
            '¡LEVEL UP! AHORA ERES NIVEL ${newProfile.level}',
            style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 2));
    }

    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    }
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool isHighlight;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(2, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.pressStart2p(
              fontSize: 8,
              color:
                  isHighlight
                      ? AppColors.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.pressStart2p(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 8,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

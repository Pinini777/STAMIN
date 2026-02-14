import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/utils/territory_helper.dart';
import 'package:stamin/core/widgets/pixel_button.dart';
import 'package:stamin/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';

/// Pantalla de resumen post-carrera estilo "Mission Report" con mapa de territorio.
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
      backgroundColor: AppColors.backgroundDark,
      body: sessionAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryOrange)),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (session) {
          if (session == null) {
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

          return Stack(
            children: [
              // CAPA 1: MAPA DE FONDO (Si hay puntos)
              if (hasPoints && _mapBounds != null)
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.4, // Oscurecido para no competir con texto
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: _mapBounds!.center,
                        initialZoom: 15.0,
                        initialCameraFit: CameraFit.bounds(
                          bounds: _mapBounds!,
                          padding: const EdgeInsets.all(50),
                        ),
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.none, // Mapa estático
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c'],
                        ),
                        // Territorio (Polígono)
                        PolygonLayer(
                          polygons: [
                            Polygon(
                              points: _territoryLatLngs,
                              color: AppColors.primaryOrange.withOpacity(0.2),
                              borderColor: AppColors.primaryOrange,
                              borderStrokeWidth: 2,
                              isFilled: true,
                            ),
                          ],
                        ),
                        // Ruta (Línea)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _routeLatLngs,
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // CAPA 2: GRADIENTE PARA TEXTO
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.backgroundDark.withOpacity(0.8),
                        AppColors.backgroundDark.withOpacity(0.6),
                        AppColors.backgroundDark, // Full negro abajo para botones
                      ],
                    ),
                  ),
                ),
              ),

              // CAPA 3: CONTENIDO UI
              SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    children: [
                      const Spacer(),

                      // TÍTULO
                      _buildTitleSection(),

                      const SizedBox(height: 40),

                      // STATS
                      _buildStatsGrid(session),

                      const SizedBox(height: 32),

                      // XP
                      _buildXpSection(session),

                      const Spacer(flex: 2),

                      // BOTÓN
                      PixelButton(
                        text: 'GUARDAR Y SALIR',
                        onPressed: () => _onSaveAndExit(session),
                        color: AppColors.primaryOrange,
                        textColor: Colors.white,
                        icon: Icons.save_alt_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: AppColors.sunsetGradient,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 0,
                offset: Offset(4, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.flag_rounded, // Bandera de conquista
            color: Colors.white,
            size: 36,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'TERRITORIO',
          style: GoogleFonts.pressStart2p(
            fontSize: 20,
            color: Colors.white,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'CONQUISTADO',
          style: GoogleFonts.pressStart2p(
            fontSize: 18, // Ajustado para que quepa mejor
            color: AppColors.primaryOrange,
            letterSpacing: 2,
            shadows: [
              const Shadow(
                color: AppColors.primaryOrange,
                blurRadius: 20,
              ),
            ],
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
                // USAR EL ÁREA REAL CALCULADA POR CONVEX HULL
                value: _calculatedAreaSqM.toStringAsFixed(0),
                unit: 'm²',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildXpSection(RunSession session) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        border: Border.all(color: AppColors.xpGold, width: 2),
        boxShadow: const [
           BoxShadow(
            color: Colors.black,
            offset: Offset(4, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'XP GANADA',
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
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _xpBarController,
            builder: (context, child) {
              return Container(
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _xpBarController.value.clamp(0.0, 1.0),
                  child: Container(
                    color: AppColors.xpGold,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _onSaveAndExit(RunSession session) async {
    // 1. Guardar en UserProfile (Persistencia Gamificación)
    final userRepo = ref.read(userProfileRepositoryProvider);
    final oldProfile = await userRepo.getProfile();
    final oldLevel = oldProfile.level;

    final newProfile = await userRepo.addSessionData(
      xpGained: session.xpEarned,
      distanceMeters: session.totalDistanceMeters,
    );

    // 2. Refrescar UI Home
    ref.invalidate(sessionsListProvider);
    ref.invalidate(userProfileProvider);

    // 3. Feedback Level Up
    if (newProfile.level > oldLevel && mounted) {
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

    // 4. Salir
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    }
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withOpacity(0.9), // Fondo más opaco para leer sobre mapa
        border: Border.all(color: AppColors.surfaceVariant, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(4, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.pressStart2p(
              fontSize: 8,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.pressStart2p(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          if (unit.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              unit,
              style: GoogleFonts.pressStart2p(
                fontSize: 8,
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

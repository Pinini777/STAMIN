import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';

/// Pantalla principal (Home) con el historial de carreras.
/// Incorpora el Header de Gamificación (User Profile).
class HomeScreen extends ConsumerWidget {
  /// Crea el [HomeScreen].
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchar el provider de sesiones.
    final AsyncValue<List<RunSession>> sessionsAsync =
        ref.watch(sessionsListProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      // AppBar simplificada: solo título.
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDark,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          'STAMIN',
          style: GoogleFonts.pressStart2p(
            fontSize: 18,
            color: AppColors.primaryOrange,
            letterSpacing: 3,
          ),
        ),
      ),
      body: Column(
        children: [
          // Header de Perfil (Gamificación).
          const _ProfileHeader(),

          // Lista de Sesiones.
          Expanded(
            child: sessionsAsync.when(
              data: (List<RunSession> sessions) {
                if (sessions.isEmpty) {
                  return _buildEmptyState();
                }
                return _buildSessionList(sessions);
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryOrange),
              ),
              error: (Object error, StackTrace stack) => Center(
                child: Text(
                  'Error cargando historial:\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          ),
        ],
      ),
      // FAB para iniciar nueva carrera.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startNewRun(context),
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textPrimary,
        icon: const Icon(Icons.directions_run_rounded),
        label: Text(
          'NEW RUN',
          style: GoogleFonts.pressStart2p(
            fontSize: 9,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  /// Estado vacío cuando no hay carreras guardadas.
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.directions_run_rounded,
              size: 64,
              color: AppColors.textDisabled.withAlpha(80),
            ),
            const SizedBox(height: 24),
            Text(
              'NO MISSIONS YET',
              style: GoogleFonts.pressStart2p(
                fontSize: 12,
                color: AppColors.textDisabled,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Inicia tu primera carrera\npara ganar XP.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Lista de sesiones con cards neón.
  Widget _buildSessionList(List<RunSession> sessions) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: sessions.length,
      itemBuilder: (BuildContext context, int index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _SessionCard(session: sessions[index]),
        );
      },
    );
  }

  /// Navegar a RunScreen para iniciar una nueva carrera.
  void _startNewRun(BuildContext context) {
    Navigator.of(context).pushNamed('/run');
  }
}

/// Header componente local para mostrar el perfil del usuario.
class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.xpGold.withAlpha(40),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar (Icono).
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.xpGold.withAlpha(20),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.xpGold, width: 2),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.xpGold,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          // Info (Nivel + Barra).
          Expanded(
            child: profileAsync.when(
              data: (profile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          profile.name.toUpperCase(),
                          style: GoogleFonts.pressStart2p(
                            fontSize: 10,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'LVL ${profile.level}',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 10,
                            color: AppColors.xpGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Barra de progreso.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: profile.levelProgress,
                        backgroundColor: AppColors.backgroundDark,
                        color: AppColors.accentTurquoise,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.xpInCurrentLevel} / 1000 XP',
                      style: GoogleFonts.robotoMono(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(
                color: AppColors.primaryOrange,
                backgroundColor: AppColors.surfaceVariant,
              ),
              error: (_, __) => const Text(
                'Error loading profile',
                style: TextStyle(color: Colors.red, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card de una sesión de carrera en el historial.
class _SessionCard extends StatelessWidget {
  final RunSession session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryOrange.withAlpha(40),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryOrange.withAlpha(12),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila superior: fecha + XP.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(session.startTime),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.xpGold.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.xpGold.withAlpha(60),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.xpGold,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${session.xpEarned} XP',
                      style: GoogleFonts.robotoMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.xpGold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Fila de métricas.
          Row(
            children: [
              _MetricChip(
                icon: Icons.straighten_rounded,
                value: '${session.distanceFormatted} km',
              ),
              const SizedBox(width: 16),
              _MetricChip(
                icon: Icons.timer_rounded,
                value: session.timeFormatted,
              ),
              const SizedBox(width: 16),
              _MetricChip(
                icon: Icons.speed_rounded,
                value: '${session.paceFormatted} /km',
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Formatea la fecha como "12 Feb 2026, 19:03".
  String _formatDate(DateTime date) {
    const months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    final month = months[date.month - 1];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} $month ${date.year}, $hour:$minute';
  }
}

/// Chip compacto para mostrar una métrica con ícono.
class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String value;

  const _MetricChip({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.textDisabled, size: 14),
        const SizedBox(width: 4),
        Text(
          value,
          style: GoogleFonts.robotoMono(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/app_text_styles.dart';
import 'package:stamin/core/widgets/pixel_container.dart';
import 'package:stamin/features/activity/domain/entities/daily_step_record.dart';
import 'package:stamin/features/activity/presentation/providers/activity_provider.dart';
import 'package:stamin/features/settings/presentation/providers/settings_provider.dart';

// ─────────────────────────────────────────────────────────────
// Historial de Pasos Diarios — Rediseño con más estadísticas
// ─────────────────────────────────────────────────────────────

// Umbrales de actividad para color de barras
// Umbrales calculados en base al objetivo del usuario

class ActivityHistoryScreen extends ConsumerStatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  ConsumerState<ActivityHistoryScreen> createState() =>
      _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends ConsumerState<ActivityHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text('ACTIVITY LOG', style: AppTextStyles.pixel13),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
          labelStyle: AppTextStyles.pixel10,
          tabs: const [
            Tab(text: 'WEEK'),
            Tab(text: 'MONTH'),
            Tab(text: 'YEAR'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _KeepAliveChart(days: 7, label: 'LAST 7 DAYS'),
          _KeepAliveChart(days: 30, label: 'LAST 30 DAYS'),
          _KeepAliveChart(days: 365, label: 'LAST 365 DAYS'),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// KEEP-ALIVE WRAPPER — evita destruir tabs al cambiar
// ═══════════════════════════════════════════════════════════════

class _KeepAliveChart extends StatefulWidget {
  final int days;
  final String label;
  const _KeepAliveChart({required this.days, required this.label});

  @override
  State<_KeepAliveChart> createState() => _KeepAliveChartState();
}

class _KeepAliveChartState extends State<_KeepAliveChart>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return _HistoryChart(days: widget.days, label: widget.label);
  }
}

// ═══════════════════════════════════════════════════════════════
// HISTORY CHART — con estadísticas enriquecidas
// ═══════════════════════════════════════════════════════════════

class _HistoryChart extends ConsumerWidget {
  final int days;
  final String label;

  const _HistoryChart({required this.days, required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(activityHistoryProvider(days));
    final stepsTodayAsync = ref.watch(dailyStepsProvider);
    final stepGoal = ref.watch(stepGoalProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final onFireThreshold = stepGoal;
    final activeThreshold = (stepGoal / 2).toInt();

    return historyAsync.when(
      loading:
          () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
      error:
          (e, _) => Center(
            child: Text('Error: $e', style: const TextStyle(color: Colors.red)),
          ),
      data: (history) {
        final stepsToday = stepsTodayAsync.asData?.value ?? 0;
        final now = DateTime.now();
        final todayRecord = DailyStepRecord(
          date: DateTime(now.year, now.month, now.day),
          steps: stepsToday,
        );

        final pastRecords =
            history.where((r) => !_isSameDay(r.date, now)).toList();
        final allRecords = [...pastRecords, todayRecord];
        allRecords.sort((a, b) => a.date.compareTo(b.date));

        // ── Estadísticas derivadas ───────────────────────
        final totalSteps = allRecords.fold<int>(0, (s, r) => s + r.steps);
        final activeDays = allRecords.where((r) => r.steps > 0).length;
        final avgDaily = activeDays > 0 ? totalSteps ~/ activeDays : 0;
        final bestDay =
            allRecords.isEmpty
                ? 0
                : allRecords.map((r) => r.steps).reduce(math.max);
        final streak = _calculateStreak(allRecords, now, activeThreshold);

        // ── Datos para gráfico ───────────────────────────
        List<_ChartData> chartData;
        if (days > 35) {
          chartData = _aggregateByMonth(allRecords, activeThreshold, onFireThreshold);
        } else {
          chartData =
              allRecords
                  .map(
                    (r) => _ChartData(
                      label: DateFormat.E().format(r.date).substring(0, 1),
                      fullDate: DateFormat('d MMM').format(r.date),
                      value: r.steps,
                      color: _barColor(r.steps, isDark, activeThreshold, onFireThreshold),
                      isToday: _isSameDay(r.date, now),
                    ),
                  )
                  .toList();
        }

        if (chartData.isEmpty) {
          return Center(
            child: Text(
              'NO DATA',
              style: AppTextStyles.pixel12.copyWith(
                color:
                    isDark
                        ? AppColors.textDisabledDark
                        : AppColors.textDisabledLight,
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, outerConstraints) {
            // Altura proporcional al viewport, con mínimo de 200
            final chartHeight = (outerConstraints.maxHeight * 0.48).clamp(
              200.0,
              400.0,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Column(
                children: [
                  // ── Total de pasos hero ──────────────
                  Text(
                    'TOTAL STEPS',
                    style: AppTextStyles.pixel8.copyWith(
                      color:
                          isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatNumber(totalSteps),
                    style: AppTextStyles.pixel22.copyWith(
                      color: AppColors.xpGold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Stats row ────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.trending_up_rounded,
                          label: 'DIARIO',
                          value: _formatNumber(avgDaily),
                          color: AppColors.primary,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.emoji_events_rounded,
                          label: 'BEST',
                          value: _formatNumber(bestDay),
                          color: AppColors.secondary,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          label: 'RACHA',
                          value: '$streak d',
                          color: AppColors.success,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ── Leyenda de actividad ─────────────
                  _ActivityLegend(isDark: isDark, activeThreshold: activeThreshold, onFireThreshold: onFireThreshold),
                  const SizedBox(height: 20),

                  // ── Gráfico de barras ────────────────
                  SizedBox(
                    height: chartHeight,
                    child: _PixelBarChart(data: chartData, isDark: isDark),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── Helpers ──────────────────────────────────────────────

  Color _barColor(int steps, bool isDark, int activeThreshold, int onFireThreshold) {
    if (steps >= onFireThreshold) return AppColors.secondary;
    if (steps >= activeThreshold) return AppColors.primary;
    return isDark
        ? AppColors.textDisabledDark.withValues(alpha: 0.6)
        : const Color(0xFFD0D0D0);
  }

  int _calculateStreak(List<DailyStepRecord> records, DateTime now, int activeThreshold) {
    if (records.isEmpty) return 0;
    int streak = 0;
    // Recorrer hacia atrás desde hoy
    for (int i = 0; i < records.length; i++) {
      final checkDate = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final found = records.any(
        (r) => _isSameDay(r.date, checkDate) && r.steps >= activeThreshold,
      );
      if (found) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  String _formatNumber(int num) {
    if (num > 1000000) return '${(num / 1000000).toStringAsFixed(1)}M';
    if (num > 1000) return '${(num / 1000).toStringAsFixed(1)}K';
    return '$num';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<_ChartData> _aggregateByMonth(List<DailyStepRecord> records, int activeThreshold, int onFireThreshold) {
    final List<_ChartData> result = [];
    if (records.isEmpty) return result;

    final now = DateTime.now();
    for (int i = 11; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final monthLabel = DateFormat('MMM').format(d);

      int monthTotal = 0;
      for (var r in records) {
        if (r.date.year == d.year && r.date.month == d.month) {
          monthTotal += r.steps;
        }
      }

      final isCurrentMonth = d.year == now.year && d.month == now.month;
      result.add(
        _ChartData(
          label: monthLabel.substring(0, 1),
          fullDate: monthLabel,
          value: monthTotal,
          color:
              monthTotal >= onFireThreshold * 15
                  ? AppColors.secondary
                  : monthTotal >= activeThreshold * 15
                  ? AppColors.primary
                  : const Color(0xFFD0D0D0),
          isToday: isCurrentMonth,
        ),
      );
    }
    return result;
  }
}

// ═══════════════════════════════════════════════════════════════
// STAT CARD — mini tarjeta de estadística
// ═══════════════════════════════════════════════════════════════

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return PixelContainer(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: AppTextStyles.pixel10.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.pixel5.copyWith(
                color:
                    isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// LEYENDA DE NIVELES DE ACTIVIDAD
// ═══════════════════════════════════════════════════════════════

class _ActivityLegend extends StatelessWidget {
  final bool isDark;
  final int activeThreshold;
  final int onFireThreshold;

  const _ActivityLegend({
    required this.isDark,
    required this.activeThreshold,
    required this.onFireThreshold,
  });

  @override
  Widget build(BuildContext context) {
    final restColor =
        isDark
            ? AppColors.textDisabledDark.withValues(alpha: 0.6)
            : const Color(0xFFD0D0D0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendDot(
          color: restColor,
          label: '<${activeThreshold ~/ 1000}K',
          isDark: isDark,
        ),
        const SizedBox(width: 16),
        _LegendDot(
          color: AppColors.primary,
          label: '${activeThreshold ~/ 1000}K+',
          isDark: isDark,
        ),
        const SizedBox(width: 16),
        _LegendDot(
          color: AppColors.secondary,
          label: '${onFireThreshold ~/ 1000}K+ 🔥',
          isDark: isDark,
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDark;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: ShapeDecoration(
            color: color,
            shape: const BeveledRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(1)),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.inter10.copyWith(
            color:
                isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// CHART DATA MODEL
// ═══════════════════════════════════════════════════════════════

class _ChartData {
  final String label;
  final String fullDate;
  final int value;
  final Color color;
  final bool isToday;

  _ChartData({
    required this.label,
    required this.fullDate,
    required this.value,
    required this.color,
    this.isToday = false,
  });
}

// ═══════════════════════════════════════════════════════════════
// PIXEL BAR CHART — rediseñado con niveles de actividad
// ═══════════════════════════════════════════════════════════════

class _PixelBarChart extends StatelessWidget {
  final List<_ChartData> data;
  final bool isDark;

  const _PixelBarChart({required this.data, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox();

    final maxValue = data.map((e) => e.value).reduce(math.max);
    final safeMax = maxValue == 0 ? 1 : maxValue;

    // Altura reservada para labels + separador + dot
    const bottomSectionHeight = 28.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final barWidth = ((availableWidth / data.length) * 0.55).clamp(
          4.0,
          28.0,
        );
        final spacing = ((availableWidth / data.length) - barWidth).clamp(
          2.0,
          12.0,
        );
        // Usar altura disponible menos espacio del footer
        final barsAreaHeight = (constraints.maxHeight - bottomSectionHeight)
            .clamp(40.0, 800.0);
        final maxBarHeight = barsAreaHeight * 0.85;

        return Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            // ── Área de barras con altura explícita ──
            SizedBox(
              height: barsAreaHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children:
                    data.map((d) {
                      final heightPct = d.value / safeMax;
                      final barHeight = maxBarHeight * heightPct + 3;

                      return SizedBox(
                        width: barWidth + spacing,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Valor sobre la barra
                            if (d.value > 0 && data.length <= 12)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Text(
                                    _shortValue(d.value),
                                    style: AppTextStyles.inter7w600.copyWith(
                                      color:
                                          isDark
                                              ? AppColors.textSecondaryDark
                                              : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              ),

                            // Barra principal
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: barHeight),
                              duration: Duration(
                                milliseconds: 300 + (data.indexOf(d) * 30),
                              ),
                              curve: Curves.easeOutCubic,
                              builder: (_, h, __) {
                                return Container(
                                  width: barWidth,
                                  height: h,
                                  decoration: ShapeDecoration(
                                    color: d.color,
                                    shape: const BeveledRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(2),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            // Dot indicador "hoy"
                            if (d.isToday)
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: AppColors.xpGold,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
              ),
            ),

            // ── Separador + etiquetas ──
            Container(
              height: 1,
              margin: const EdgeInsets.only(top: 4),
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children:
                  data.map((d) {
                    return SizedBox(
                      width: barWidth + spacing,
                      child: Text(
                        d.label,
                        textAlign: TextAlign.center,
                        style: (data.length > 12
                                ? AppTextStyles.pixel5
                                : AppTextStyles.pixel7)
                            .copyWith(
                              color:
                                  d.isToday
                                      ? AppColors.xpGold
                                      : isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                            ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        );
      },
    );
  }

  String _shortValue(int v) {
    if (v >= 10000) return '${(v / 1000).toStringAsFixed(0)}K';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}

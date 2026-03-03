import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/services/objectbox_service.dart';
import 'package:stamin/features/activity/data/repositories/activity_repository_impl.dart';
import 'package:stamin/features/activity/domain/entities/daily_step_record.dart';
import 'package:stamin/features/activity/domain/repositories/activity_repository.dart';

/// Provider del Repositorio de Actividad.
/// Inicializa el listener del podómetro automáticamente.
final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  final objectBox = ref.watch(objectBoxServiceProvider);
  final repo = ActivityRepositoryImpl(objectBox);
  
  // Inicializar (conectar streams, cargar estado)
  repo.initialize();
  
  return repo;
});

final dailyStepsProvider = StreamProvider<int>((ref) {
  final repo = ref.watch(activityRepositoryProvider);
  return repo.dailySteps;
});

// Provider para obtener historial (días configurable)
final activityHistoryProvider = FutureProvider.family<List<DailyStepRecord>, int>((ref, days) async {
  final repo = ref.watch(activityRepositoryProvider);
  // Pequeño hack: forzamos refresco si los pasos de hoy cambian (para ver la barra de hoy crecer)
  ref.watch(dailyStepsProvider); 
  return repo.getHistory(days: days);
});

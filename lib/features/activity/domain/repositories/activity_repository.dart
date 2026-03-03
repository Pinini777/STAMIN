import 'package:stamin/features/activity/domain/entities/daily_step_record.dart';

abstract class ActivityRepository {
  Stream<int> get dailySteps;
  int get currentDailySteps;
  Future<void> initialize();
  Future<List<DailyStepRecord>> getHistory({int days = 7});
}

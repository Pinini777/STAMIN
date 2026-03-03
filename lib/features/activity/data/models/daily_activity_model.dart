import 'package:objectbox/objectbox.dart';
import 'package:stamin/features/activity/domain/entities/daily_step_record.dart';

/// Modelo de base de datos para DailyActivity.
@Entity()
class DailyActivityModel {
  @Id()
  int id;

  @Index()
  DateTime date;

  int steps;

  DailyActivityModel({
    this.id = 0,
    required this.date,
    this.steps = 0,
  });

  factory DailyActivityModel.fromDomain(DailyStepRecord record) {
    return DailyActivityModel(
      date: record.date,
      steps: record.steps,
    );
  }

  DailyStepRecord toDomain() {
    return DailyStepRecord(
      date: date,
      steps: steps,
    );
  }
}

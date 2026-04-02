import 'package:isar/isar.dart';

part 'goal_model.g.dart';

@Collection()
class GoalModel {
  Id id = Isar.autoIncrement;

  late String title;

  late double targetAmount;

  late double currentAmount;

  late DateTime startDate;

  late DateTime? endDate;

  late String icon;

  late int colorValue;

  double get progress => (currentAmount / targetAmount).clamp(0.0, 1.0);
}

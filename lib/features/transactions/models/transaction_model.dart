import 'package:isar/isar.dart';

part 'transaction_model.g.dart';

@Collection()
class TransactionModel {
  Id id = Isar.autoIncrement;

  late double amount;

  @Index()
  late String type; // 'income' or 'expense'

  @Index()
  late String categoryName;

  @Index()
  late DateTime date;

  String? notes;

  String? categoryIcon;
  
  int? categoryColorValue;
}

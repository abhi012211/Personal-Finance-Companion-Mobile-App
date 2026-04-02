import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../../features/goals/models/goal_model.dart';
import '../../features/settings/models/settings_model.dart';

class IsarService {
  late Future<Isar> db;

  IsarService() {
    db = openIsar();
  }

  Future<Isar> openIsar() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      return await Isar.open(
        [TransactionModelSchema, GoalModelSchema, SettingsModelSchema],
        directory: dir.path,
        inspector: true,
      );
    }
    return Isar.getInstance()!;
  }

  // --- Transaction CRUD ---
  Future<void> saveTransaction(TransactionModel transaction) async {
    final isar = await db;
    isar.writeTxnSync(() => isar.transactionModels.putSync(transaction));
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final isar = await db;
    return await isar.transactionModels.where().sortByDateDesc().findAll();
  }

  Future<void> deleteTransaction(Id id) async {
    final isar = await db;
    await isar.writeTxn(() => isar.transactionModels.delete(id));
  }

  // --- Goals CRUD ---
  Future<void> saveGoal(GoalModel goal) async {
    final isar = await db;
    isar.writeTxnSync(() => isar.goalModels.putSync(goal));
  }

  Future<List<GoalModel>> getAllGoals() async {
    final isar = await db;
    return await isar.goalModels.where().findAll();
  }

  // --- Settings CRUD ---
  Future<void> saveSettings(SettingsModel settings) async {
    final isar = await db;
    await isar.writeTxn(() => isar.settingsModels.put(settings));
  }

  Future<SettingsModel> getSettings() async {
    final isar = await db;
    final settings = await isar.settingsModels.get(1);
    return settings ?? SettingsModel();
  }

  Stream<List<TransactionModel>> listenToTransactions() async* {
    final isar = await db;
    yield* isar.transactionModels.where().sortByDateDesc().watch(fireImmediately: true);
  }
}

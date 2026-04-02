import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../core/providers/database_provider.dart';
import '../models/settings_model.dart';

class SettingsNotifier extends StateNotifier<SettingsModel> {
  final Ref ref;

  SettingsNotifier(this.ref) : super(SettingsModel()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final isarService = ref.read(isarServiceProvider);
      final settings = await isarService.getSettings();
      state = settings;
    } catch (e) {
      // Keep default state if load fails
    }
  }

  Future<void> updateName(String name) async {
    final updated = state.copyWith(userName: name);
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> updateCurrency(String symbol) async {
    final updated = state.copyWith(currencySymbol: symbol);
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> toggleBiometric(bool value) async {
    final updated = state.copyWith(isBiometricEnabled: value);
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> toggleTheme() async {
    final updated = state.copyWith(isDarkMode: !state.isDarkMode);
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> updateMonthlyTarget(double target) async {
    final updated = state.copyWith(monthlyTarget: target);
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> updateTotals(double amount, String type) async {
    final isIncome = type == 'income';
    final updated = state.copyWith(
      totalIncome: isIncome ? state.totalIncome + amount : state.totalIncome,
      totalExpenses: !isIncome ? state.totalExpenses + amount : state.totalExpenses,
      totalBalance: isIncome ? state.totalBalance + amount : state.totalBalance - amount,
    );
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> adjustTotals({
    required double oldAmount,
    required String oldType,
    required double newAmount,
    required String newType,
  }) async {
    // 1. Revert old impact
    final wasIncome = oldType == 'income';
    double tempIncome = wasIncome ? state.totalIncome - oldAmount : state.totalIncome;
    double tempExpenses = !wasIncome ? state.totalExpenses - oldAmount : state.totalExpenses;
    double tempBalance = wasIncome ? state.totalBalance - oldAmount : state.totalBalance + oldAmount;

    // 2. Apply new impact
    final isIncome = newType == 'income';
    final updated = state.copyWith(
      totalIncome: isIncome ? tempIncome + newAmount : tempIncome,
      totalExpenses: !isIncome ? tempExpenses + newAmount : tempExpenses,
      totalBalance: isIncome ? tempBalance + newAmount : tempBalance - newAmount,
    );
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> seedTotals(List<dynamic> transactions) async {
    if (state.isInitialSeedDone) return;
    
    double income = 0;
    double expenses = 0;
    for (var tx in transactions) {
      if (tx.type == 'income') income += tx.amount;
      else expenses += tx.amount;
    }
    
    final updated = state.copyWith(
      totalIncome: income,
      totalExpenses: expenses,
      totalBalance: income - expenses,
      isInitialSeedDone: true,
    );
    state = updated;
    await _saveToDb(updated);
  }

  Future<void> _saveToDb(SettingsModel updated) async {
    try {
      final isarService = ref.read(isarServiceProvider);
      // Ensure the ID is always 1 for the single settings record
      updated.id = 1; 
      await isarService.saveSettings(updated);
    } catch (e) {
      // Log or handle persistence error
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsModel>((ref) {
  return SettingsNotifier(ref);
});

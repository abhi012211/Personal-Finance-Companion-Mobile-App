import 'package:isar/isar.dart';

part 'settings_model.g.dart';

@Collection()
class SettingsModel {
  Id id = 1;

  late String userName;
  late String currencySymbol;
  late bool isBiometricEnabled;
  late bool isDarkMode;
  late double monthlyTarget;
  
  // Persistent accounting fields
  late double totalBalance;
  late double totalIncome;
  late double totalExpenses;
  late bool isInitialSeedDone;

  SettingsModel({
    this.id = 1,
    this.userName = 'Zen User',
    this.currencySymbol = '\$',
    this.isBiometricEnabled = false,
    this.isDarkMode = true,
    this.monthlyTarget = 2000.0,
    this.totalBalance = 0.0,
    this.totalIncome = 0.0,
    this.totalExpenses = 0.0,
    this.isInitialSeedDone = false,
  });

  SettingsModel copyWith({
    String? userName,
    String? currencySymbol,
    bool? isBiometricEnabled,
    bool? isDarkMode,
    double? monthlyTarget,
    double? totalBalance,
    double? totalIncome,
    double? totalExpenses,
    bool? isInitialSeedDone,
  }) {
    return SettingsModel(
      id: id,
      userName: userName ?? this.userName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      totalBalance: totalBalance ?? this.totalBalance,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      isInitialSeedDone: isInitialSeedDone ?? this.isInitialSeedDone,
    );
  }
}

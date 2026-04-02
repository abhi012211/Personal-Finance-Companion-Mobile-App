import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/database_provider.dart';
import '../../settings/providers/settings_provider.dart';

class Summary {
  final double balance;
  final double totalIncome;
  final double totalExpenses;
  final List<double> last7DaysExpenses;

  Summary({
    required this.balance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.last7DaysExpenses,
  });
}

final summaryProvider = Provider<Summary>((ref) {
  final transactionsAsync = ref.watch(transactionsStreamProvider);
  final settings = ref.watch(settingsProvider);

  return transactionsAsync.when(
    data: (transactions) {
      // 1. Initial Seeding if needed (Calculates sums of legacy data once)
      if (!settings.isInitialSeedDone && transactions.isNotEmpty) {
        Future.microtask(() => ref.read(settingsProvider.notifier).seedTotals(transactions));
      }

      // 2. Trend Calculation (Last 7 days - remains based on history)
      final Map<String, double> dailyMap = {};
      final now = DateTime.now();
      for (int i = 0; i < 7; i++) {
        final date = now.subtract(Duration(days: i));
        dailyMap[DateFormat('yyyy-MM-dd').format(date)] = 0;
      }

      for (var tx in transactions) {
        if (tx.type == 'expense') {
          final dateStr = DateFormat('yyyy-MM-dd').format(tx.date);
          if (dailyMap.containsKey(dateStr)) {
            dailyMap[dateStr] = (dailyMap[dateStr] ?? 0) + tx.amount;
          }
        }
      }

      final List<double> historicalExpenses = [];
      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        historicalExpenses.add(dailyMap[DateFormat('yyyy-MM-dd').format(date)] ?? 0);
      }

      // 3. Persistent Totals (Source of Truth for Balance/Income/Expenses)
      return Summary(
        balance: settings.totalBalance,
        totalIncome: settings.totalIncome,
        totalExpenses: settings.totalExpenses,
        last7DaysExpenses: historicalExpenses,
      );
    },
    loading: () => Summary(
      balance: settings.totalBalance,
      totalIncome: settings.totalIncome,
      totalExpenses: settings.totalExpenses,
      last7DaysExpenses: List.generate(7, (_) => 0.0),
    ),
    error: (_, __) => Summary(
      balance: settings.totalBalance,
      totalIncome: settings.totalIncome,
      totalExpenses: settings.totalExpenses,
      last7DaysExpenses: List.generate(7, (_) => 0.0),
    ),
  );
});

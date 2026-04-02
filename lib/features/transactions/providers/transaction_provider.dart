import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/transaction_model.dart';
import '../../../core/providers/database_provider.dart';
import '../../settings/providers/settings_provider.dart';

class TransactionNotifier extends AutoDisposeAsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final isarService = ref.watch(isarServiceProvider);
    return isarService.getAllTransactions();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final isarService = ref.read(isarServiceProvider);
    
    // 1. Persist record
    await isarService.saveTransaction(transaction);
    
    // 2. Update persistent totals in settings
    await ref.read(settingsProvider.notifier).updateTotals(transaction.amount, transaction.type);
    
    state = AsyncValue.data(await isarService.getAllTransactions());
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final isarService = ref.read(isarServiceProvider);
    
    // 1. Get original to calculate adjustment
    final original = (await isarService.getAllTransactions()).firstWhere((t) => t.id == transaction.id);
    
    // 2. Update totals based on the delta
    await ref.read(settingsProvider.notifier).adjustTotals(
      oldAmount: original.amount,
      oldType: original.type,
      newAmount: transaction.amount,
      newType: transaction.type,
    );
    
    // 3. Persist updated record
    await isarService.saveTransaction(transaction);
    
    state = AsyncValue.data(await isarService.getAllTransactions());
  }

  Future<void> deleteTransaction(int id) async {
    final isarService = ref.read(isarServiceProvider);
    
    // IMPORTANT: Deletion does NOT affect persistent totals per user request
    await isarService.deleteTransaction(id);
    
    state = AsyncValue.data(await isarService.getAllTransactions());
  }
}

final transactionNotifierProvider = AsyncNotifierProvider.autoDispose<TransactionNotifier, List<TransactionModel>>(() {
  return TransactionNotifier();
});

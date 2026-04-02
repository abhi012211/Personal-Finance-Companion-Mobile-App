import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../database/isar_service.dart';

final isarServiceProvider = Provider<IsarService>((ref) {
  return IsarService();
});

final transactionsStreamProvider = StreamProvider((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return isarService.listenToTransactions();
});

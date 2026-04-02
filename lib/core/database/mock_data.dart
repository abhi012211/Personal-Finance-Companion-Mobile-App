import 'package:flutter/material.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../../core/database/isar_service.dart';
import '../../core/theme/app_colors.dart';

class MockDataService {
  static Future<void> seed(IsarService isarService) async {
    final transactions = await isarService.getAllTransactions();
    if (transactions.isNotEmpty) return;

    final now = DateTime.now();

    final mockTransactions = [
      TransactionModel()
        ..amount = 4500.0
        ..type = 'income'
        ..categoryName = 'Salary'
        ..date = now.subtract(const Duration(days: 2))
        ..notes = 'Monthly income'
        ..categoryIcon = 'wallet'
        ..categoryColorValue = AppColors.primary.value,
      TransactionModel()
        ..amount = 120.0
        ..type = 'expense'
        ..categoryName = 'Groceries'
        ..date = now.subtract(const Duration(hours: 5))
        ..notes = 'Weekly groceries'
        ..categoryIcon = 'shopping_cart'
        ..categoryColorValue = Colors.orange.value,
      TransactionModel()
        ..amount = 45.0
        ..type = 'expense'
        ..categoryName = 'Transport'
        ..date = now.subtract(const Duration(days: 1))
        ..notes = 'Uber ride'
        ..categoryIcon = 'car'
        ..categoryColorValue = Colors.blue.value,
      TransactionModel()
        ..amount = 850.0
        ..type = 'expense'
        ..categoryName = 'Rent'
        ..date = now.subtract(const Duration(days: 10))
        ..notes = 'Monthly rent'
        ..categoryIcon = 'home'
        ..categoryColorValue = Colors.red.value,
      TransactionModel()
        ..amount = 200.0
        ..type = 'income'
        ..categoryName = 'Freelance'
        ..date = now.subtract(const Duration(days: 3))
        ..notes = 'Project bonus'
        ..categoryIcon = 'briefcase'
        ..categoryColorValue = AppColors.primaryLight.value,
    ];

    for (var tx in mockTransactions) {
      await isarService.saveTransaction(tx);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../settings/providers/settings_provider.dart';
import '../../dashboard/providers/summary_provider.dart';
import '../../../core/providers/database_provider.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final summary = ref.watch(summaryProvider);
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final symbol = settings.currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rewards & Goals', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          int currentStreak = _calculateStreak(transactions);
          double expenseRatio = summary.totalIncome > 0 ? (summary.totalExpenses / summary.totalIncome) : 0;
          
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildInteractiveStreakCard(context, currentStreak),
              const SizedBox(height: 24),
              
              if (expenseRatio > 0.8)
                _buildSmartAlert(context, 'Spending Alert!', 'You have used ${(expenseRatio * 100).toInt()}% of your monthly income.', symbol),
              
              const SizedBox(height: 16),
              _buildProductGoalCard(
                context,
                ref,
                'Savings Target',
                'Your personalized monthly goal',
                summary.totalIncome - summary.totalExpenses > 0 ? summary.totalIncome - summary.totalExpenses : 0,
                settings.monthlyTarget, 
                LucideIcons.landmark,
                AppColors.primary,
                symbol,
              ),
              const SizedBox(height: 24),
              Text('Active Challenges', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              _buildChallengeCard(
                context, 
                'No Spend Challenge', 
                'Days without expenses this week', 
                _calculateNoSpendDays(transactions) / 7.0, 
                LucideIcons.flame, 
                Colors.orange
              ),
              const SizedBox(height: 12),
              _buildChallengeCard(
                context, 
                'Budget Warrior', 
                'Shopping stay under ${symbol}500', 
                _calculateCategoryProgress(transactions, 'Shopping', 500), 
                LucideIcons.shieldCheck, 
                Colors.blue
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  int _calculateStreak(List transactions) {
    if (transactions.isEmpty) return 0;
    final expenses = transactions.where((t) => t.type == 'expense').toList();
    if (expenses.isEmpty) return DateTime.now().day;
    final lastExpenseDate = expenses.map((e) => e.date).reduce((a, b) => a.isAfter(b) ? a : b);
    return DateTime.now().difference(lastExpenseDate).inDays;
  }

  int _calculateNoSpendDays(List transactions) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final expenseDays = transactions
        .where((t) => t.type == 'expense' && t.date.isAfter(weekStart))
        .map((t) => DateFormat('yyyy-MM-dd').format(t.date))
        .toSet();
    return 7 - expenseDays.length;
  }

  double _calculateCategoryProgress(List transactions, String category, double limit) {
    final total = transactions
        .where((t) => t.categoryName == category && t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
    return (1 - (total / limit)).clamp(0.0, 1.0);
  }

  Widget _buildInteractiveStreakCard(BuildContext context, int streak) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      color: AppColors.accent1,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Financial Discipline', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('$streak Days', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      const Icon(LucideIcons.flame, color: Colors.orange, size: 32),
                    ],
                  ),
                ],
              ),
              const Icon(LucideIcons.trophy, color: Colors.white24, size: 64),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: (streak / 30).clamp(0.0, 1.0),
            backgroundColor: Colors.white10,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerRight,
            child: Text('Next Milestone: 30 Days', style: TextStyle(color: Colors.white60, fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartAlert(BuildContext context, String title, String msg, String symbol) {
    return AppCard(
      color: AppColors.error.withOpacity(0.1),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(LucideIcons.alertTriangle, color: AppColors.error),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.error)),
                Text(msg, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.error.withOpacity(0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGoalCard(BuildContext context, WidgetRef ref, String title, String subtitle, double current, double target, IconData icon, Color color, String symbol) {
     final progress = (current / target).clamp(0.0, 1.0);
     return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(LucideIcons.edit3, size: 18, color: AppColors.primary),
                onPressed: () => _showTargetEditor(context, ref, target),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text('$symbol ${current.toInt()}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
               Text('Target: $symbol ${target.toInt()}', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder(
            duration: const Duration(seconds: 1),
            tween: Tween<double>(begin: 0, end: progress),
            builder: (context, double value, child) {
              return LinearProgressIndicator(
                value: value,
                backgroundColor: AppColors.surfaceLight,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showTargetEditor(BuildContext context, WidgetRef ref, double current) {
    final controller = TextEditingController(text: current.toInt().toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Monthly savings target'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Target Amount', prefixIcon: Icon(LucideIcons.target)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? current;
              ref.read(settingsProvider.notifier).updateMonthlyTarget(val);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(BuildContext context, String title, String subtitle, double progress, IconData icon, Color color) {
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 16),
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: AppColors.surfaceLight,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }
}

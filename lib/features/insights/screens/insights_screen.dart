import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/providers/database_provider.dart';
import '../../settings/providers/settings_provider.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          final totalExpenses = transactions.where((tx) => tx.type == 'expense').fold(0.0, (sum, tx) => sum + tx.amount);
          final categoryData = _processCategoryData(transactions);
          
          if (totalExpenses == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.pieChart, size: 64, color: AppColors.textTertiary.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  Text('Add expenses to see insights', style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSpendingChart(context, categoryData, totalExpenses),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Category Breakdown', style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      'Total: ${settings.currencySymbol} ${totalExpenses.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildCategoryList(context, categoryData, totalExpenses, settings.currencySymbol),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Map<String, double> _processCategoryData(transactions) {
    final Map<String, double> data = {};
    for (var tx in transactions) {
      if (tx.type == 'expense') {
        data[tx.categoryName] = (data[tx.categoryName] ?? 0) + tx.amount;
      }
    }
    return data;
  }

  Widget _buildSpendingChart(BuildContext context, Map<String, double> data, double total) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 60,
                sections: data.entries.map((e) {
                  final index = data.keys.toList().indexOf(e.key);
                  final percentage = (e.value / total) * 100;
                  return PieChartSectionData(
                    color: _getColor(index),
                    value: e.value,
                    title: percentage > 10 ? '${percentage.toStringAsFixed(0)}%' : '',
                    radius: 25,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: data.keys.map((cat) {
              final index = data.keys.toList().indexOf(cat);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: _getColor(index), shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(cat, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, Map<String, double> data, double total, String symbol) {
    final sortedEntries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    
    return Column(
      children: sortedEntries.asMap().entries.map((entry) {
        final index = entry.key;
        final e = entry.value;
        final percentage = (e.value / total) * 100;
        
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 400 + (index * 100)),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, double value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                   Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getColor(index).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(LucideIcons.shoppingBag, size: 16, color: _getColor(index)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.key, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Stack(
                          children: [
                            Container(height: 4, width: double.infinity, decoration: BoxDecoration(color: AppColors.textTertiary.withOpacity(0.1), borderRadius: BorderRadius.circular(2))),
                            FractionallySizedBox(
                              widthFactor: e.value / total,
                              child: Container(height: 4, decoration: BoxDecoration(color: _getColor(index), borderRadius: BorderRadius.circular(2))),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('$symbol ${e.value.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${percentage.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 10, color: AppColors.textTertiary)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getColor(int index) {
    final colors = [AppColors.primary, AppColors.accent1, AppColors.accent2, Colors.orange, Colors.blue, Colors.red, Colors.purple, Colors.teal];
    return colors[index % colors.length];
  }
}

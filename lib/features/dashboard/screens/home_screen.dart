import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/database/mock_data.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/summary_provider.dart';
import '../providers/navigation_provider.dart';
import '../../transactions/widgets/add_transaction_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(summaryProvider);
    final settings = ref.watch(settingsProvider);
    final currencyFormat = NumberFormat.simpleCurrency(name: settings.currencySymbol);

    // Seed mock data if empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MockDataService.seed(ref.read(isarServiceProvider));
    });

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransaction(context),
        backgroundColor: AppColors.primary,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.accent1],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(LucideIcons.plus, color: Colors.white, size: 28),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, settings.userName),
              const SizedBox(height: 24),
              _buildSummaryCard(context, summary, currencyFormat, settings.currencySymbol),
              const SizedBox(height: 24),
              Text(
                'Spending Trend',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildSpendingChart(context, summary),
              _buildSectionHeader(
                context, 
                'Recent Transactions', 
                () => ref.read(navigationIndexProvider.notifier).state = 1,
              ),
              const SizedBox(height: 16),
              _buildRecentTransactions(context, ref, settings.currencySymbol),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTransaction(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTransactionSheet(),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              name,
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ],
        ),
        CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
          child: Icon(LucideIcons.user, color: Theme.of(context).colorScheme.onSurface),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, Summary summary, NumberFormat format, String symbol) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Balance',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Icon(LucideIcons.wallet, color: Colors.white30),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$symbol ${summary.balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  context,
                  'Income',
                  '$symbol ${summary.totalIncome.toStringAsFixed(2)}',
                  LucideIcons.arrowUpRight,
                  Colors.white24,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white10),
              Expanded(
                child: _buildMetric(
                  context,
                  'Expenses',
                  '$symbol ${summary.totalExpenses.toStringAsFixed(2)}',
                  LucideIcons.arrowDownLeft,
                  Colors.white24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(BuildContext context, String label, String value, IconData icon, Color iconBg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white70),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSpendingChart(BuildContext context, Summary summary) {
    final expenses = summary.last7DaysExpenses;
    double maxExp = expenses.fold(0.0, (m, e) => e > m ? e : m);
    if (maxExp == 0) maxExp = 100; // Default ceiling

    final spots = List.generate(expenses.length, (i) => FlSpot(i.toDouble(), expenses[i]));

    return SizedBox(
      height: 200,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: 6,
            minY: 0,
            maxY: maxExp * 1.2,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: AppColors.primary,
                barWidth: 4,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.primary.withOpacity(0.1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(
          onPressed: onSeeAll,
          child: const Text('See All', style: TextStyle(color: AppColors.primary)),
        ),
      ],
    );
  }

  Widget _buildRecentTransactions(BuildContext context, WidgetRef ref, String symbol) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return transactionsAsync.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return const Center(child: Text('No transactions yet'));
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: transactions.length > 5 ? 5 : transactions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final tx = transactions[index];
            
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 400 + (index * 80)),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (tx.categoryColorValue != null 
                            ? Color(tx.categoryColorValue!) 
                            : (isDark ? AppColors.surfaceLight : AppColors.lightSurfaceSecondary)).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        tx.type == 'income' ? LucideIcons.trendingUp : LucideIcons.shoppingBag,
                        color: tx.categoryColorValue != null ? Color(tx.categoryColorValue!) : Theme.of(context).colorScheme.onSurface,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tx.categoryName, style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            DateFormat('MMM dd, yyyy').format(tx.date),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${tx.type == 'income' ? '+' : '-'}$symbol ${tx.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: tx.type == 'income' ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

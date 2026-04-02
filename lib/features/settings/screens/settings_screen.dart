import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/services/export_service.dart';
import '../providers/settings_provider.dart';
import '../models/settings_model.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildProfileCard(context, settings, ref),
          const SizedBox(height: 24),
          _buildCategoryHeader(context, 'Preferences'),
          _buildSettingTile(
            context,
            'Currency Symbol',
            settings.currencySymbol,
            LucideIcons.banknote,
            () => _showCurrencyPicker(context, ref),
          ),
          _buildSwitchTile(
            context,
            'Biometric Lock',
            'Secure your data with FaceID',
            settings.isBiometricEnabled,
            LucideIcons.fingerprint,
            (val) => ref.read(settingsProvider.notifier).toggleBiometric(val),
          ),
          _buildSwitchTile(
            context,
            'Dark Mode',
            'Sleek, eye-friendly theme',
            settings.isDarkMode,
            LucideIcons.moon,
            (val) => ref.read(settingsProvider.notifier).toggleTheme(),
          ),
          const SizedBox(height: 24),
          _buildCategoryHeader(context, 'Data Management'),
          _buildSettingTile(
            context,
            'Export Data',
            'Download as CSV',
            LucideIcons.download,
            () => _simulateExport(context, ref),
          ),
          _buildSettingTile(
            context,
            'Clear All Data',
            'Reset app to original state',
            LucideIcons.trash2,
            () => _confirmDelete(context),
            isDestructive: true,
          ),
          const SizedBox(height: 40),
          Center(
            child: Text(
              'ZenPocket v1.1.0',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, SettingsModel settings, WidgetRef ref) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary,
            child: Icon(LucideIcons.user, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(settings.userName, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.edit3, size: 20, color: AppColors.primary),
            onPressed: () => _showNameEditor(context, ref, settings.userName),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, String title, String subtitle, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: isDestructive ? AppColors.error : AppColors.primary, size: 20),
          title: Text(
            title, 
            style: theme.textTheme.titleMedium?.copyWith(
              color: isDestructive ? AppColors.error : theme.colorScheme.onSurface,
            ),
          ),
          subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
          trailing: Icon(LucideIcons.chevronRight, size: 16, color: theme.colorScheme.onSurface.withOpacity(0.3)),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(BuildContext context, String title, String subtitle, bool value, IconData icon, Function(bool) onChanged) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          secondary: Icon(icon, color: AppColors.primary, size: 20),
          title: Text(title, style: theme.textTheme.titleMedium),
          subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
          activeColor: AppColors.primary,
        ),
      ),
    );
  }

  // --- Helper Dialogs ---

  void _showNameEditor(BuildContext context, WidgetRef ref, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile Name'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'Full Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).updateName(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, WidgetRef ref) {
    final currentSymbol = ref.read(settingsProvider).currencySymbol;
    final Map<String, String> currencies = {
      '\$': 'USD - US Dollar', 
      '€': 'EUR - Euro', 
      '₹': 'INR - Indian Rupee', 
      '£': 'GBP - British Pound'
    };
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Currency', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...currencies.entries.map((e) {
              final isSelected = e.key == currentSymbol;
              return ListTile(
                contentPadding: const EdgeInsets.all(0),
                title: Text(
                  e.value, 
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isSelected ? AppColors.primary : null,
                    fontWeight: isSelected ? FontWeight.bold : null,
                  ),
                ),
                trailing: isSelected 
                  ? const Icon(LucideIcons.check, color: AppColors.primary, size: 20)
                  : Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textSecondary)),
                onTap: () {
                  ref.read(settingsProvider.notifier).updateCurrency(e.key);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  void _simulateExport(BuildContext context, WidgetRef ref) async {
    final exportService = ExportService(ref.read(isarServiceProvider));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preparing your transaction history...'))
    );

    try {
      await exportService.exportTransactionsToCsv();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.error)
      );
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This action is permanent and cannot be undone. All your transactions and goals will be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Clear Everything', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

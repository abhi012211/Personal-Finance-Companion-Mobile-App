import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../database/isar_service.dart';

class ExportService {
  final IsarService _isarService;

  ExportService(this._isarService);

  Future<void> exportTransactionsToCsv() async {
    final transactions = await _isarService.getAllTransactions();
    
    if (transactions.isEmpty) return;

    List<List<dynamic>> rows = [];
    
    // Add Header
    rows.add([
      'Date',
      'Category',
      'Type',
      'Amount',
      'Notes'
    ]);

    // Add Data
    for (var tx in transactions) {
      rows.add([
        DateFormat('yyyy-MM-dd HH:mm').format(tx.date),
        tx.categoryName,
        tx.type,
        tx.amount,
        tx.notes ?? ''
      ]);
    }

    String csvData = ListToCsvConverter().convert(rows);
    
    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/zenpocket_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    
    await file.writeAsString(csvData);
    
    await Share.shareXFiles(
      [XFile(path)],
      subject: 'ZenPocket Transaction Export',
      text: 'Here is your exported transaction history from ZenPocket.',
    );
  }
}

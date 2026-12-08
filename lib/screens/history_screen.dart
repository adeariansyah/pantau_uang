import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/ledger_provider.dart';
import '../utils/formatters.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filterType = 'all';

  Future<void> _confirmDelete(
    BuildContext context,
    LedgerProvider provider,
    TransactionModel tx,
  ) async {
    final title = provider.getTransactionTitle(tx);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Transaksi?'),
          content: Text(
            'Riwayat "$title" sebesar '
            '${AppFormatters.formatCurrency(tx.amount)} akan dihapus permanen '
            'dan saldo akun terkait akan dikembalikan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    provider.deleteTransaction(tx);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi dihapus & saldo dipulihkan'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final filteredTransactions = _filterType == 'all'
        ? provider.transactions
        : provider.transactions.where((tx) => tx.type == _filterType).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Column(
        children: [
          // 1. Ringkasan Total Saldo
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Saldo Aktif', style: textTheme.titleSmall),
                  Text(
                    AppFormatters.formatCurrency(provider.totalBalance),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Filter Tipe Transaksi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
            showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'all', label: Text('Semua')),
                ButtonSegment(value: 'expense', label: Text('Keluar')),
                ButtonSegment(value: 'income', label: Text('Masuk')),
                ButtonSegment(value: 'transfer', label: Text('Transfer')),
              ],
              selected: {_filterType},
              onSelectionChanged: (selection) {
                setState(() => _filterType = selection.first);
              },
            ),
          ),
          const SizedBox(height: 8),

          // 3. Daftar Riwayat Transaksi
          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Belum ada catatan transaksi.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: filteredTransactions.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final tx = filteredTransactions[index];
                      final isExpense = tx.type == 'expense';
                      final isIncome = tx.type == 'income';

                      final amountPrefix = isExpense
                          ? '- '
                          : isIncome
                          ? '+ '
                          : '';
                      final amountColor = isExpense
                          ? colorScheme.error
                          : isIncome
                          ? Colors.green.shade700
                          : colorScheme.onSurface;

                      return ListTile(
                        title: Text(
                          provider.getTransactionTitle(tx),
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          '${provider.getTransactionSubtitle(tx)}\n'
                          '${AppFormatters.formatInputDate(tx.date)}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$amountPrefix${AppFormatters.formatCurrency(tx.amount)}',
                              style: textTheme.titleSmall?.copyWith(
                                color: amountColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  _confirmDelete(context, provider, tx),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

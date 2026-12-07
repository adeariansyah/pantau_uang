import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/ledger_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/dashed_divider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filterType = 'all'; // 'all', 'expense', 'income', atau 'transfer'

  Future<void> _confirmDelete(BuildContext context, TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final textTheme = Theme.of(dialogContext).textTheme;

        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: AppColors.primary, width: 1.5),
          ),
          title: Text('HAPUS TRANSAKSI?', style: textTheme.headlineSmall),
          content: Text(
            'Riwayat "${tx.displayTitle}" sebesar '
            '${AppFormatters.formatCurrency(tx.amount)} akan dihapus permanen '
            'dan saldo akun terkait akan dikembalikan.',
            style: textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'BATAL',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.expense,
                foregroundColor: AppColors.onPrimary,
              ),
              child: const Text('HAPUS'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<LedgerProvider>().deleteTransaction(tx);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi dihapus & saldo dipulihkan'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();
    final textTheme = Theme.of(context).textTheme;

    final filteredTransactions = _filterType == 'all'
        ? provider.transactions
        : provider.transactions.where((tx) => tx.type == _filterType).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('RIWAYAT TRANSAKSI', style: textTheme.headlineSmall),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.primary),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 1. Kotak Ringkasan Total Saldo
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainer,
                    border: Border(
                      bottom: BorderSide(color: AppColors.primary, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TOTAL SALDO AKTIF', style: textTheme.labelSmall),
                      Text(
                        AppFormatters.formatCurrency(provider.totalBalance),
                        style: textTheme.headlineSmall?.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),

                // 2. Bar Filter Tipe Transaksi
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: _buildFilterBar(textTheme),
                ),

                // 3. Daftar Riwayat Transaksi
                Expanded(
                  child: filteredTransactions.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Belum ada catatan transaksi.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          itemCount: filteredTransactions.length,
                          separatorBuilder: (_, _) => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: DashedDivider(),
                          ),
                          itemBuilder: (context, index) {
                            final tx = filteredTransactions[index];
                            return _buildTransactionItem(
                              context,
                              tx,
                              textTheme,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterBar(TextTheme textTheme) {
    const filters = [
      ('all', 'SEMUA'),
      ('expense', 'KELUAR'),
      ('income', 'MASUK'),
      ('transfer', 'TRANSFER'),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        children: List.generate(filters.length, (index) {
          final (value, label) = filters[index];
          final isSelected = _filterType == value;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filterType = value),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.background,
                  border: index < filters.length - 1
                      ? const Border(
                          right: BorderSide(color: AppColors.primary, width: 1),
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    color: isSelected
                        ? AppColors.onPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context,
    TransactionModel tx,
    TextTheme textTheme,
  ) {
    final isExpense = tx.type == 'expense';
    final isIncome = tx.type == 'income';

    final amountPrefix = isExpense
        ? '- '
        : isIncome
        ? '+ '
        : '';

    final amountColor = isExpense
        ? AppColors.expense
        : isIncome
        ? AppColors.income
        : AppColors.textPrimary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kolom Kiri: Judul, Subjudul, dan Tanggal
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx.displayTitle,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tx.displaySubtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppFormatters.formatInputDate(tx.date),
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Kolom Kanan: Nominal + Tombol Hapus
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$amountPrefix${AppFormatters.formatCurrency(tx.amount)}',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => _confirmDelete(context, tx),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

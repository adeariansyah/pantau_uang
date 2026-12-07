import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/ledger_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _selectedType = 'expense'; // 'expense', 'income', atau 'transfer'
  int? _selectedAccountId;
  int? _targetAccountId;
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(String newType) {
    if (_selectedType == newType) return;
    setState(() {
      _selectedType = newType;
      _selectedCategoryId = null;
      _targetAccountId = null;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              surface: AppColors.background,
              onSurface: AppColors.textPrimary,
            ),
            datePickerTheme: const DatePickerThemeData(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) return;

    setState(() => _isSaving = true);

    try {
      final noteText = _noteController.text.trim();
      final tx = TransactionModel(
        amount: amount,
        type: _selectedType,
        accountId: _selectedAccountId!,
        targetAccountId: _selectedType == 'transfer' ? _targetAccountId : null,
        categoryId: _selectedType == 'transfer' ? null : _selectedCategoryId,
        date: _selectedDate,
        note: noteText.isEmpty ? null : noteText,
      );

      await context.read<LedgerProvider>().addTransaction(tx);

      if (!mounted) return;

      // Reset isian setelah tersimpan
      _amountController.clear();
      _noteController.clear();
      setState(() {
        _selectedCategoryId = null;
        _targetAccountId = null;
        _selectedDate = DateTime.now();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi berhasil dicatat'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();
    final textTheme = Theme.of(context).textTheme;

    final accounts = provider.accounts;
    final categories = _selectedType == 'income'
        ? provider.incomeCategories
        : provider.expenseCategories;

    // memastikan akun terpilih masih valid di daftar akun aktif
    final validAccountId = accounts.any((a) => a.id == _selectedAccountId)
        ? _selectedAccountId
        : null;
    if (validAccountId != _selectedAccountId) {
      _selectedAccountId = validAccountId;
    }

    // Daftar akun tujuan transfer (mengecualikan akun sumber)
    final targetAccounts = accounts
        .where((a) => a.id != _selectedAccountId)
        .toList();
    final validTargetId = targetAccounts.any((a) => a.id == _targetAccountId)
        ? _targetAccountId
        : null;
    if (validTargetId != _targetAccountId) {
      _targetAccountId = validTargetId;
    }

    // memastikan kategori terpilih sesuai dengan tipe aktif
    final validCategoryId = categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : null;
    if (validCategoryId != _selectedCategoryId) {
      _selectedCategoryId = validCategoryId;
    }

    final isTransferBlocked =
        _selectedType == 'transfer' && accounts.length < 2;

    return Scaffold(
      appBar: AppBar(
        title: Text('TAMBAH TRANSAKSI', style: textTheme.headlineSmall),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.primary),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Pemilih Tipe Transaksi
                    _buildTypeSelector(textTheme),
                    const SizedBox(height: 24),

                    // 2. Input Nominal
                    Text('NOMINAL (RP)', style: textTheme.labelSmall),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: textTheme.headlineSmall?.copyWith(fontSize: 22),
                      decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        hintText: '0',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nominal wajib diisi';
                        }
                        final parsed = double.tryParse(value.trim()) ?? 0;
                        if (parsed <= 0) {
                          return 'Nominal harus lebih dari 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // 3. Dropdown Akun Sumber
                    Text(
                      _selectedType == 'transfer' ? 'DARI AKUN' : 'AKUN',
                      style: textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<int>(
                      key: ValueKey('source_acc_$_selectedAccountId'),
                      initialValue: _selectedAccountId,
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceContainer,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                      ),
                      hint: Text(
                        accounts.isEmpty
                            ? 'Belum ada akun aktif'
                            : 'Pilih akun',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      items: accounts.map((acc) {
                        return DropdownMenuItem<int>(
                          value: acc.id,
                          child: Text(
                            '${acc.name} (${AppFormatters.formatCurrency(acc.balance)})',
                            style: textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: accounts.isEmpty
                          ? null
                          : (val) {
                              setState(() {
                                _selectedAccountId = val;
                                if (_targetAccountId == val) {
                                  _targetAccountId = null;
                                }
                              });
                            },
                      validator: (val) =>
                          val == null ? 'Pilih akun terlebih dahulu' : null,
                    ),
                    const SizedBox(height: 20),

                    // 4. Dropdown Kategori (Expense/Income) ATAU Akun Tujuan (Transfer)
                    if (_selectedType == 'transfer') ...[
                      Text('KE AKUN', style: textTheme.labelSmall),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<int>(
                        key: ValueKey(
                          'target_acc_${_selectedAccountId}_$_targetAccountId',
                        ),
                        initialValue: _targetAccountId,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceContainer,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primary,
                        ),
                        hint: Text(
                          isTransferBlocked
                              ? 'Minimal butuh 2 akun aktif'
                              : 'Pilih akun tujuan',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        items: targetAccounts.map((acc) {
                          return DropdownMenuItem<int>(
                            value: acc.id,
                            child: Text(
                              '${acc.name} (${AppFormatters.formatCurrency(acc.balance)})',
                              style: textTheme.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: isTransferBlocked
                            ? null
                            : (val) => setState(() => _targetAccountId = val),
                        validator: (val) {
                          if (_selectedType == 'transfer' && val == null) {
                            return 'Pilih akun tujuan transfer';
                          }
                          return null;
                        },
                      ),
                    ] else ...[
                      Text('KATEGORI', style: textTheme.labelSmall),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<int>(
                        key: ValueKey(
                          'cat_${_selectedType}_$_selectedCategoryId',
                        ),
                        initialValue: _selectedCategoryId,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceContainer,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primary,
                        ),
                        hint: Text(
                          categories.isEmpty
                              ? 'Belum ada kategori'
                              : 'Pilih kategori',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        items: categories.map((cat) {
                          return DropdownMenuItem<int>(
                            value: cat.id,
                            child: Text(
                              cat.name,
                              style: textTheme.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: categories.isEmpty
                            ? null
                            : (val) =>
                                  setState(() => _selectedCategoryId = val),
                        validator: (val) {
                          if (_selectedType != 'transfer' && val == null) {
                            return 'Pilih kategori transaksi';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 20),

                    // 5. Pemilih Tanggal
                    Text('TANGGAL', style: textTheme.labelSmall),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: _pickDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.primary,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppFormatters.formatInputDate(_selectedDate),
                              style: textTheme.bodyMedium,
                            ),
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 6. Input Catatan Opsional
                    Text('CATATAN (OPSIONAL)', style: textTheme.labelSmall),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _noteController,
                      style: textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: _selectedType == 'transfer'
                            ? 'Contoh: Topup E-Money'
                            : 'Contoh: Makan siang, Beli kuota',
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 7. Tombol Simpan
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (_isSaving || isTransferBlocked)
                            ? null
                            : _submitTransaction,
                        child: Text(
                          _isSaving ? 'MENYIMPAN...' : 'SIMPAN TRANSAKSI',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTypeSelector(TextTheme textTheme) {
    const types = [
      ('expense', 'PENGELUARAN'),
      ('income', 'PEMASUKAN'),
      ('transfer', 'TRANSFER'),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        children: List.generate(types.length, (index) {
          final (value, label) = types[index];
          final isSelected = _selectedType == value;

          return Expanded(
            child: GestureDetector(
              onTap: () => _onTypeChanged(value),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.surfaceContainer,
                  border: index < types.length - 1
                      ? const Border(
                          right: BorderSide(color: AppColors.primary, width: 1),
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.0,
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
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/ledger_provider.dart';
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

  String _selectedType = 'expense';
  int? _selectedAccountId;
  int? _targetAccountId;
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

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
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submitTransaction() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) return;

    final noteText = _noteController.text.trim();
    context.read<LedgerProvider>().addTransaction(
      amount: amount,
      type: _selectedType,
      accountId: _selectedAccountId!,
      targetAccountId: _selectedType == 'transfer' ? _targetAccountId : null,
      categoryId: _selectedType == 'transfer' ? null : _selectedCategoryId,
      date: _selectedDate,
      note: noteText.isEmpty ? null : noteText,
    );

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
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();
    final accounts = provider.accounts;
    final categories = _selectedType == 'income'
        ? provider.incomeCategories
        : provider.expenseCategories;

    // Pastikan pilihan akun & kategori masih valid
    if (!accounts.any((a) => a.id == _selectedAccountId)) {
      _selectedAccountId = null;
    }
    final targetAccounts = accounts
        .where((a) => a.id != _selectedAccountId)
        .toList();
    if (!targetAccounts.any((a) => a.id == _targetAccountId)) {
      _targetAccountId = null;
    }
    if (!categories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = null;
    }

    final isTransferBlocked =
        _selectedType == 'transfer' && accounts.length < 2;

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Pemilih Tipe Transaksi
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'expense', label: Text('Pengeluaran')),
                  ButtonSegment(value: 'income', label: Text('Pemasukan')),
                  ButtonSegment(value: 'transfer', label: Text('Transfer')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  _onTypeChanged(selection.first);
                },
              ),
              const SizedBox(height: 20),

              // 2. Input Nominal
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  prefixText: 'Rp ',
                  hintText: '0',
                  border: OutlineInputBorder(),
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
              const SizedBox(height: 16),

              // 3. Dropdown Akun Sumber
              DropdownButtonFormField<int>(
                key: ValueKey('source_acc_$_selectedAccountId'),
                initialValue: _selectedAccountId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: _selectedType == 'transfer' ? 'Dari Akun' : 'Akun',
                  border: const OutlineInputBorder(),
                ),
                hint: Text(
                  accounts.isEmpty ? 'Belum ada akun aktif' : 'Pilih akun',
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem<int>(
                    value: acc.id,
                    child: Text(
                      '${acc.name} (${AppFormatters.formatCurrency(acc.balance)})',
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
              const SizedBox(height: 16),

              // 4. Dropdown Kategori ATAU Akun Tujuan
              if (_selectedType == 'transfer')
                DropdownButtonFormField<int>(
                  key: ValueKey(
                    'target_acc_${_selectedAccountId}_$_targetAccountId',
                  ),
                  initialValue: _targetAccountId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Ke Akun',
                    border: OutlineInputBorder(),
                  ),
                  hint: Text(
                    isTransferBlocked
                        ? 'Minimal butuh 2 akun aktif'
                        : 'Pilih akun tujuan',
                  ),
                  items: targetAccounts.map((acc) {
                    return DropdownMenuItem<int>(
                      value: acc.id,
                      child: Text(
                        '${acc.name} (${AppFormatters.formatCurrency(acc.balance)})',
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
                )
              else
                DropdownButtonFormField<int>(
                  key: ValueKey('cat_${_selectedType}_$_selectedCategoryId'),
                  initialValue: _selectedCategoryId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  hint: Text(
                    categories.isEmpty
                        ? 'Belum ada kategori'
                        : 'Pilih kategori',
                  ),
                  items: categories.map((cat) {
                    return DropdownMenuItem<int>(
                      value: cat.id,
                      child: Text(cat.name, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: categories.isEmpty
                      ? null
                      : (val) => setState(() => _selectedCategoryId = val),
                  validator: (val) {
                    if (_selectedType != 'transfer' && val == null) {
                      return 'Pilih kategori transaksi';
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 16),

              // 5. Pemilih Tanggal
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(AppFormatters.formatInputDate(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),

              // 6. Input Catatan Opsional
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: _selectedType == 'transfer'
                      ? 'Contoh: Topup E-Money'
                      : 'Contoh: Makan siang, Beli kuota',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // 7. Tombol Simpan
              FilledButton(
                onPressed: isTransferBlocked ? null : _submitTransaction,
                child: const Text('Simpan Transaksi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

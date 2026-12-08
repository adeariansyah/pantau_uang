import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../providers/ledger_provider.dart';
import '../utils/formatters.dart';

class ManageScreen extends StatefulWidget {
  const ManageScreen({super.key});

  @override
  State<ManageScreen> createState() => _ManageScreenState();
}

class _ManageScreenState extends State<ManageScreen> {
  int _activeTab = 0; // 0 = Akun, 1 = Kategori

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _showAccountModal(
    BuildContext context, {
    AccountModel? existing,
  }) async {
    final savedMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AccountFormSheet(existing: existing),
    );

    if (savedMessage != null && context.mounted) {
      _showSnackBar(context, savedMessage);
    }
  }

  Future<void> _showCategoryModal(
    BuildContext context, {
    CategoryModel? existing,
  }) async {
    final savedMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CategoryFormSheet(existing: existing),
    );

    if (savedMessage != null && context.mounted) {
      _showSnackBar(context, savedMessage);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context, {
    required String title,
    required String itemLabel,
    required String itemName,
    required VoidCallback onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            '$itemLabel "$itemName" akan dihapus dari daftar aktif. '
            'Jika sudah pernah digunakan dalam transaksi, namanya tetap '
            'dipertahankan di halaman Riwayat dengan label (nonaktif).',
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
    onConfirm();
    _showSnackBar(context, '$itemLabel "$itemName" dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Data')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_activeTab == 0) {
            _showAccountModal(context);
          } else {
            _showCategoryModal(context);
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Akun')),
                  ButtonSegment(value: 1, label: Text('Kategori')),
                ],
                selected: {_activeTab},
                onSelectionChanged: (selection) {
                  setState(() => _activeTab = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: _activeTab == 0
                ? _buildAccountsList(context, provider)
                : _buildCategoriesList(context, provider),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountsList(BuildContext context, LedgerProvider provider) {
    final accounts = provider.accounts;
    if (accounts.isEmpty) {
      return const Center(
        child: Text('Belum ada akun. Tekan + untuk menambah.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: accounts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final acc = accounts[index];
        final isNegative = acc.balance < 0;

        return ListTile(
          title: Text(acc.name),
          subtitle: Text(acc.type),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppFormatters.formatCurrency(acc.balance),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isNegative
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showAccountModal(context, existing: acc),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(
                  context,
                  title: 'Hapus Akun?',
                  itemLabel: 'Akun',
                  itemName: acc.name,
                  onConfirm: () => provider.deleteAccount(acc.id),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoriesList(BuildContext context, LedgerProvider provider) {
    final categories = provider.categories;
    if (categories.isEmpty) {
      return const Center(
        child: Text('Belum ada kategori. Tekan + untuk menambah.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isIncome = cat.type == 'income';

        return ListTile(
          title: Text(
            cat.name,
            style: TextStyle(
              color: isIncome
                  ? Colors.green.shade700
                  : Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(isIncome ? 'Pemasukan' : 'Pengeluaran'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showCategoryModal(context, existing: cat),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(
                  context,
                  title: 'Hapus Kategori?',
                  itemLabel: 'Kategori',
                  itemName: cat.name,
                  onConfirm: () => provider.deleteCategory(cat.id),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AccountFormSheet extends StatefulWidget {
  final AccountModel? existing;

  const _AccountFormSheet({this.existing});

  @override
  State<_AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<_AccountFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _balanceController = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.balance.toStringAsFixed(0)
          : '0',
    );
    _selectedType = widget.existing?.type ?? 'Cash';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final balance = double.parse(_balanceController.text.trim());
    final provider = context.read<LedgerProvider>();

    if (widget.existing == null) {
      provider.addAccount(name: name, type: _selectedType, balance: balance);
    } else {
      provider.updateAccount(
        widget.existing!.copyWith(
          name: name,
          type: _selectedType,
          balance: balance,
        ),
      );
    }

    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(
      widget.existing == null
          ? 'Akun berhasil ditambahkan'
          : 'Akun berhasil diperbarui',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing == null ? 'Tambah Akun' : 'Edit Akun',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama Akun',
                  hintText: 'Contoh: Dompet, BCA, GoPay',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nama akun wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'Cash', label: Text('Cash')),
                  ButtonSegment(value: 'Debit', label: Text('Debit')),
                  ButtonSegment(value: 'E-Money', label: Text('E-Money')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  setState(() => _selectedType = selection.first);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _balanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                ],
                decoration: InputDecoration(
                  labelText: widget.existing == null
                      ? 'Saldo Awal (Rp)'
                      : 'Saldo (Rp)',
                  prefixText: 'Rp ',
                  hintText: '0',
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Saldo wajib diisi (isi 0 jika kosong)';
                  }
                  if (double.tryParse(val.trim()) == null) {
                    return 'Format angka tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: const Text('Simpan Akun')),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  final CategoryModel? existing;

  const _CategoryFormSheet({this.existing});

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedType = widget.existing?.type ?? 'expense';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final provider = context.read<LedgerProvider>();

    if (widget.existing == null) {
      provider.addCategory(name: name, type: _selectedType);
    } else {
      provider.updateCategory(
        widget.existing!.copyWith(name: name, type: _selectedType),
      );
    }

    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(
      widget.existing == null
          ? 'Kategori berhasil ditambahkan'
          : 'Kategori berhasil diperbarui',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing == null
                        ? 'Tambah Kategori'
                        : 'Edit Kategori',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama Kategori',
                  hintText: 'Contoh: Kopi, Freelance, Listrik',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nama kategori wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'expense', label: Text('Pengeluaran')),
                  ButtonSegment(value: 'income', label: Text('Pemasukan')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  setState(() => _selectedType = selection.first);
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _save,
                child: const Text('Simpan Kategori'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

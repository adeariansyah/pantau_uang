import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../providers/ledger_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/dashed_divider.dart';

class ManageScreen extends StatefulWidget {
  const ManageScreen({super.key});

  @override
  State<ManageScreen> createState() => _ManageScreenState();
}

class _ManageScreenState extends State<ManageScreen> {
  int _activeTab = 0; // 0 = AKUN, 1 = KATEGORI

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // modal tambah/edit akun
  Future<void> _showAccountModal(
    BuildContext context, {
    AccountModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final balanceController = TextEditingController(
      text: existing != null ? existing.balance.toStringAsFixed(0) : '0',
    );
    String selectedType = existing?.type ?? 'Cash';
    bool isSaving = false;

    const accountTypes = ['Cash', 'Debit', 'E-Money'];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final textTheme = Theme.of(modalContext).textTheme;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Modal
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            existing == null ? 'TAMBAH AKUN' : 'EDIT AKUN',
                            style: textTheme.headlineSmall,
                          ),
                          InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            child: const Icon(
                              Icons.close,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Input Nama Akun
                      Text('NAMA AKUN', style: textTheme.labelSmall),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: nameController,
                        autofocus: true,
                        style: textTheme.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Dompet, BCA, GoPay',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama akun wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Pemilih Jenis Akun
                      Text('JENIS AKUN', style: textTheme.labelSmall),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: List.generate(accountTypes.length, (idx) {
                            final type = accountTypes[idx];
                            final isSelected = selectedType == type;

                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setModalState(() => selectedType = type);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.surfaceContainer,
                                    border: idx < accountTypes.length - 1
                                        ? const Border(
                                            right: BorderSide(
                                              color: AppColors.primary,
                                              width: 1,
                                            ),
                                          )
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    type.toUpperCase(),
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 11,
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
                      ),
                      const SizedBox(height: 16),

                      // Input Saldo Awal / Koreksi Saldo
                      Text(
                        existing == null ? 'SALDO AWAL (RP)' : 'SALDO (RP)',
                        style: textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: balanceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                        ],
                        style: textTheme.bodyMedium,
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '0',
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
                      const SizedBox(height: 24),

                      // Tombol Simpan
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);

                                  final name = nameController.text.trim();
                                  final balance = double.parse(
                                    balanceController.text.trim(),
                                  );
                                  final provider = context
                                      .read<LedgerProvider>();

                                  if (existing == null) {
                                    await provider.addAccount(
                                      AccountModel(
                                        name: name,
                                        type: selectedType,
                                        balance: balance,
                                      ),
                                    );
                                  } else {
                                    await provider.updateAccount(
                                      existing.copyWith(
                                        name: name,
                                        type: selectedType,
                                        balance: balance,
                                      ),
                                    );
                                  }

                                  if (!sheetContext.mounted) return;
                                  Navigator.of(sheetContext).pop();
                                  if (context.mounted) {
                                    _showSnackBar(
                                      context,
                                      existing == null
                                          ? 'Akun berhasil ditambahkan'
                                          : 'Akun berhasil diperbarui',
                                    );
                                  }
                                },
                          child: Text(
                            isSaving ? 'MENYIMPAN...' : 'SIMPAN AKUN',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    balanceController.dispose();
  }

  // modal tambah/edit kategori
  Future<void> _showCategoryModal(
    BuildContext context, {
    CategoryModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    String selectedType = existing?.type ?? 'expense';
    bool isSaving = false;

    const categoryTypes = [('expense', 'PENGELUARAN'), ('income', 'PEMASUKAN')];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final textTheme = Theme.of(modalContext).textTheme;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Modal
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            existing == null
                                ? 'TAMBAH KATEGORI'
                                : 'EDIT KATEGORI',
                            style: textTheme.headlineSmall,
                          ),
                          InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            child: const Icon(
                              Icons.close,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Input Nama Kategori
                      Text('NAMA KATEGORI', style: textTheme.labelSmall),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: nameController,
                        autofocus: true,
                        style: textTheme.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Kopi, Freelance, Listrik',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama kategori wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Pemilih Jenis Kategori
                      Text('JENIS KATEGORI', style: textTheme.labelSmall),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: List.generate(categoryTypes.length, (idx) {
                            final (value, label) = categoryTypes[idx];
                            final isSelected = selectedType == value;

                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setModalState(() => selectedType = value);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.surfaceContainer,
                                    border: idx < categoryTypes.length - 1
                                        ? const Border(
                                            right: BorderSide(
                                              color: AppColors.primary,
                                              width: 1,
                                            ),
                                          )
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    label,
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 11,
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
                      ),
                      const SizedBox(height: 24),

                      // Tombol Simpan
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);

                                  final name = nameController.text.trim();
                                  final provider = context
                                      .read<LedgerProvider>();

                                  if (existing == null) {
                                    await provider.addCategory(
                                      CategoryModel(
                                        name: name,
                                        type: selectedType,
                                      ),
                                    );
                                  } else {
                                    await provider.updateCategory(
                                      existing.copyWith(
                                        name: name,
                                        type: selectedType,
                                      ),
                                    );
                                  }

                                  if (!sheetContext.mounted) return;
                                  Navigator.of(sheetContext).pop();
                                  if (context.mounted) {
                                    _showSnackBar(
                                      context,
                                      existing == null
                                          ? 'Kategori berhasil ditambahkan'
                                          : 'Kategori berhasil diperbarui',
                                    );
                                  }
                                },
                          child: Text(
                            isSaving ? 'MENYIMPAN...' : 'SIMPAN KATEGORI',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  // konfirmasi hapus akun/kategori
  Future<void> _confirmDeleteAccount(
    BuildContext context,
    AccountModel account,
  ) async {
    if (account.id == null) return;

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
          title: Text('HAPUS AKUN?', style: textTheme.headlineSmall),
          content: Text(
            'Akun "${account.name}" akan dihapus dari daftar aktif. '
            'Jika sudah pernah digunakan dalam transaksi, namanya tetap '
            'dipertahankan di halaman Riwayat dengan label (nonaktif).',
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
    await context.read<LedgerProvider>().deleteAccount(account.id!);
    if (context.mounted) {
      _showSnackBar(context, 'Akun "${account.name}" dihapus');
    }
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    CategoryModel category,
  ) async {
    if (category.id == null) return;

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
          title: Text('HAPUS KATEGORI?', style: textTheme.headlineSmall),
          content: Text(
            'Kategori "${category.name}" akan dihapus dari daftar aktif. '
            'Jika sudah pernah digunakan dalam transaksi, namanya tetap '
            'dipertahankan di halaman Riwayat dengan label (nonaktif).',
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
    await context.read<LedgerProvider>().deleteCategory(category.id!);
    if (context.mounted) {
      _showSnackBar(context, 'Kategori "${category.name}" dihapus');
    }
  }

  // tampilan utama menu kelola
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('KELOLA DATA', style: textTheme.headlineSmall),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.primary),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_activeTab == 0) {
            _showAccountModal(context);
          } else {
            _showCategoryModal(context);
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: const Icon(Icons.add, size: 28),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 1. Tab Pemilih AKUN / KATEGORI
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: _buildTabSelector(textTheme),
                ),

                // 2. Daftar Item Sesuai Tab Aktif
                Expanded(
                  child: _activeTab == 0
                      ? _buildAccountsList(
                          context,
                          provider.accounts,
                          textTheme,
                        )
                      : _buildCategoriesList(
                          context,
                          provider.categories,
                          textTheme,
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildTabSelector(TextTheme textTheme) {
    const tabs = ['AKUN', 'KATEGORI'];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _activeTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.surfaceContainer,
                  border: index == 0
                      ? const Border(
                          right: BorderSide(color: AppColors.primary, width: 1),
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 12,
                    letterSpacing: 1.2,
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

  Widget _buildAccountsList(
    BuildContext context,
    List<AccountModel> accounts,
    TextTheme textTheme,
  ) {
    if (accounts.isEmpty) {
      return Center(
        child: Text(
          'Belum ada akun. Tekan + untuk menambah.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
      itemCount: accounts.length,
      separatorBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: DashedDivider(),
      ),
      itemBuilder: (context, index) {
        final acc = accounts[index];
        final isNegative = acc.balance < 0;

        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    acc.name,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    acc.type.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              AppFormatters.formatCurrency(acc.balance),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: isNegative ? AppColors.expense : AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _showAccountModal(context, existing: acc),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            ),
            InkWell(
              onTap: () => _confirmDeleteAccount(context, acc),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoriesList(
    BuildContext context,
    List<CategoryModel> categories,
    TextTheme textTheme,
  ) {
    if (categories.isEmpty) {
      return Center(
        child: Text(
          'Belum ada kategori. Tekan + untuk menambah.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: DashedDivider(),
      ),
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isIncome = cat.type == 'income';

        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat.name,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isIncome
                          ? AppColors.income
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isIncome ? 'PEMASUKAN' : 'PENGELUARAN',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => _showCategoryModal(context, existing: cat),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            ),
            InkWell(
              onTap: () => _confirmDeleteCategory(context, cat),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

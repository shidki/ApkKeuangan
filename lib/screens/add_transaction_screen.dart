import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transaction_type.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_form_sheet.dart';
import 'accounts_screen.dart';

/// Form untuk menambah atau mengubah transaksi.
class AddTransactionScreen extends StatefulWidget {
  /// Jika null berarti mode tambah; jika diisi berarti mode edit.
  final TransactionModel? existing;
  final TransactionType initialType;

  const AddTransactionScreen({
    super.key,
    this.existing,
    this.initialType = TransactionType.expense,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  late TransactionType _type;
  late String _category;
  late DateTime _date;
  int? _accountId;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.initialType;
    _category = e?.category ??
        CategoryRepository.instance.byType(_type).first.name;
    _date = e?.date ?? DateTime.now();
    final accounts = AccountRepository.instance.items;
    _accountId = e?.accountId ??
        (accounts.isNotEmpty ? accounts.first.id : null);
    if (e != null) {
      _amountCtrl.text = e.amount.toStringAsFixed(0);
      _noteCtrl.text = e.note;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      if (!CategoryRepository.instance
          .byType(type)
          .any((c) => c.name == _category)) {
        _category = CategoryRepository.instance.byType(type).first.name;
      }
    });
  }

  Future<void> _addCategory() async {
    final name = await showAddCategorySheet(context, _type);
    if (name != null && mounted) setState(() => _category = name);
  }

  Future<void> _addAccount() async {
    await showAccountForm(context);
    if (!mounted) return;
    // Pilih rekening yang baru saja ditambahkan (paling akhir).
    final accounts = AccountRepository.instance.items;
    if (accounts.isNotEmpty) {
      setState(() => _accountId = accounts.last.id);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) {
      setState(() => _date = DateTime(
          picked.year, picked.month, picked.day, _date.hour, _date.minute));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih rekening terlebih dahulu')),
      );
      return;
    }
    final amount = double.parse(_amountCtrl.text.replaceAll('.', '').trim());
    final repo = TransactionRepository.instance;

    if (_isEdit) {
      await repo.edit(widget.existing!.copyWith(
        type: _type,
        amount: amount,
        category: _category,
        note: _noteCtrl.text.trim(),
        date: _date,
        accountId: _accountId,
      ));
    } else {
      await repo.add(TransactionModel(
        type: _type,
        amount: amount,
        category: _category,
        note: _noteCtrl.text.trim(),
        date: _date,
        accountId: _accountId,
      ));
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final accent =
        _type == TransactionType.income ? AppColors.income : AppColors.expense;
    final categories = CategoryRepository.instance.byType(_type);
    final accounts = AccountRepository.instance.items;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Transaksi' : 'Tambah Transaksi')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _TypeToggle(type: _type, onChanged: _onTypeChanged),
              const SizedBox(height: AppSpacing.xl),
              _AmountField(controller: _amountCtrl, accent: accent),
              const SizedBox(height: AppSpacing.xl),
              const _Label('Rekening'),
              const SizedBox(height: 10),
              _AccountPicker(
                accounts: accounts,
                selectedId: _accountId,
                onSelected: (id) => setState(() => _accountId = id),
                onAdd: _addAccount,
              ),
              const SizedBox(height: AppSpacing.xl),
              const _Label('Kategori'),
              const SizedBox(height: 10),
              _CategoryGrid(
                categories: categories,
                selected: _category,
                accent: accent,
                onSelected: (c) => setState(() => _category = c),
                onAdd: _addCategory,
              ),
              const SizedBox(height: AppSpacing.xl),
              const _Label('Tanggal'),
              const SizedBox(height: 8),
              _DateField(date: _date, onTap: _pickDate),
              const SizedBox(height: AppSpacing.xl),
              const _Label('Catatan (opsional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    hintText: 'Misalnya: makan siang di kantin'),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(backgroundColor: accent),
                child: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  final TransactionType type;
  final ValueChanged<TransactionType> onChanged;

  const _TypeToggle({required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _segment(TransactionType.expense, AppColors.expense),
          _segment(TransactionType.income, AppColors.income),
        ],
      ),
    );
  }

  Widget _segment(TransactionType t, Color color) {
    final selected = t == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(t),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            t.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  final TextEditingController controller;
  final Color accent;

  const _AmountField({required this.controller, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Label('Jumlah'),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsFormatter()],
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: accent,
          ),
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            prefixStyle: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
            hintText: '0',
          ),
          validator: (v) {
            final raw = (v ?? '').replaceAll('.', '').trim();
            final n = double.tryParse(raw);
            if (n == null || n <= 0) return 'Masukkan jumlah yang valid';
            return null;
          },
        ),
      ],
    );
  }
}

class _AccountPicker extends StatelessWidget {
  final List<Account> accounts;
  final int? selectedId;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  const _AccountPicker({
    required this.accounts,
    required this.selectedId,
    required this.onSelected,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        ...accounts.map((a) {
          final sel = a.id == selectedId;
          return GestureDetector(
            onTap: () => onSelected(a.id!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: sel ? a.color.withValues(alpha: 0.15) : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: sel ? a.color : AppColors.border,
                  width: sel ? 1.6 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration:
                        BoxDecoration(color: a.color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    a.displayName,
                    style: TextStyle(
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                      color:
                          sel ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        _AddChip(label: 'Rekening', onTap: onAdd),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<Category> categories;
  final String selected;
  final Color accent;
  final ValueChanged<String> onSelected;
  final VoidCallback onAdd;

  const _CategoryGrid({
    required this.categories,
    required this.selected,
    required this.accent,
    required this.onSelected,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        ...categories.map((c) {
          final isSel = c.name == selected;
          return GestureDetector(
            onTap: () => onSelected(c.name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSel
                    ? c.color.withValues(alpha: 0.15)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: isSel ? c.color : AppColors.border,
                  width: isSel ? 1.6 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(c.icon, size: 18, color: c.color),
                  const SizedBox(width: 8),
                  Text(
                    c.name,
                    style: TextStyle(
                      fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                      color: isSel
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        _AddChip(label: 'Kategori', onTap: onAdd),
      ],
    );
  }
}

class _AddChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AddChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(
              Formatters.fullDate(date),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

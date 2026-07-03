import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/transaction.dart';
import '../models/transaction_type.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'accounts_screen.dart';

/// Form transfer dana antar rekening.
class TransferScreen extends StatefulWidget {
  final TransactionModel? existing;
  const TransferScreen({super.key, this.existing});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  int? _fromId;
  int? _toId;
  late DateTime _date;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final accounts = AccountRepository.instance.items;
    _fromId = e?.accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);
    _toId = e?.toAccountId ??
        (accounts.length > 1 ? accounts[1].id : null);
    _date = e?.date ?? DateTime.now();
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

  Future<void> _addAccount() async {
    await showAccountForm(context);
    if (mounted) setState(() {});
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

  void _swap() {
    setState(() {
      final tmp = _fromId;
      _fromId = _toId;
      _toId = tmp;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fromId == null || _toId == null) {
      _snack('Pilih rekening asal dan tujuan');
      return;
    }
    if (_fromId == _toId) {
      _snack('Rekening asal dan tujuan tidak boleh sama');
      return;
    }
    final amount = double.parse(_amountCtrl.text.replaceAll('.', '').trim());
    final repo = TransactionRepository.instance;

    if (_isEdit) {
      await repo.edit(widget.existing!.copyWith(
        type: TransactionType.transfer,
        amount: amount,
        category: 'Transfer',
        note: _noteCtrl.text.trim(),
        date: _date,
        accountId: _fromId,
        toAccountId: _toId,
      ));
    } else {
      await repo.add(TransactionModel(
        type: TransactionType.transfer,
        amount: amount,
        category: 'Transfer',
        note: _noteCtrl.text.trim(),
        date: _date,
        accountId: _fromId,
        toAccountId: _toId,
      ));
    }
    if (mounted) Navigator.pop(context, true);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final accounts = AccountRepository.instance.items;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Transfer' : 'Transfer')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _AmountField(controller: _amountCtrl),
              const SizedBox(height: AppSpacing.xl),
              _AccountField(
                label: 'Dari Rekening',
                accounts: accounts,
                selectedId: _fromId,
                onSelected: (id) => setState(() => _fromId = id),
                onAdd: _addAccount,
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(
                      side: BorderSide(color: AppColors.border)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _swap,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.swap_vert_rounded,
                          color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _AccountField(
                label: 'Ke Rekening',
                accounts: accounts,
                selectedId: _toId,
                onSelected: (id) => setState(() => _toId = id),
                onAdd: _addAccount,
              ),
              const SizedBox(height: AppSpacing.xl),
              const _Label('Tanggal'),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                        Formatters.fullDate(_date),
                        style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _Label('Catatan (opsional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    hintText: 'Misalnya: tarik tunai, top up e-wallet'),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ElevatedButton(
                onPressed: _save,
                child: Text(_isEdit ? 'Simpan Perubahan' : 'Transfer'),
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

class _AmountField extends StatelessWidget {
  final TextEditingController controller;
  const _AmountField({required this.controller});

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
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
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

class _AccountField extends StatelessWidget {
  final String label;
  final List<Account> accounts;
  final int? selectedId;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  const _AccountField({
    required this.label,
    required this.accounts,
    required this.selectedId,
    required this.onSelected,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ...accounts.map((a) {
              final sel = a.id == selectedId;
              return GestureDetector(
                onTap: () => onSelected(a.id!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: sel
                        ? a.color.withValues(alpha: 0.15)
                        : AppColors.surface,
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
                        decoration: BoxDecoration(
                            color: a.color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        a.displayName,
                        style: TextStyle(
                          fontWeight:
                              sel ? FontWeight.w700 : FontWeight.w500,
                          color: sel
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text('Rekening',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

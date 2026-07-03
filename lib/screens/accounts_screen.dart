import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../repositories/account_repository.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_bottom_sheet.dart';

/// Layar master data rekening / sumber dana.
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AccountRepository.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Bank & Rekening')),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final items = repo.items;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: cardDecoration(),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded,
                          color: AppColors.primary),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Total Saldo',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary),
                        ),
                      ),
                      Text(
                        Formatters.currency(repo.totalBalance),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ...items.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _AccountCard(account: a),
                    )),
                OutlinedButton.icon(
                  onPressed: () => showAccountForm(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Rekening'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: AppColors.primary, width: 1.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md)),
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  const _AccountCard({required this.account});

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: const Text('Hapus rekening?'),
        content: Text(
            'Rekening "${account.displayName}" akan dihapus. Transaksi yang terkait tidak ikut terhapus, hanya kehilangan label rekening.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await AccountRepository.instance.remove(account.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = AccountRepository.instance.balanceOf(account.id!);
    return Container(
      decoration: cardDecoration(),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: account.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(Icons.account_balance_rounded,
              color: account.color, size: 24),
        ),
        title: Text(
          account.bank,
          style: const TextStyle(
              fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (account.name.trim().isNotEmpty)
              Text(account.name,
                  style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(
              'Saldo: ${Formatters.currency(balance)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: balance >= 0 ? AppColors.income : AppColors.expense,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
          onSelected: (v) {
            if (v == 'edit') {
              showAccountForm(context, existing: account);
            } else if (v == 'delete') {
              _confirmDelete(context);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Ubah')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}

/// Form tambah/ubah rekening (bottom sheet anti-terpotong).
Future<void> showAccountForm(BuildContext context, {Account? existing}) {
  return showAppBottomSheet<void>(
    context: context,
    title: existing == null ? 'Tambah Rekening' : 'Ubah Rekening',
    builder: (_) => _AccountForm(existing: existing),
  );
}

class _AccountForm extends StatefulWidget {
  final Account? existing;
  const _AccountForm({this.existing});

  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bankCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _balanceCtrl;
  late int _colorIndex;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _bankCtrl = TextEditingController(text: e?.bank ?? '');
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _balanceCtrl = TextEditingController(
      text: e == null ? '' : Formatters.currency(e.initialBalance).replaceFirst('Rp ', ''),
    );
    _colorIndex = e?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _bankCtrl.dispose();
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final raw = _balanceCtrl.text.replaceAll('.', '').trim();
    final balance = double.tryParse(raw) ?? 0;
    final repo = AccountRepository.instance;

    if (widget.existing == null) {
      await repo.add(Account(
        name: _nameCtrl.text.trim(),
        bank: _bankCtrl.text.trim(),
        initialBalance: balance,
        colorIndex: _colorIndex,
      ));
    } else {
      await repo.edit(widget.existing!.copyWith(
        name: _nameCtrl.text.trim(),
        bank: _bankCtrl.text.trim(),
        initialBalance: balance,
        colorIndex: _colorIndex,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FieldLabel('Nama Bank / Dompet'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _bankCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Misal: BCA, Dana, Tunai'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          const _FieldLabel('Nama Rekening (opsional)'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration:
                const InputDecoration(hintText: 'Misal: Tabungan, Gaji'),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _FieldLabel('Saldo Awal'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _balanceCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsFormatter()],
            decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0'),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _FieldLabel('Warna'),
          const SizedBox(height: 10),
          _ColorPicker(
            selected: _colorIndex,
            onSelected: (i) => setState(() => _colorIndex = i),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(
            onPressed: _save,
            child: Text(widget.existing == null ? 'Simpan' : 'Simpan Perubahan'),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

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

class _ColorPicker extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const _ColorPicker({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(kPaletteColors.length, (i) {
        final c = kPaletteColors[i];
        final sel = i == selected;
        return GestureDetector(
          onTap: () => onSelected(i),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: sel
                  ? Border.all(color: AppColors.textPrimary, width: 2.5)
                  : null,
            ),
            child: sel
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        );
      }),
    );
  }
}

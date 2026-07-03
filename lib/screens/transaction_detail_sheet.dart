import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../models/transaction_type.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_bottom_sheet.dart';
import 'add_transaction_screen.dart';
import 'transfer_screen.dart';

/// Tampilkan detail transaksi dengan aksi edit & hapus (anti terpotong).
Future<void> showTransactionDetail(
    BuildContext context, TransactionModel tx) async {
  await showAppBottomSheet(
    context: context,
    builder: (_) => _DetailContent(tx: tx),
  );
}

class _DetailContent extends StatelessWidget {
  final TransactionModel tx;
  const _DetailContent({required this.tx});

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: const Text('Hapus transaksi?'),
        content: const Text('Transaksi ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await TransactionRepository.instance.remove(tx.id!);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTransfer = tx.type == TransactionType.transfer;
    final isIncome = tx.type == TransactionType.income;
    final repo = AccountRepository.instance;
    final account = repo.byId(tx.accountId);

    final Color color;
    final Color soft;
    final IconData icon;
    if (isTransfer) {
      color = AppColors.primary;
      soft = const Color(0x141F4E9C);
      icon = Icons.swap_horiz_rounded;
    } else {
      color = isIncome ? AppColors.income : AppColors.expense;
      soft = isIncome ? AppColors.incomeSoft : AppColors.expenseSoft;
      icon = CategoryRepository.instance.find(tx.category, tx.type).icon;
    }
    final prefix = isTransfer ? '' : (isIncome ? '+ ' : '- ');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: AppSpacing.lg),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$prefix${Formatters.currency(tx.amount)}',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            tx.type.label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              if (isTransfer) ...[
                _row('Dari',
                    repo.byId(tx.accountId)?.displayName ?? '-',
                    isLast: false),
                _row('Ke', repo.byId(tx.toAccountId)?.displayName ?? '-',
                    isLast: false),
              ] else ...[
                _row('Kategori', tx.category, isLast: false),
                if (account != null)
                  _row('Rekening', account.displayName, isLast: false),
              ],
              _row('Tanggal', Formatters.fullDate(tx.date),
                  isLast: tx.note.isEmpty),
              if (tx.note.isNotEmpty) _row('Catatan', tx.note, isLast: true),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => isTransfer
                          ? TransferScreen(existing: tx)
                          : AddTransactionScreen(existing: tx),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Ubah'),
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
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.expense,
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: AppColors.expense, width: 1.4),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md)),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _row(String label, String value, {required bool isLast}) {
    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

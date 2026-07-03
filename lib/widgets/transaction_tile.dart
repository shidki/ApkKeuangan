import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../models/transaction_type.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Baris satu transaksi: ikon kategori, kategori + catatan, dan nominal.
class TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback? onTap;

  const TransactionTile({super.key, required this.tx, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isTransfer = tx.type == TransactionType.transfer;
    final isIncome = tx.type == TransactionType.income;

    final IconData icon;
    final Color iconColor;
    final String title;
    if (isTransfer) {
      icon = Icons.swap_horiz_rounded;
      iconColor = AppColors.primary;
      title = 'Transfer';
    } else {
      final cat = CategoryRepository.instance.find(tx.category, tx.type);
      icon = cat.icon;
      iconColor = cat.color;
      title = tx.category;
    }

    final amountColor = isTransfer
        ? AppColors.textPrimary
        : (isIncome ? AppColors.income : AppColors.expense);
    final prefix = isTransfer ? '' : (isIncome ? '+ ' : '- ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  isTransfer ? _TransferSubtitle(tx: tx) : _Subtitle(tx: tx),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$prefix${Formatters.currency(tx.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris kedua khusus transfer: "BankAsal → BankTujuan".
class _TransferSubtitle extends StatelessWidget {
  final TransactionModel tx;
  const _TransferSubtitle({required this.tx});

  @override
  Widget build(BuildContext context) {
    final repo = AccountRepository.instance;
    final from = repo.byId(tx.accountId)?.bank ?? '?';
    final to = repo.byId(tx.toAccountId)?.bank ?? '?';
    return Row(
      children: [
        Flexible(
          child: Text(
            '$from → $to',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

/// Baris kedua: chip rekening (bila ada) + catatan / tanggal.
class _Subtitle extends StatelessWidget {
  final TransactionModel tx;
  const _Subtitle({required this.tx});

  @override
  Widget build(BuildContext context) {
    final acc = AccountRepository.instance.byId(tx.accountId);
    final detail = tx.note.isNotEmpty ? tx.note : Formatters.shortDate(tx.date);

    return Row(
      children: [
        if (acc != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: acc.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              acc.bank,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: acc.color,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

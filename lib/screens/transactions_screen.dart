import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../models/transaction_type.dart';
import '../repositories/transaction_repository.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_sheet.dart';

enum _Filter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final repo = TransactionRepository.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            var items = repo.items;
            if (_filter == _Filter.income) {
              items = items
                  .where((t) => t.type == TransactionType.income)
                  .toList();
            } else if (_filter == _Filter.expense) {
              items = items
                  .where((t) => t.type == TransactionType.expense)
                  .toList();
            }

            return Column(
              children: [
                _FilterBar(
                  selected: _filter,
                  onChanged: (f) => setState(() => _filter = f),
                ),
                Expanded(
                  child: items.isEmpty
                      ? const _Empty()
                      : _GroupedList(items: items),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final _Filter selected;
  final ValueChanged<_Filter> onChanged;

  const _FilterBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          _chip('Semua', _Filter.all),
          const SizedBox(width: 8),
          _chip('Pemasukan', _Filter.income),
          const SizedBox(width: 8),
          _chip('Pengeluaran', _Filter.expense),
        ],
      ),
    );
  }

  Widget _chip(String label, _Filter f) {
    final sel = f == selected;
    Color color = AppColors.primary;
    if (f == _Filter.income) color = AppColors.income;
    if (f == _Filter.expense) color = AppColors.expense;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(f),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? color : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: sel ? color : AppColors.border),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: sel ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  final List<TransactionModel> items;
  const _GroupedList({required this.items});

  @override
  Widget build(BuildContext context) {
    // Kelompokkan berdasarkan tanggal (hari).
    final groups = <String, List<TransactionModel>>{};
    for (final t in items) {
      final key = Formatters.fullDate(t.date);
      groups.putIfAbsent(key, () => []).add(t);
    }

    final entries = groups.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final entry = entries[i];
        double dayIncome = 0, dayExpense = 0;
        for (final t in entry.value) {
          // Transfer hanya pindah dana, tidak dihitung di net harian.
          if (t.type == TransactionType.income) {
            dayIncome += t.amount;
          } else if (t.type == TransactionType.expense) {
            dayExpense += t.amount;
          }
        }
        final net = dayIncome - dayExpense;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '${net >= 0 ? '+' : '-'} ${Formatters.currency(net.abs())}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color:
                          net >= 0 ? AppColors.income : AppColors.expense,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: cardDecoration(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  children: [
                    for (int j = 0; j < entry.value.length; j++) ...[
                      if (j > 0) const Divider(height: 1),
                      TransactionTile(
                        tx: entry.value[j],
                        onTap: () =>
                            showTransactionDetail(context, entry.value[j]),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
          SizedBox(height: 12),
          Text(
            'Tidak ada transaksi',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

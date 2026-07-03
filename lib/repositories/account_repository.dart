import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../models/transaction_type.dart';
import 'transaction_repository.dart';

/// Sumber kebenaran data rekening + perhitungan saldo.
class AccountRepository extends ChangeNotifier {
  AccountRepository._internal();
  static final AccountRepository instance = AccountRepository._internal();

  final _db = DatabaseHelper.instance;

  List<Account> _items = [];
  List<Account> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  Future<void> load() async {
    _items = await _db.getAccounts();
    notifyListeners();
  }

  Future<void> add(Account a) async {
    final id = await _db.insertAccount(a);
    _items.add(a.copyWith(id: id));
    notifyListeners();
  }

  Future<void> edit(Account a) async {
    await _db.updateAccount(a);
    final i = _items.indexWhere((e) => e.id == a.id);
    if (i != -1) _items[i] = a;
    notifyListeners();
  }

  Future<void> remove(int id) async {
    await _db.deleteAccount(id);
    _items.removeWhere((e) => e.id == id);
    // Transaksi yang tadinya terkait rekening ini perlu dimuat ulang.
    await TransactionRepository.instance.load();
    notifyListeners();
  }

  Account? byId(int? id) {
    if (id == null) return null;
    for (final a in _items) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Saldo terkini sebuah rekening.
  /// = saldo awal + pemasukan - pengeluaran - transfer keluar + transfer masuk.
  double balanceOf(int accountId) {
    final acc = byId(accountId);
    double bal = acc?.initialBalance ?? 0;
    for (final t in TransactionRepository.instance.items) {
      switch (t.type) {
        case TransactionType.income:
          if (t.accountId == accountId) bal += t.amount;
        case TransactionType.expense:
          if (t.accountId == accountId) bal -= t.amount;
        case TransactionType.transfer:
          if (t.accountId == accountId) bal -= t.amount; // keluar dari asal
          if (t.toAccountId == accountId) bal += t.amount; // masuk ke tujuan
      }
    }
    return bal;
  }

  /// Total saldo seluruh rekening (untuk kartu saldo di Beranda).
  /// Transfer tidak mengubah total (uang hanya berpindah antar rekening).
  double get totalBalance {
    double total = 0;
    for (final a in _items) {
      total += a.initialBalance;
    }
    for (final t in TransactionRepository.instance.items) {
      if (t.accountId == null) continue;
      if (t.type == TransactionType.income) {
        total += t.amount;
      } else if (t.type == TransactionType.expense) {
        total -= t.amount;
      }
    }
    return total;
  }

  /// Total nominal mutasi (income/expense) yang menyentuh saldo rekening.
  double mutationTotal(Iterable<TransactionModel> txs, TransactionType type) {
    double sum = 0;
    for (final t in txs) {
      if (t.type == type) sum += t.amount;
    }
    return sum;
  }
}

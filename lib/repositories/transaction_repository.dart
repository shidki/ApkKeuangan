import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/transaction.dart';

/// Sumber kebenaran data transaksi. Memberi tahu listener saat data berubah
/// sehingga seluruh layar otomatis ikut diperbarui.
class TransactionRepository extends ChangeNotifier {
  TransactionRepository._internal();
  static final TransactionRepository instance = TransactionRepository._internal();

  final _db = DatabaseHelper.instance;

  List<TransactionModel> _items = [];
  bool _loaded = false;

  List<TransactionModel> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  Future<void> load() async {
    _items = await _db.getAll();
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(TransactionModel tx) async {
    final id = await _db.insert(tx);
    _items.insert(0, tx.copyWith(id: id));
    _sort();
    notifyListeners();
  }

  Future<void> edit(TransactionModel tx) async {
    await _db.update(tx);
    final i = _items.indexWhere((t) => t.id == tx.id);
    if (i != -1) _items[i] = tx;
    _sort();
    notifyListeners();
  }

  Future<void> remove(int id) async {
    await _db.delete(id);
    _items.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void _sort() {
    _items.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) return byDate;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
  }
}

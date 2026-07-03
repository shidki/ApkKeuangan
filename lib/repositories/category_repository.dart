import 'package:flutter/foundation.dart' hide Category;

import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/transaction_type.dart';

/// Mengelola kategori bawaan + kategori kustom buatan pengguna.
class CategoryRepository extends ChangeNotifier {
  CategoryRepository._internal();
  static final CategoryRepository instance = CategoryRepository._internal();

  final _db = DatabaseHelper.instance;

  List<Category> _custom = [];

  Future<void> load() async {
    _custom = await _db.getCustomCategories();
    notifyListeners();
  }

  /// Daftar lengkap (bawaan + kustom) untuk sebuah tipe transaksi.
  List<Category> byType(TransactionType type) {
    final defaults = Categories.defaultsByType(type);
    final custom = _custom.where((c) => c.type == type).toList();
    // Sisipkan kustom sebelum item "Lainnya" bawaan agar tetap di akhir.
    return [
      ...defaults.where((c) => c.name != 'Lainnya'),
      ...custom,
      ...defaults.where((c) => c.name == 'Lainnya'),
    ];
  }

  /// Cari kategori berdasarkan nama; fallback ke "Lainnya".
  Category find(String name, TransactionType type) {
    final list = byType(type);
    for (final c in list) {
      if (c.name == name) return c;
    }
    return Categories.defaultsByType(type).last; // "Lainnya"
  }

  Future<void> add({
    required String name,
    required TransactionType type,
    required int iconIndex,
    required int colorIndex,
  }) async {
    await _db.insertCategory(
      name: name,
      type: type,
      iconIndex: iconIndex,
      colorIndex: colorIndex,
    );
    await load();
  }

  Future<void> remove(int id) async {
    await _db.deleteCategory(id);
    await load();
  }
}

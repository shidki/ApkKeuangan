import 'package:flutter/material.dart';

import 'transaction_type.dart';

/// Preset ikon untuk kategori kustom.
///
/// PENTING: harus `const` agar tree-shaking ikon di build release tetap jalan.
/// Kategori kustom menyimpan INDEX ke daftar ini, bukan codepoint sembarang.
const List<IconData> kCategoryIcons = [
  Icons.category,
  Icons.restaurant,
  Icons.directions_bus,
  Icons.shopping_bag,
  Icons.receipt_long,
  Icons.movie,
  Icons.local_hospital,
  Icons.school,
  Icons.work,
  Icons.card_giftcard,
  Icons.storefront,
  Icons.trending_up,
  Icons.redeem,
  Icons.home_rounded,
  Icons.phone_android,
  Icons.sports_esports,
  Icons.flight,
  Icons.pets,
  Icons.fitness_center,
  Icons.local_cafe,
  Icons.local_gas_station,
  Icons.savings,
  Icons.checkroom,
  Icons.child_care,
];

/// Preset warna untuk kategori & rekening kustom.
const List<Color> kPaletteColors = [
  Color(0xFFEF5350),
  Color(0xFF42A5F5),
  Color(0xFFAB47BC),
  Color(0xFFFFA726),
  Color(0xFFEC407A),
  Color(0xFF26A69A),
  Color(0xFF5C6BC0),
  Color(0xFF66BB6A),
  Color(0xFF26C6DA),
  Color(0xFF9CCC65),
  Color(0xFF29B6F6),
  Color(0xFFFF7043),
  Color(0xFF8D6E63),
  Color(0xFF78909C),
];

Color colorFromIndex(int i) => kPaletteColors[i % kPaletteColors.length];
IconData iconFromIndex(int i) => kCategoryIcons[i % kCategoryIcons.length];

/// Kategori transaksi (bawaan maupun kustom).
class Category {
  /// null untuk kategori bawaan; berisi id baris DB untuk kategori kustom.
  final int? id;
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const Category({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });

  bool get isCustom => id != null;

  /// Bangun dari baris DB kategori kustom.
  factory Category.fromMap(Map<String, dynamic> m) {
    final t = TransactionType.fromValue(m['type'] as String);
    return Category(
      id: m['id'] as int,
      name: m['name'] as String,
      icon: iconFromIndex(m['icon_index'] as int),
      color: colorFromIndex(m['color_index'] as int),
      type: t,
    );
  }
}

/// Daftar kategori bawaan aplikasi.
class Categories {
  static const List<Category> expense = [
    Category(name: 'Makanan', icon: Icons.restaurant, color: Color(0xFFEF5350), type: TransactionType.expense),
    Category(name: 'Transportasi', icon: Icons.directions_bus, color: Color(0xFF42A5F5), type: TransactionType.expense),
    Category(name: 'Belanja', icon: Icons.shopping_bag, color: Color(0xFFAB47BC), type: TransactionType.expense),
    Category(name: 'Tagihan', icon: Icons.receipt_long, color: Color(0xFFFFA726), type: TransactionType.expense),
    Category(name: 'Hiburan', icon: Icons.movie, color: Color(0xFFEC407A), type: TransactionType.expense),
    Category(name: 'Kesehatan', icon: Icons.local_hospital, color: Color(0xFF26A69A), type: TransactionType.expense),
    Category(name: 'Pendidikan', icon: Icons.school, color: Color(0xFF5C6BC0), type: TransactionType.expense),
    Category(name: 'Lainnya', icon: Icons.category, color: Color(0xFF78909C), type: TransactionType.expense),
  ];

  static const List<Category> income = [
    Category(name: 'Gaji', icon: Icons.work, color: Color(0xFF66BB6A), type: TransactionType.income),
    Category(name: 'Bonus', icon: Icons.card_giftcard, color: Color(0xFF26C6DA), type: TransactionType.income),
    Category(name: 'Usaha', icon: Icons.storefront, color: Color(0xFF9CCC65), type: TransactionType.income),
    Category(name: 'Investasi', icon: Icons.trending_up, color: Color(0xFF29B6F6), type: TransactionType.income),
    Category(name: 'Hadiah', icon: Icons.redeem, color: Color(0xFFFF7043), type: TransactionType.income),
    Category(name: 'Lainnya', icon: Icons.category, color: Color(0xFF78909C), type: TransactionType.income),
  ];

  static List<Category> defaultsByType(TransactionType type) =>
      type == TransactionType.income ? income : expense;
}

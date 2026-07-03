import 'package:flutter/material.dart';

import 'category.dart';

/// Rekening / sumber dana (mis. "Tabungan" di bank "BCA") beserta saldo awal.
class Account {
  final int? id;
  final String name; // nama rekening, mis. "Tabungan"
  final String bank; // nama bank / dompet, mis. "BCA", "Dana", "Tunai"
  final double initialBalance;
  final int colorIndex;

  Account({
    this.id,
    required this.name,
    required this.bank,
    required this.initialBalance,
    this.colorIndex = 0,
  });

  Color get color => colorFromIndex(colorIndex);

  /// Label tampil: "BCA · Tabungan" (atau hanya satu bila sama/ kosong).
  String get displayName {
    if (name.trim().isEmpty) return bank;
    if (bank.trim().isEmpty) return name;
    return '$bank · $name';
  }

  Account copyWith({
    int? id,
    String? name,
    String? bank,
    double? initialBalance,
    int? colorIndex,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      bank: bank ?? this.bank,
      initialBalance: initialBalance ?? this.initialBalance,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'bank': bank,
        'initial_balance': initialBalance,
        'color_index': colorIndex,
      };

  factory Account.fromMap(Map<String, dynamic> m) => Account(
        id: m['id'] as int?,
        name: m['name'] as String,
        bank: m['bank'] as String,
        initialBalance: (m['initial_balance'] as num).toDouble(),
        colorIndex: (m['color_index'] as int?) ?? 0,
      );
}

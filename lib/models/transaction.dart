import 'transaction_type.dart';

/// Model satu catatan transaksi keuangan.
class TransactionModel {
  final int? id;
  final TransactionType type;
  final double amount;
  final String category;
  final String note;
  final DateTime date;

  /// Rekening sumber dana. Untuk transfer ini adalah rekening ASAL.
  /// Bisa null untuk data lama sebelum fitur rekening.
  final int? accountId;

  /// Khusus transfer: rekening TUJUAN. null untuk pemasukan/pengeluaran.
  final int? toAccountId;

  TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    this.note = '',
    required this.date,
    this.accountId,
    this.toAccountId,
  });

  TransactionModel copyWith({
    int? id,
    TransactionType? type,
    double? amount,
    String? category,
    String? note,
    DateTime? date,
    int? accountId,
    int? toAccountId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.value,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date.millisecondsSinceEpoch,
      'account_id': accountId,
      'to_account_id': toAccountId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      type: TransactionType.fromValue(map['type'] as String),
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      note: (map['note'] as String?) ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      accountId: map['account_id'] as int?,
      toAccountId: map['to_account_id'] as int?,
    );
  }
}

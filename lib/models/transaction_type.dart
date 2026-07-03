/// Jenis transaksi: pemasukan, pengeluaran, atau transfer antar rekening.
enum TransactionType {
  income,
  expense,
  transfer;

  /// Label bahasa Indonesia.
  String get label {
    switch (this) {
      case TransactionType.income:
        return 'Pemasukan';
      case TransactionType.expense:
        return 'Pengeluaran';
      case TransactionType.transfer:
        return 'Transfer';
    }
  }

  /// Disimpan sebagai string di database.
  String get value => name;

  static TransactionType fromValue(String value) {
    return TransactionType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => TransactionType.expense,
    );
  }
}

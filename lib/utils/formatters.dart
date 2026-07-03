import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Helper format mata uang (Rupiah) & tanggal dengan locale Indonesia.
class Formatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _compact = NumberFormat.compactCurrency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 1,
  );

  /// Contoh: Rp 1.500.000
  static String currency(num value) => _currency.format(value);

  /// Versi ringkas untuk grafik/ruang sempit. Contoh: Rp 1,5 jt
  static String compactCurrency(num value) =>
      _compact.format(value).replaceAll('rb', 'rb').replaceAll('jt', 'jt');

  /// Contoh: Senin, 30 Jun 2026
  static String fullDate(DateTime date) =>
      DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);

  /// Contoh: 30 Jun 2026
  static String shortDate(DateTime date) =>
      DateFormat('d MMM yyyy', 'id_ID').format(date);

  /// Contoh: Jun 2026
  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy', 'id_ID').format(date);

  /// Nama hari singkat. Contoh: Sen
  static String dayShort(DateTime date) =>
      DateFormat('E', 'id_ID').format(date);

  /// Nama bulan singkat. Contoh: Jun
  static String monthShort(DateTime date) =>
      DateFormat('MMM', 'id_ID').format(date);
}

/// Pemisah ribuan otomatis untuk input nominal (mis. 1500000 → 1.500.000).
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');
    final formatted =
        Formatters.currency(int.parse(digits)).replaceFirst('Rp ', '');
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

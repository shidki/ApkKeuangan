// Smoke test dasar untuk memastikan aplikasi dapat dirender.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:keuangan/screens/root_screen.dart';
import 'package:keuangan/theme/app_theme.dart';

void main() {
  testWidgets('Aplikasi tampil tanpa error', (tester) async {
    await initializeDateFormatting('id_ID', null);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const RootScreen(),
      ),
    );
    await tester.pump();

    // Bottom navigation harus tampil.
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:praktikum_mobile_11/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets(
    'Halaman awal menampilkan judul, data kosong, dan tombol tambah',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Jurnal 11 - SQFlite'), findsOneWidget);
      expect(find.text('Belum ada data'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    },
  );
}

import 'dart:io';

import 'package:business_os/src/app/business_os_app.dart';
import 'package:business_os/src/core/database/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('business_os_shell_test_');
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('renders NavigationRail on wide screens and switches tabs', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const BusinessOsApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('เลือกประเภทธุรกิจ/ร้านค้า'), findsOneWidget);

    // Switch to Products tab
    await tester.tap(find.text('สินค้า'));
    await tester.pumpAndSettle();
    expect(find.text('จัดการสินค้า'), findsOneWidget);

    // Switch to POS tab
    await tester.tap(find.text('ขาย (POS)'));
    await tester.pumpAndSettle();
    expect(find.text('ขายหน้าร้าน (POS)'), findsOneWidget);

    // Switch to Dashboard tab
    await tester.tap(find.text('แดชบอร์ด'));
    await tester.pumpAndSettle();
    expect(find.text('ยังไม่มีข้อมูลร้านค้า'), findsOneWidget);
  });

  testWidgets('renders NavigationBar on compact/mobile screens', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const BusinessOsApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });
}

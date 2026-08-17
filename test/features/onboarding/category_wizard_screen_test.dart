import 'dart:io';

import 'package:business_os/src/app/business_os_app.dart';
import 'package:business_os/src/core/database/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The wizard now persists to Hive via LocalStore. `Hive.initFlutter()`
  // (used at real app startup) resolves its storage directory through the
  // path_provider plugin, which isn't available in the plain `flutter
  // test` VM environment, so tests point Hive at a real temp directory
  // instead.
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('business_os_widget_test_');
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('launch flow creates a coffee store preview', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const BusinessOsApp());

    expect(find.text('เลือกประเภทธุรกิจ/ร้านค้า'), findsOneWidget);
    expect(find.text('☕ ร้านกาแฟ'), findsOneWidget);
    expect(find.text('ชุดเริ่มต้นร้านกาแฟ'), findsWidgets);

    await tester.pumpAndSettle();
    await tester.tap(find.text('🚀 สร้างร้านค้าทดลองทันที'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('พร้อมเปิดขายแล้ว'), findsOneWidget);
    expect(find.text('เอสเพรสโซ่'), findsOneWidget);
    expect(find.text('฿ 45'), findsOneWidget);
  });

  testWidgets('category selection refreshes available templates', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const BusinessOsApp());

    await tester.tap(find.widgetWithText(ChoiceChip, '🥭 ร้านผลไม้สด'));
    await tester.pumpAndSettle();

    expect(find.text('ร้านผลไม้สด'), findsWidgets);
    expect(find.text('แตงโม'), findsNothing);

    await tester.tap(find.text('🚀 สร้างร้านค้าทดลองทันที'));
    await tester.pumpAndSettle();

    expect(find.text('แตงโม'), findsOneWidget);
  });

  testWidgets('Dashboard button opens the dashboard screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const BusinessOsApp());

    await tester.tap(find.text('แดชบอร์ด'));
    await tester.pumpAndSettle();

    expect(find.text('ยังไม่มีข้อมูลร้านค้า'), findsOneWidget);
  });
}

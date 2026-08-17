import 'dart:io';

import 'package:business_os/src/core/database/local_store.dart';
import 'package:business_os/src/features/dashboard/presentation/dashboard_screen.dart';
import 'package:business_os/src/features/onboarding/data/onboarding_repository.dart';
import 'package:business_os/src/features/onboarding/data/template_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'business_os_dashboard_widget_test_',
    );
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('shows an empty state before the wizard has ever run', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));

    expect(find.text('ยังไม่มีข้อมูลร้านค้า'), findsOneWidget);
    expect(find.text('ไปยังตัวช่วยสร้างร้าน'), findsOneWidget);
  });

  testWidgets('shows real totals after the wizard has seeded data', (
    tester,
  ) async {
    const catalog = TemplateCatalog();
    const onboardingRepository = OnboardingRepository();
    final category = catalog.categories.firstWhere(
      (item) => item.id == 'coffee',
    );
    final template = catalog.templateById('coffee_starter')!;
    await onboardingRepository.applyTemplate(
      category: category,
      template: template,
    );

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    expect(find.text('ยังไม่มีข้อมูลร้านค้า'), findsNothing);
    expect(find.text('☕ ร้านกาแฟ'), findsOneWidget);
    expect(find.text('5'), findsOneWidget); // product count metric
    expect(find.textContaining('฿'), findsWidgets);
  });
}

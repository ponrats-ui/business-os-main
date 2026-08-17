import 'dart:io';

import 'package:business_os/src/core/database/local_store.dart';
import 'package:business_os/src/features/dashboard/data/dashboard_repository.dart';
import 'package:business_os/src/features/onboarding/data/onboarding_repository.dart';
import 'package:business_os/src/features/onboarding/data/template_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const catalog = TemplateCatalog();
  const onboardingRepository = OnboardingRepository();
  const dashboardRepository = DashboardRepository();
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'business_os_dashboard_test_',
    );
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('totals are all zero before the wizard has ever run', () {
    final totals = dashboardRepository.totals();

    expect(totals.hasProducts, isFalse);
    expect(totals.categoryCount, 0);
    expect(totals.productCount, 0);
    expect(totals.totalStockUnits, 0);
    expect(totals.inventoryCostValue, 0);
    expect(totals.inventoryRetailValue, 0);
    expect(totals.potentialProfit, 0);
    expect(totals.lowStockProducts, isEmpty);
  });

  test('totals reflect products and categories seeded by the wizard', () async {
    final category = catalog.categories.firstWhere(
      (item) => item.id == 'coffee',
    );
    final template = catalog.templateById('coffee_starter')!;
    await onboardingRepository.applyTemplate(
      category: category,
      template: template,
    );

    final totals = dashboardRepository.totals();

    expect(totals.hasProducts, isTrue);
    expect(totals.categoryCount, template.categories.length);
    expect(totals.productCount, template.products.length);

    final expectedStock = template.products.fold<int>(
      0,
      (sum, product) => sum + product.stock,
    );
    final expectedCost = template.products.fold<int>(
      0,
      (sum, product) => sum + product.cost * product.stock,
    );
    final expectedRetail = template.products.fold<int>(
      0,
      (sum, product) => sum + product.price * product.stock,
    );

    expect(totals.totalStockUnits, expectedStock);
    expect(totals.inventoryCostValue, expectedCost);
    expect(totals.inventoryRetailValue, expectedRetail);
    expect(totals.potentialProfit, expectedRetail - expectedCost);
    expect(totals.lowStockProducts, isEmpty); // every seed stock is > 10
  });

  test('businessCategoryName reflects the persisted profile', () async {
    expect(dashboardRepository.businessCategoryName(), isNull);

    final category = catalog.categories.firstWhere(
      (item) => item.id == 'fruit',
    );
    final template = catalog.templateById('fruit_daily')!;
    await onboardingRepository.applyTemplate(
      category: category,
      template: template,
    );

    expect(dashboardRepository.businessCategoryName(), '🥭 ร้านผลไม้สด');
  });

  test(
    'lowStockProducts surfaces items at/below the threshold, sorted ascending',
    () async {
      // Seeded directly through LocalStore (bypassing the wizard) to
      // construct a scenario with items below, at, and above the
      // low-stock threshold in a single category.
      final categoryId = await LocalStore.productCategoryBox.add({
        'name': 'Coffee',
      });
      await LocalStore.productBox.add({
        'categoryId': categoryId,
        'categoryName': 'Coffee',
        'name': 'Espresso',
        'unit': 'cup',
        'cost': 18,
        'price': 45,
        'stock': 3,
        'imageKeyword': 'espresso',
      });
      await LocalStore.productBox.add({
        'categoryId': categoryId,
        'categoryName': 'Coffee',
        'name': 'Latte',
        'unit': 'cup',
        'cost': 28,
        'price': 65,
        'stock': 10,
        'imageKeyword': 'latte',
      });
      await LocalStore.productBox.add({
        'categoryId': categoryId,
        'categoryName': 'Coffee',
        'name': 'Mocha',
        'unit': 'cup',
        'cost': 30,
        'price': 70,
        'stock': 50,
        'imageKeyword': 'mocha',
      });

      final totals = dashboardRepository.totals();

      expect(
        totals.lowStockProducts.map((product) => product.name),
        ['Espresso', 'Latte'],
      );
    },
  );
}

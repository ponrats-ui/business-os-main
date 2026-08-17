import 'dart:io';

import 'package:business_os/src/core/database/local_store.dart';
import 'package:business_os/src/features/onboarding/data/onboarding_repository.dart';
import 'package:business_os/src/features/onboarding/data/template_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const catalog = TemplateCatalog();
  const repository = OnboardingRepository();
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'business_os_repo_test_',
    );
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('currentProfile is null before the wizard has ever run', () {
    expect(repository.currentProfile(), isNull);
  });

  test('applyTemplate persists the selected business profile', () async {
    final category = catalog.categories.firstWhere(
      (item) => item.id == 'coffee',
    );
    final template = catalog.templateById('coffee_starter')!;

    await repository.applyTemplate(category: category, template: template);

    final profile = repository.currentProfile();
    expect(profile, isNotNull);
    expect(profile!.categoryId, 'coffee');
    expect(profile.templateId, 'coffee_starter');
  });

  test('applyTemplate seeds categories and products from the template', () async {
    final category = catalog.categories.firstWhere(
      (item) => item.id == 'coffee',
    );
    final template = catalog.templateById('coffee_starter')!;

    await repository.applyTemplate(category: category, template: template);

    expect(
      repository.categories().map((item) => item.name),
      containsAll(template.categories),
    );
    expect(repository.products(), hasLength(template.products.length));
    expect(
      repository.products().map((item) => item.name),
      contains('เอสเพรสโซ่'),
    );
  });

  test('applyTemplate replaces previously generated data on re-run', () async {
    final coffeeCategory = catalog.categories.firstWhere(
      (item) => item.id == 'coffee',
    );
    final coffeeTemplate = catalog.templateById('coffee_starter')!;
    await repository.applyTemplate(
      category: coffeeCategory,
      template: coffeeTemplate,
    );
    expect(repository.products(), hasLength(coffeeTemplate.products.length));

    final fruitCategory = catalog.categories.firstWhere(
      (item) => item.id == 'fruit',
    );
    final fruitTemplate = catalog.templateById('fruit_daily')!;
    await repository.applyTemplate(
      category: fruitCategory,
      template: fruitTemplate,
    );

    final products = repository.products();
    expect(products, hasLength(fruitTemplate.products.length));
    expect(
      products.every((product) => product.categoryName != 'Coffee'),
      isTrue,
    );
    expect(repository.currentProfile()!.categoryId, 'fruit');
  });

  test('applyTemplate on an empty template clears out old data', () async {
    final coffeeCategory = catalog.categories.firstWhere(
      (item) => item.id == 'coffee',
    );
    final coffeeTemplate = catalog.templateById('coffee_starter')!;
    await repository.applyTemplate(
      category: coffeeCategory,
      template: coffeeTemplate,
    );

    final emptyTemplate = catalog
        .templatesFor('other')
        .firstWhere((item) => item.id == 'empty_other');
    final otherCategory = catalog.categories.firstWhere(
      (item) => item.id == 'other',
    );
    await repository.applyTemplate(
      category: otherCategory,
      template: emptyTemplate,
    );

    expect(repository.products(), isEmpty);
    expect(repository.categories(), isEmpty);
  });
}

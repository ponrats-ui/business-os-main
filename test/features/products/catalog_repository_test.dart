import 'dart:io';

import 'package:business_os/src/core/database/local_store.dart';
import 'package:business_os/src/features/products/data/catalog_repository.dart';
import 'package:business_os/src/features/products/domain/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  const repository = CatalogRepository();

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('business_os_catalog_test_');
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('starts empty before any data is added', () {
    expect(repository.categories(), isEmpty);
    expect(repository.products(), isEmpty);
    expect(repository.productById(999), isNull);
  });

  test('adds and retrieves categories and products', () async {
    final catId = await repository.addCategory('เครื่องดื่ม');
    expect(catId, isNotNull);

    final categories = repository.categories();
    expect(categories.length, 1);
    expect(categories.first.name, 'เครื่องดื่ม');

    final prodId = await repository.addProduct(
      const Product(
        id: 0,
        categoryId: 1,
        categoryName: 'เครื่องดื่ม',
        name: 'ชาไทยเย็น',
        unit: 'แก้ว',
        cost: 15,
        price: 35,
        stock: 50,
        imageKeyword: 'tea',
      ),
    );

    final products = repository.products();
    expect(products.length, 1);
    expect(products.first.name, 'ชาไทยเย็น');
    expect(products.first.profit, 20);

    final retrieved = repository.productById(prodId);
    expect(retrieved?.name, 'ชาไทยเย็น');
  });

  test('updates product and updates stock', () async {
    final id = await repository.addProduct(
      const Product(
        id: 0,
        categoryName: 'กาแฟ',
        name: 'เอสเพรสโซ',
        unit: 'แก้ว',
        cost: 20,
        price: 50,
        stock: 100,
        imageKeyword: 'coffee',
      ),
    );

    await repository.updateStock(id, 85);
    final updated = repository.productById(id);
    expect(updated?.stock, 85);

    await repository.updateProduct(
      const Product(
        id: 0,
        categoryName: 'กาแฟ',
        name: 'เอสเพรสโซ (ร้อน)',
        unit: 'แก้ว',
        cost: 22,
        price: 55,
        stock: 85,
        imageKeyword: 'coffee',
      ).copyWith(id: id),
    );

    final updatedProduct = repository.productById(id);
    expect(updatedProduct?.name, 'เอสเพรสโซ (ร้อน)');
    expect(updatedProduct?.price, 55);
  });

  test('deletes product by id', () async {
    final id = await repository.addProduct(
      const Product(
        id: 0,
        categoryName: 'เบเกอรี่',
        name: 'ครัวซองต์',
        unit: 'ชิ้น',
        cost: 30,
        price: 65,
        stock: 20,
        imageKeyword: 'croissant',
      ),
    );

    expect(repository.products().length, 1);
    await repository.deleteProduct(id);
    expect(repository.products(), isEmpty);
  });

  test('seedFromTemplate replaces existing catalog data', () async {
    await repository.addCategory('หมวดเก่า');

    await repository.seedFromTemplate(
      categories: ['หมวด 1', 'หมวด 2'],
      products: [],
    );

    final categories = repository.categories();
    expect(categories.length, 2);
    expect(categories.map((c) => c.name), containsAll(['หมวด 1', 'หมวด 2']));
  });
}

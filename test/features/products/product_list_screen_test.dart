import 'dart:io';

import 'package:business_os/src/core/database/local_store.dart';
import 'package:business_os/src/features/products/data/catalog_repository.dart';
import 'package:business_os/src/features/products/domain/product.dart';
import 'package:business_os/src/features/products/presentation/product_form_dialog.dart';
import 'package:business_os/src/features/products/presentation/product_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  const repository = CatalogRepository();

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('business_os_product_ui_test_');
    await LocalStore.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await LocalStore.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('shows empty state and allows adding a new product', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: ProductListScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ยังไม่มีสินค้าในระบบ'), findsOneWidget);

    // Tap Add Product
    await tester.tap(find.text('เพิ่มสินค้าแรกของคุณ'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductFormDialog), findsOneWidget);

    // Fill form
    await tester.enterText(find.widgetWithText(TextFormField, 'ชื่อสินค้า *'), 'ชาเขียวนมสด');
    await tester.enterText(find.widgetWithText(TextFormField, 'ราคาขาย (บาท) *'), '45');
    await tester.enterText(find.widgetWithText(TextFormField, 'ราคาทุน (บาท)'), '20');
    await tester.enterText(find.widgetWithText(TextFormField, 'จำนวนสต็อก *'), '30');

    // Save
    await tester.ensureVisible(find.text('เพิ่มสินค้า'));
    await tester.tap(find.text('เพิ่มสินค้า'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    // Verify product is listed
    expect(find.text('ชาเขียวนมสด'), findsOneWidget);
    expect(find.textContaining('45'), findsWidgets);
    expect(find.textContaining('30'), findsWidgets);
  });

  testWidgets('filters products by search and category chip', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await repository.addCategory('เครื่องดื่ม');
    await repository.addCategory('เบเกอรี่');

    await repository.addProduct(
      const Product(
        id: 0,
        categoryName: 'เครื่องดื่ม',
        name: 'ชาดำเย็น',
        unit: 'แก้ว',
        cost: 10,
        price: 25,
        stock: 50,
        imageKeyword: 'tea',
      ),
    );

    await repository.addProduct(
      const Product(
        id: 0,
        categoryName: 'เบเกอรี่',
        name: 'เค้กช็อกโกแลต',
        unit: 'ชิ้น',
        cost: 35,
        price: 75,
        stock: 15,
        imageKeyword: 'cake',
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ProductListScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ชาดำเย็น'), findsOneWidget);
    expect(find.text('เค้กช็อกโกแลต'), findsOneWidget);

    // Filter by Category 'เบเกอรี่'
    await tester.tap(find.widgetWithText(FilterChip, 'เบเกอรี่'));
    await tester.pumpAndSettle();

    expect(find.text('เค้กช็อกโกแลต'), findsOneWidget);
    expect(find.text('ชาดำเย็น'), findsNothing);

    // Reset filter
    await tester.tap(find.widgetWithText(FilterChip, 'ทั้งหมด'));
    await tester.pumpAndSettle();
    expect(find.text('ชาดำเย็น'), findsOneWidget);

    // Search
    await tester.enterText(find.byType(SearchBar), 'ชาดำ');
    await tester.pumpAndSettle();

    expect(find.text('ชาดำเย็น'), findsOneWidget);
    expect(find.text('เค้กช็อกโกแลต'), findsNothing);
  });

  testWidgets('adjusts product stock and deletes product', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final id = await repository.addProduct(
      const Product(
        id: 0,
        categoryName: 'อาหาร',
        name: 'ข้าวกะเพราไก่',
        unit: 'จาน',
        cost: 30,
        price: 50,
        stock: 20,
        imageKeyword: 'food',
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ProductListScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ข้าวกะเพราไก่'), findsOneWidget);

    // Open popup menu
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Tap Adjust Stock
    await tester.tap(find.text('ปรับสต็อก'));
    await tester.pumpAndSettle();

    expect(find.text('ปรับจำนวนสต็อก'), findsOneWidget);

    // Click +10 quick chip
    await tester.tap(find.text('+10'));
    await tester.pumpAndSettle();

    // Save stock
    await tester.tap(find.text('บันทึกสต็อก'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(repository.productById(id)?.stock, 30);
    expect(find.textContaining('30 จาน'), findsOneWidget);

    // Delete product
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ลบสินค้า'));
    await tester.pumpAndSettle();

    expect(find.text('ยืนยันการลบสินค้า'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'ลบสินค้า'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(repository.products(), isEmpty);
    expect(find.text('ยังไม่มีสินค้าในระบบ'), findsOneWidget);
  });
}

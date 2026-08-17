import 'package:business_os/src/features/onboarding/data/template_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TemplateCatalog', () {
    const catalog = TemplateCatalog();

    test('includes the Sprint 0 business categories', () {
      final categoryNames = catalog.categories.map((category) => category.name);

      expect(categoryNames, contains('☕ ร้านกาแฟ'));
      expect(categoryNames, contains('🍳 ร้านอาหารตามสั่ง'));
      expect(categoryNames, contains('🍢 สตรีทฟู้ด'));
      expect(categoryNames, contains('🥭 ร้านผลไม้สด'));
      expect(categoryNames, contains('🏪 ร้านค้าอื่นๆ'));
    });

    test('adds Create Empty Store to every category', () {
      final templates = catalog.templatesFor('coffee');

      expect(
        templates.map((template) => template.name),
        contains('สร้างร้านเปล่า'),
      );
    });

    test('coffee starter seeds products and prices', () {
      final template = catalog.templateById('coffee_starter');

      expect(template, isNotNull);
      expect(template!.categories, containsAll(['กาแฟ', 'ชา', 'เบเกอรี่']));
      expect(
        template.products.map((product) => product.name),
        contains('เอสเพรสโซ่'),
      );
      expect(
        template.products.first.price,
        greaterThan(template.products.first.cost),
      );
    });

    test('street food templates include the new favorites', () {
      final madeToOrder = catalog.templateById('made-to-order');
      final friedChicken = catalog.templateById('fried-chicken');
      final teaCoffee = catalog.templateById('tea-coffee');
      final noodles = catalog.templateById('noodles');
      final khaoManGai = catalog.templateById('khao-man-gai');
      final fruitDessert = catalog.templateById('fruit-dessert');

      expect(madeToOrder, isNotNull);
      expect(friedChicken, isNotNull);
      expect(teaCoffee, isNotNull);
      expect(noodles, isNotNull);
      expect(khaoManGai, isNotNull);
      expect(fruitDessert, isNotNull);
      expect(madeToOrder!.products.map((p) => p.name), contains('กะเพราหมูกรอบ'));
      expect(friedChicken!.products.map((p) => p.name), contains('ไก่ทอดหาดใหญ่'));
      expect(teaCoffee!.products.map((p) => p.name), contains('ชานมไข่มุก'));
      expect(noodles!.products.map((p) => p.name), contains('ก๋วยเตี๋ยวเรือ'));
      expect(khaoManGai!.products.map((p) => p.name), contains('ข้าวมันไก่ต้ม'));
      expect(fruitDessert!.products.map((p) => p.name), contains('ข้าวเหนียวมะม่วง'));
    });
  });
}

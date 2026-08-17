import '../../../core/database/local_store.dart';
import '../../onboarding/domain/store_template.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';

/// Central repository managing product categories and products stored in [LocalStore].
///
/// Features such as Onboarding (Template Seeding), Product Management (CRUD),
/// POS (Catalog & Checkout), and Dashboard (Totals & Analytics) rely on this
/// repository as the single source of truth for catalog data.
class CatalogRepository {
  const CatalogRepository();

  /// Returns all stored product categories.
  List<ProductCategory> categories() {
    try {
      final box = LocalStore.productCategoryBox;
      return [
        for (final key in box.keys)
          if (box.get(key) != null)
            ProductCategory.fromMap(key as int, box.get(key)!),
      ];
    } on Exception catch (_) {
      return const [];
    }
  }

  /// Returns all stored products.
  List<Product> products() {
    try {
      final box = LocalStore.productBox;
      return [
        for (final key in box.keys)
          if (box.get(key) != null)
            Product.fromMap(key as int, box.get(key)!),
      ];
    } on Exception catch (_) {
      return const [];
    }
  }

  /// Returns a single product by its key [id], or `null` if not found.
  Product? productById(int id) {
    try {
      final map = LocalStore.productBox.get(id);
      if (map == null) return null;
      return Product.fromMap(id, map);
    } on Exception catch (_) {
      return null;
    }
  }

  /// Adds a new product category and returns the generated integer key.
  Future<int> addCategory(String name) async {
    final key = await LocalStore.productCategoryBox.add({'name': name});
    return key;
  }

  /// Adds a new product and returns the generated integer key.
  Future<int> addProduct(Product product) async {
    final key = await LocalStore.productBox.add(product.toMap());
    return key;
  }

  /// Updates an existing product.
  Future<void> updateProduct(Product product) async {
    await LocalStore.productBox.put(product.id, product.toMap());
  }

  /// Deletes a product by [id].
  Future<void> deleteProduct(int id) async {
    await LocalStore.productBox.delete(id);
  }

  /// Updates stock count for product with [id].
  Future<void> updateStock(int id, int newStock) async {
    final map = LocalStore.productBox.get(id);
    if (map == null) return;
    final updated = Map<String, dynamic>.from(map);
    updated['stock'] = newStock;
    await LocalStore.productBox.put(id, updated);
  }

  /// Clears existing categories & products and seeds new ones from template lists.
  Future<void> seedFromTemplate({
    required List<String> categories,
    required List<ProductSeed> products,
  }) async {
    await LocalStore.productCategoryBox.clear();
    await LocalStore.productBox.clear();

    final categoryIds = <String, int>{};
    for (final name in categories) {
      final id = await LocalStore.productCategoryBox.add({'name': name});
      categoryIds[name] = id;
    }

    for (final product in products) {
      final categoryId =
          categoryIds[product.category] ??
          await LocalStore.productCategoryBox.add({'name': product.category});
      categoryIds[product.category] = categoryId;

      await LocalStore.productBox.add({
        'categoryId': categoryId,
        'categoryName': product.category,
        'name': product.name,
        'unit': product.unit,
        'cost': product.cost,
        'price': product.price,
        'stock': product.stock,
        'imageKeyword': product.imageKeyword,
      });
    }
  }

  /// Clears all categories and products.
  Future<void> clearCatalog() async {
    await LocalStore.productCategoryBox.clear();
    await LocalStore.productBox.clear();
  }
}

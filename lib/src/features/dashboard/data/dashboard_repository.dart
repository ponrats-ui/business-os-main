import '../../onboarding/data/onboarding_repository.dart';
import '../../products/data/catalog_repository.dart';
import '../domain/dashboard_totals.dart';

/// Computes [DashboardTotals] directly from [CatalogRepository] and [OnboardingRepository].
class DashboardRepository {
  const DashboardRepository({
    this.catalogRepository = const CatalogRepository(),
    this.onboardingRepository = const OnboardingRepository(),
  });

  final CatalogRepository catalogRepository;
  final OnboardingRepository onboardingRepository;

  /// The business category name chosen in the wizard, or `null` if the
  /// wizard has never been completed on this device.
  String? businessCategoryName() =>
      onboardingRepository.currentProfile()?.categoryName;

  DashboardTotals totals() {
    final categories = catalogRepository.categories();
    final products = catalogRepository.products();

    if (products.isEmpty) {
      return DashboardTotals(
        categoryCount: categories.length,
        productCount: 0,
        totalStockUnits: 0,
        inventoryCostValue: 0,
        inventoryRetailValue: 0,
        potentialProfit: 0,
        lowStockProducts: const [],
      );
    }

    var totalStockUnits = 0;
    var inventoryCostValue = 0;
    var inventoryRetailValue = 0;
    for (final product in products) {
      totalStockUnits += product.stock;
      inventoryCostValue += product.cost * product.stock;
      inventoryRetailValue += product.price * product.stock;
    }

    final lowStockProducts =
        products
            .where(
              (product) => product.stock <= DashboardTotals.lowStockThreshold,
            )
            .toList()
          ..sort((a, b) => a.stock.compareTo(b.stock));

    return DashboardTotals(
      categoryCount: categories.length,
      productCount: products.length,
      totalStockUnits: totalStockUnits,
      inventoryCostValue: inventoryCostValue,
      inventoryRetailValue: inventoryRetailValue,
      potentialProfit: inventoryRetailValue - inventoryCostValue,
      lowStockProducts: lowStockProducts,
    );
  }
}

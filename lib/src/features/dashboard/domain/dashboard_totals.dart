import '../../products/domain/product.dart';

/// Aggregated, locally-computed totals shown on the Dashboard shell.
///
/// Every field is derived from data stored in the local catalog — there is no
/// network call and no mock data, per `docs/PROJECT_VISION.md` ("fast, local, and practical").
class DashboardTotals {
  const DashboardTotals({
    required this.categoryCount,
    required this.productCount,
    required this.totalStockUnits,
    required this.inventoryCostValue,
    required this.inventoryRetailValue,
    required this.potentialProfit,
    required this.lowStockProducts,
  });

  final int categoryCount;
  final int productCount;
  final int totalStockUnits;

  /// Sum of `cost * stock` across every product — what the current stock
  /// on hand cost to acquire.
  final int inventoryCostValue;

  /// Sum of `price * stock` across every product — what the current stock
  /// on hand would sell for if sold in full at list price.
  final int inventoryRetailValue;

  /// `inventoryRetailValue - inventoryCostValue`.
  final int potentialProfit;

  /// Products at or below [DashboardTotals.lowStockThreshold], sorted by
  /// stock ascending (lowest first).
  final List<Product> lowStockProducts;

  static const int lowStockThreshold = 10;

  bool get hasProducts => productCount > 0;

  static const DashboardTotals empty = DashboardTotals(
    categoryCount: 0,
    productCount: 0,
    totalStockUnits: 0,
    inventoryCostValue: 0,
    inventoryRetailValue: 0,
    potentialProfit: 0,
    lowStockProducts: [],
  );
}

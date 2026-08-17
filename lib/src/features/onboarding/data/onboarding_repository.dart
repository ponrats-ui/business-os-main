import 'package:flutter/foundation.dart';
import '../../../core/database/local_store.dart';
import '../../products/data/catalog_repository.dart';
import '../../products/domain/product.dart';
import '../../products/domain/product_category.dart';
import '../domain/business_category.dart';
import '../domain/store_template.dart';

export '../../products/domain/product.dart';
export '../../products/domain/product_category.dart';

/// The business category + template a user completed onboarding with,
/// as read back from the local store.
class PersistedBusinessProfile {
  const PersistedBusinessProfile({
    required this.categoryId,
    required this.categoryName,
    required this.templateId,
    required this.templateName,
    required this.createdAt,
  });

  final String categoryId;
  final String categoryName;
  final String templateId;
  final String templateName;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
    'categoryId': categoryId,
    'categoryName': categoryName,
    'templateId': templateId,
    'templateName': templateName,
    'createdAt': createdAt.toIso8601String(),
  };

  static PersistedBusinessProfile fromMap(Map map) {
    return PersistedBusinessProfile(
      categoryId: map['categoryId'] as String,
      categoryName: map['categoryName'] as String,
      templateId: map['templateId'] as String,
      templateName: map['templateName'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

/// Persists Category Wizard output (selected business category + template)
/// to the offline-first local store, and delegates product/category seeding
/// to [CatalogRepository].
class OnboardingRepository {
  const OnboardingRepository({
    this.catalogRepository = const CatalogRepository(),
  });

  final CatalogRepository catalogRepository;

  /// Saves [category]/[template] as the current business profile and seeds
  /// the local categories/products from the template.
  ///
  /// Re-running the wizard (choosing a different template, or the same one
  /// again) replaces the previously generated seed data rather than
  /// appending duplicates on top of it.
  Future<void> applyTemplate({
    required BusinessCategory category,
    required StoreTemplate template,
  }) async {
    debugPrint('OnboardingRepository: applyTemplate start (${template.id})');

    try {
      final profile = PersistedBusinessProfile(
        categoryId: category.id,
        categoryName: category.name,
        templateId: template.id,
        templateName: template.name,
        createdAt: DateTime.now(),
      );
      await LocalStore.businessProfileBox.put('current', profile.toMap());

      await catalogRepository.seedFromTemplate(
        categories: template.categories,
        products: template.products,
      );
    } on Exception catch (error) {
      debugPrint('OnboardingRepository: applyTemplate failed (${template.id}): $error');
      rethrow;
    }

    debugPrint('OnboardingRepository: applyTemplate end (${template.id})');
  }

  /// The most recently applied business profile, or `null` if the wizard
  /// has never been completed on this device.
  PersistedBusinessProfile? currentProfile() {
    try {
      final map = LocalStore.businessProfileBox.get('current');
      return map == null ? null : PersistedBusinessProfile.fromMap(map);
    } on Exception catch (_) {
      return null;
    }
  }

  /// Delegates to [CatalogRepository.categories].
  List<ProductCategory> categories() => catalogRepository.categories();

  /// Delegates to [CatalogRepository.products].
  List<Product> products() => catalogRepository.products();
}

import 'package:hive_flutter/hive_flutter.dart';

/// Thin wrapper around Hive that centralizes the offline-first local
/// storage boxes used across Business OS.
///
/// Feature repositories depend on [LocalStore] instead of talking to Hive
/// directly, per the Clean Architecture boundary in `docs/ARCHITECTURE.md`
/// ("Local database contracts will live in `core` before feature
/// repositories depend on them"). If Business OS later needs relational
/// queries (Phase 2+: Inventory, Purchase, Supplier, Accounting), this is
/// the only file that should need to change.
class LocalStore {
  LocalStore._();

  static const String businessProfileBoxName = 'business_profile_box';
  static const String productCategoryBoxName = 'product_category_box';
  static const String productBoxName = 'product_box';

  static bool _initialized = false;

  /// Opens every box Business OS needs. Safe to call more than once from
  /// app startup; subsequent calls are no-ops.
  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await _openBoxes();
    _initialized = true;
  }

  /// Same as [init] but points Hive at an explicit on-disk directory
  /// instead of the platform application-documents directory. Widget and
  /// unit tests use this because `Hive.initFlutter()` resolves its storage
  /// directory through the `path_provider` plugin, which isn't available
  /// in the plain `flutter test` VM environment.
  static Future<void> initForTesting(String path) async {
    if (_initialized) return;
    Hive.init(path);
    await _openBoxes();
    _initialized = true;
  }

  /// Closes and deletes all boxes from disk, and clears the initialized
  /// flag so a following [init]/[initForTesting] call reopens clean boxes.
  /// Intended for use in test `tearDown`.
  static Future<void> resetForTesting() async {
    if (!_initialized) return;

    await Future.wait([
      _closeBoxIfOpen(businessProfileBoxName),
      _closeBoxIfOpen(productCategoryBoxName),
      _closeBoxIfOpen(productBoxName),
    ]);
    await Hive.deleteFromDisk();
    _initialized = false;
  }

  static Future<void> _openBoxes() async {
    await Future.wait([
      _openBoxIfNeeded(businessProfileBoxName),
      _openBoxIfNeeded(productCategoryBoxName),
      _openBoxIfNeeded(productBoxName),
    ]);
  }

  static Future<void> _openBoxIfNeeded(String boxName) async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<Map>(boxName);
    }
  }

  static Future<void> _closeBoxIfOpen(String boxName) async {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box<Map>(boxName).close();
    }
  }

  static Box<Map> get businessProfileBox {
    if (!_initialized) {
      throw HiveError('LocalStore has not been initialized');
    }
    return Hive.box<Map>(businessProfileBoxName);
  }

  static Box<Map> get productCategoryBox {
    if (!_initialized) {
      throw HiveError('LocalStore has not been initialized');
    }
    return Hive.box<Map>(productCategoryBoxName);
  }

  static Box<Map> get productBox {
    if (!_initialized) {
      throw HiveError('LocalStore has not been initialized');
    }
    return Hive.box<Map>(productBoxName);
  }
}

/// A product category stored locally in Business OS.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  Map<String, dynamic> toMap() => {
    'name': name,
  };

  static ProductCategory fromMap(int id, Map map) {
    return ProductCategory(
      id: id,
      name: map['name'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductCategory &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Alias for backwards compatibility with earlier Sprint 1 code.
typedef PersistedProductCategory = ProductCategory;

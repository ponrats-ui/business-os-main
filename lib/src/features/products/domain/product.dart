/// A product stored locally in Business OS.
class Product {
  const Product({
    required this.id,
    this.categoryId,
    required this.categoryName,
    required this.name,
    required this.unit,
    required this.cost,
    required this.price,
    required this.stock,
    required this.imageKeyword,
  });

  final int id;
  final int? categoryId;
  final String categoryName;
  final String name;
  final String unit;
  final int cost;
  final int price;
  final int stock;
  final String imageKeyword;

  int get profit => price - cost;

  Product copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    String? name,
    String? unit,
    int? cost,
    int? price,
    int? stock,
    String? imageKeyword,
  }) {
    return Product(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      cost: cost ?? this.cost,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageKeyword: imageKeyword ?? this.imageKeyword,
    );
  }

  Map<String, dynamic> toMap() => {
    if (categoryId != null) 'categoryId': categoryId,
    'categoryName': categoryName,
    'name': name,
    'unit': unit,
    'cost': cost,
    'price': price,
    'stock': stock,
    'imageKeyword': imageKeyword,
  };

  static Product fromMap(int id, Map map) {
    return Product(
      id: id,
      categoryId: map['categoryId'] as int?,
      categoryName: map['categoryName'] as String,
      name: map['name'] as String,
      unit: map['unit'] as String,
      cost: (map['cost'] as num).toInt(),
      price: (map['price'] as num).toInt(),
      stock: (map['stock'] as num).toInt(),
      imageKeyword: map['imageKeyword'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          categoryName == other.categoryName &&
          cost == other.cost &&
          price == other.price &&
          stock == other.stock;

  @override
  int get hashCode => Object.hash(id, name, categoryName, cost, price, stock);
}

/// Alias for backwards compatibility with earlier Sprint 1 code.
typedef PersistedProduct = Product;

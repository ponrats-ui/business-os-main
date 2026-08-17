import 'package:flutter/material.dart';

import '../data/catalog_repository.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import 'product_form_dialog.dart';
import 'stock_adjustment_dialog.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    this.repository = const CatalogRepository(),
  });

  final CatalogRepository repository;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late List<Product> _products;
  late List<ProductCategory> _categories;
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _products = widget.repository.products();
      _categories = widget.repository.categories();
    });
  }

  List<Product> get _filteredProducts {
    return _products.where((p) {
      final matchesSearch = _searchQuery.trim().isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.categoryName.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == null ||
          p.categoryName == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> _openAddProduct() async {
    final result = await ProductFormDialog.show(
      context,
      repository: widget.repository,
    );
    if (result == true) {
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('เพิ่มสินค้าใหม่สำเร็จ'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _openEditProduct(Product product) async {
    final result = await ProductFormDialog.show(
      context,
      product: product,
      repository: widget.repository,
    );
    if (result == true) {
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('แก้ไข ${product.name} สำเร็จ'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _openStockAdjustment(Product product) async {
    final result = await StockAdjustmentDialog.show(
      context,
      product: product,
      repository: widget.repository,
    );
    if (result == true) {
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ปรับสต็อก ${product.name} สำเร็จ'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _confirmDeleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยืนยันการลบสินค้า'),
        content: Text('คุณต้องการลบ "${product.name}" ออกจากระบบใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('ลบสินค้า'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.repository.deleteProduct(product.id);
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ลบสินค้า "${product.name}" เรียบร้อยแล้ว'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('จัดการสินค้า'),
        actions: [
          IconButton(
            tooltip: 'รีเฟรช',
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddProduct,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มสินค้าใหม่'),
      ),
      body: SafeArea(
        child: _products.isEmpty
            ? _EmptyProductsState(
                onRefresh: _loadData,
                onAddProduct: _openAddProduct,
              )
            : Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: SearchBar(
                      hintText: 'ค้นหาชื่อสินค้าหรือหมวดหมู่...',
                      leading: const Icon(Icons.search),
                      trailing: _searchQuery.isNotEmpty
                          ? [
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              ),
                            ]
                          : null,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),

                  // Category Filter Chips
                  if (_categories.isNotEmpty)
                    SizedBox(
                      height: 48,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: const Text('ทั้งหมด'),
                              selected: _selectedCategory == null,
                              onSelected: (_) {
                                setState(() {
                                  _selectedCategory = null;
                                });
                              },
                            ),
                          ),
                          for (final cat in _categories)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(cat.name),
                                selected: _selectedCategory == cat.name,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = selected ? cat.name : null;
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                    ),

                  // Product Count & Summary Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'สินค้าทั้งหมด (${_filteredProducts.length} รายการ)',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                        ),
                        if (_selectedCategory != null)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedCategory = null;
                              });
                            },
                            child: const Text('ล้างตัวกรอง'),
                          ),
                      ],
                    ),
                  ),

                  // Product List
                  Expanded(
                    child: _filteredProducts.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off, size: 48, color: Colors.grey),
                                const SizedBox(height: 12),
                                Text(
                                  'ไม่พบสินค้าที่ตรงกับเงื่อนไข',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                            itemCount: _filteredProducts.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final product = _filteredProducts[index];
                              final isLowStock = product.stock <= 10;

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        child: Text(
                                          product.name.characters.first.toUpperCase(),
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    product.name,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: colors.secondaryContainer,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    product.categoryName,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: colors.onSecondaryContainer,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'ทุน ฿${product.cost} • ขาย ฿${product.price} (กำไร ฿${product.profit}/${product.unit})',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Icon(
                                                  isLowStock
                                                      ? Icons.warning_amber_rounded
                                                      : Icons.inventory_2_outlined,
                                                  size: 16,
                                                  color: isLowStock ? Colors.orange[800] : colors.primary,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'คงเหลือ ${product.stock} ${product.unit}',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                                                    color: isLowStock ? Colors.orange[800] : Colors.grey[800],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Actions
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_vert),
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _openEditProduct(product);
                                          } else if (value == 'stock') {
                                            _openStockAdjustment(product);
                                          } else if (value == 'delete') {
                                            _confirmDeleteProduct(product);
                                          }
                                        },
                                        itemBuilder: (ctx) => [
                                          const PopupMenuItem(
                                            value: 'stock',
                                            child: Row(
                                              children: [
                                                Icon(Icons.inventory_2_outlined, size: 20),
                                                SizedBox(width: 8),
                                                Text('ปรับสต็อก'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(Icons.edit_outlined, size: 20),
                                                SizedBox(width: 8),
                                                Text('แก้ไขข้อมูล'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                                SizedBox(width: 8),
                                                Text('ลบสินค้า', style: TextStyle(color: Colors.red)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _EmptyProductsState extends StatelessWidget {
  const _EmptyProductsState({
    required this.onRefresh,
    required this.onAddProduct,
  });

  final VoidCallback onRefresh;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'ยังไม่มีสินค้าในระบบ',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'คุณสามารถเริ่มต้นเพิ่มสินค้าตัวแรก หรือไปที่หน้า "ร้านค้า" เพื่อสร้างสินค้าสำเร็จรูปจากเทมเพลต',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onAddProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('เพิ่มสินค้าแรกของคุณ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

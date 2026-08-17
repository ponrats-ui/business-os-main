import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog_repository.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';

class ProductFormDialog extends StatefulWidget {
  const ProductFormDialog({
    super.key,
    this.product,
    this.repository = const CatalogRepository(),
  });

  final Product? product;
  final CatalogRepository repository;

  static Future<bool?> show(
    BuildContext context, {
    Product? product,
    CatalogRepository repository = const CatalogRepository(),
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => ProductFormDialog(
        product: product,
        repository: repository,
      ),
    );
  }

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _costController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _customCategoryController;

  late List<ProductCategory> _categories;
  String? _selectedCategoryName;
  bool _isCustomCategory = false;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;

    _nameController = TextEditingController(text: p?.name ?? '');
    _unitController = TextEditingController(text: p?.unit ?? 'ชิ้น');
    _costController = TextEditingController(text: p?.cost.toString() ?? '0');
    _priceController = TextEditingController(text: p?.price.toString() ?? '0');
    _stockController = TextEditingController(text: p?.stock.toString() ?? '10');
    _customCategoryController = TextEditingController();

    _categories = widget.repository.categories();

    if (p != null) {
      _selectedCategoryName = p.categoryName;
      if (!_categories.any((c) => c.name == p.categoryName)) {
        _isCustomCategory = true;
        _customCategoryController.text = p.categoryName;
      }
    } else {
      if (_categories.isNotEmpty) {
        _selectedCategoryName = _categories.first.name;
      } else {
        _isCustomCategory = true;
        _customCategoryController.text = 'ทั่วไป';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _costController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  int get _calculatedProfit {
    final price = int.tryParse(_priceController.text) ?? 0;
    final cost = int.tryParse(_costController.text) ?? 0;
    return price - cost;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final categoryName = _isCustomCategory
          ? _customCategoryController.text.trim()
          : (_selectedCategoryName ?? 'ทั่วไป');

      // If custom category is new, add it to category list
      if (_isCustomCategory && !_categories.any((c) => c.name == categoryName)) {
        await widget.repository.addCategory(categoryName);
      }

      final name = _nameController.text.trim();
      final unit = _unitController.text.trim();
      final cost = int.tryParse(_costController.text.trim()) ?? 0;
      final price = int.tryParse(_priceController.text.trim()) ?? 0;
      final stock = int.tryParse(_stockController.text.trim()) ?? 0;

      if (_isEditing) {
        final updated = widget.product!.copyWith(
          name: name,
          categoryName: categoryName,
          unit: unit,
          cost: cost,
          price: price,
          stock: stock,
        );
        await widget.repository.updateProduct(updated);
      } else {
        final newProduct = Product(
          id: 0,
          categoryName: categoryName,
          name: name,
          unit: unit,
          cost: cost,
          price: price,
          stock: stock,
          imageKeyword: '',
        );
        await widget.repository.addProduct(newProduct);
      }

      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาดในการบันทึก: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isEditing ? 'แก้ไขสินค้า' : 'เพิ่มสินค้าใหม่',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
                const Divider(height: 20),

                // Product Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'ชื่อสินค้า *',
                    hintText: 'เช่น ชาเขียวเย็น, ข้าวกะเพราหมูสับ',
                    prefixIcon: Icon(Icons.shopping_bag_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'กรุณากรอกชื่อสินค้า';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Category Selection
                Row(
                  children: [
                    Expanded(
                      child: _isCustomCategory
                          ? TextFormField(
                              controller: _customCategoryController,
                              decoration: const InputDecoration(
                                labelText: 'หมวดหมู่ใหม่ *',
                                hintText: 'ระบุชื่อหมวดหมู่',
                                prefixIcon: Icon(Icons.category_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'กรุณากรอกชื่อหมวดหมู่';
                                }
                                return null;
                              },
                            )
                          : DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: 'หมวดหมู่สินค้า *',
                                prefixIcon: Icon(Icons.category_outlined),
                              ),
                              initialValue: _selectedCategoryName,
                              items: _categories.map((cat) {
                                return DropdownMenuItem(
                                  value: cat.name,
                                  child: Text(cat.name),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedCategoryName = val;
                                });
                              },
                            ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _isCustomCategory = !_isCustomCategory;
                        });
                      },
                      icon: Icon(_isCustomCategory ? Icons.list : Icons.add),
                      label: Text(_isCustomCategory ? 'เลือกจากรายการ' : 'หมวดใหม่'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Unit & Stock
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _unitController,
                        decoration: const InputDecoration(
                          labelText: 'หน่วยนับ *',
                          hintText: 'ชิ้น, แก้ว, จาน, กก.',
                          prefixIcon: Icon(Icons.straighten),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'กรุณากรอกหน่วยนับ';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'จำนวนสต็อก *',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'กรุณากรอกจำนวน';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Cost & Price
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'ราคาทุน (บาท)',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'กรุณากรอกทุน';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'ราคาขาย (บาท) *',
                          prefixIcon: Icon(Icons.sell_outlined),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'กรุณากรอกราคา';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Live Profit Calculation Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.trending_up, color: colors.primary, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'กำไรที่คาดหวังต่อหน่วย:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Text(
                        '฿$_calculatedProfit',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _calculatedProfit >= 0 ? colors.primary : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                      child: const Text('ยกเลิก'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const Icon(Icons.hourglass_top, size: 16)
                          : const Icon(Icons.check),
                      label: Text(_isEditing ? 'บันทึกการแก้ไข' : 'เพิ่มสินค้า'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

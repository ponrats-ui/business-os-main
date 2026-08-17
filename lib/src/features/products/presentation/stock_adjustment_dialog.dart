import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog_repository.dart';
import '../domain/product.dart';

class StockAdjustmentDialog extends StatefulWidget {
  const StockAdjustmentDialog({
    super.key,
    required this.product,
    this.repository = const CatalogRepository(),
  });

  final Product product;
  final CatalogRepository repository;

  static Future<bool?> show(
    BuildContext context, {
    required Product product,
    CatalogRepository repository = const CatalogRepository(),
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => StockAdjustmentDialog(
        product: product,
        repository: repository,
      ),
    );
  }

  @override
  State<StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<StockAdjustmentDialog> {
  late int _currentStock;
  late final TextEditingController _stockController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _currentStock = widget.product.stock;
    _stockController = TextEditingController(text: _currentStock.toString());
  }

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  void _adjustBy(int delta) {
    setState(() {
      _currentStock = (_currentStock + delta).clamp(0, 999999);
      _stockController.text = _currentStock.toString();
    });
  }

  Future<void> _save() async {
    final parsed = int.tryParse(_stockController.text.trim());
    if (parsed == null || parsed < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกจำนวนสต็อกที่ถูกต้อง')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await widget.repository.updateStock(widget.product.id, parsed);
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
        SnackBar(content: Text('เกิดข้อผิดพลาดในการปรับสต็อก: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ปรับจำนวนสต็อก',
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
              const Divider(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Text(widget.product.name.characters.first.toUpperCase()),
                ),
                title: Text(
                  widget.product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${widget.product.categoryName} • หน่วย: ${widget.product.unit}',
                ),
              ),
              const SizedBox(height: 16),

              // Current Stock Input Field
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'จำนวนสต็อกคงเหลือ (${widget.product.unit})',
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => _adjustBy(-1),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => _adjustBy(1),
                  ),
                ),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null) {
                    _currentStock = parsed;
                  }
                },
              ),
              const SizedBox(height: 16),

              // Quick Adjustment Chips
              Text(
                'เพิ่ม/ลด สต็อกด่วน:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: const Text('+5'),
                    onPressed: () => _adjustBy(5),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: const Text('+10'),
                    onPressed: () => _adjustBy(10),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: const Text('+50'),
                    onPressed: () => _adjustBy(50),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.remove, size: 16),
                    label: const Text('-5'),
                    onPressed: () => _adjustBy(-5),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.remove, size: 16),
                    label: const Text('-10'),
                    onPressed: () => _adjustBy(-10),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Action Buttons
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
                        : const Icon(Icons.save),
                    label: const Text('บันทึกสต็อก'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

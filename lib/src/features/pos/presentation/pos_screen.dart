import 'package:flutter/material.dart';

import '../../products/data/catalog_repository.dart';
import '../../products/domain/product.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final CatalogRepository _catalogRepository = const CatalogRepository();
  late List<Product> _products;

  @override
  void initState() {
    super.initState();
    _products = _catalogRepository.products();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ขายหน้าร้าน (POS)'),
        actions: [
          IconButton(
            tooltip: 'รีเฟรชสินค้า',
            onPressed: () {
              setState(() {
                _products = _catalogRepository.products();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _products.isEmpty
            ? Center(
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.point_of_sale,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'ยังไม่มีสินค้าสำหรับขาย',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'กรุณาไปที่เมนู "ร้านค้า" เพื่อเลือกเทมเพลตและสร้างสินค้าเริ่มต้น',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 768;

                  return Row(
                    children: [
                      // Product Grid
                      Expanded(
                        flex: isWide ? 6 : 1,
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isWide ? 3 : 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.1,
                          ),
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final product = _products[index];
                            return Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('เพิ่ม ${product.name} (ระบบตะกร้าจะเปิดในสเต็ป 3)'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            child: Text(
                                              product.name.characters.first.toUpperCase(),
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          ),
                                          Text(
                                            'คงเหลือ ${product.stock}',
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '฿${product.price}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Cart preview (visible on wide screens)
                      if (isWide)
                        Container(
                          width: 320,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              left: BorderSide(color: Theme.of(context).dividerColor),
                            ),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'ตะกร้าสินค้า (Order Cart)',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const Divider(height: 24),
                              const Expanded(
                                child: Center(
                                  child: Text(
                                    'เลือกสินค้าเพื่อเริ่มคิดเงิน\n(ระบบคำนวณเต็มรูปแบบในสเต็ป 3)',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: null,
                                icon: const Icon(Icons.payment),
                                label: const Text('ชำระเงิน'),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

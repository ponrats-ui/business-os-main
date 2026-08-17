import 'package:flutter/material.dart';

import '../../../shared/widgets/metric_card.dart';
import '../../products/domain/product.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_totals.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static const DashboardRepository _repository = DashboardRepository();

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late DashboardTotals _totals = DashboardScreen._repository.totals();
  late String? _businessCategoryName = DashboardScreen._repository
      .businessCategoryName();

  void _refresh() {
    setState(() {
      _totals = DashboardScreen._repository.totals();
      _businessCategoryName = DashboardScreen._repository
          .businessCategoryName();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('แดชบอร์ด'),
        actions: [
          IconButton(
            tooltip: 'รีเฟรช',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: _totals.hasProducts
                  ? _DashboardContent(
                      totals: _totals,
                      businessCategoryName: _businessCategoryName,
                    )
                  : const _EmptyDashboard(),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.query_stats_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'ยังไม่มีข้อมูลร้านค้า',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'กรุณาใช้ตัวช่วยสร้างร้านค้าเพื่อสร้างตัวอย่างร้านค้าก่อนดูยอดรวมที่นี่',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('ไปยังตัวช่วยสร้างร้าน'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.totals,
    required this.businessCategoryName,
  });

  final DashboardTotals totals;
  final String? businessCategoryName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (businessCategoryName != null) ...[
          Text(
            businessCategoryName!,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 640;
            final cards = [
              MetricCard(
                label: 'หมวดหมู่',
                value: '${totals.categoryCount}',
                icon: Icons.category_outlined,
              ),
              MetricCard(
                label: 'สินค้า',
                value: '${totals.productCount}',
                icon: Icons.shopping_bag_outlined,
              ),
              MetricCard(
                label: 'สต็อกคงเหลือ',
                value: '${totals.totalStockUnits} หน่วย',
                icon: Icons.inventory_2_outlined,
              ),
              MetricCard(
                label: 'มูลค่าสินค้าคงคลัง',
                value: '฿ ${totals.inventoryCostValue}',
                icon: Icons.payments_outlined,
              ),
              MetricCard(
                label: 'มูลค่าราคาขาย',
                value: '฿ ${totals.inventoryRetailValue}',
                icon: Icons.storefront_outlined,
              ),
              MetricCard(
                label: 'กำไรที่คาดหวัง',
                value: '฿ ${totals.potentialProfit}',
                icon: Icons.trending_up,
              ),
            ];

            if (!isWide) {
              return Column(
                children: [
                  for (final card in cards) ...[
                    card,
                    const SizedBox(height: 8),
                  ],
                ],
              );
            }

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: (constraints.maxWidth - 24) / 3,
                    child: card,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        _LowStockCard(products: totals.lowStockProducts),
      ],
    );
  }
}

class _LowStockCard extends StatelessWidget {
  const _LowStockCard({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'สต็อกต่ำ (≤ ${DashboardTotals.lowStockThreshold} หน่วย)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (products.isEmpty)
              const Text('ยังไม่มีสินค้าที่สต็อกต่ำในขณะนี้')
            else
              for (final product in products)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: Text(product.name),
                  subtitle: Text(product.categoryName),
                  trailing: Text('${product.stock} ${product.unit}'),
                ),
          ],
        ),
      ),
    );
  }
}

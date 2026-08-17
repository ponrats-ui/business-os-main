import 'package:flutter/material.dart';

import '../../../shared/widgets/metric_card.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../data/onboarding_repository.dart';
import '../data/template_catalog.dart';
import '../domain/business_category.dart';
import '../domain/store_template.dart';

class CategoryWizardScreen extends StatefulWidget {
  const CategoryWizardScreen({super.key});

  @override
  State<CategoryWizardScreen> createState() => _CategoryWizardScreenState();
}

class _CategoryWizardScreenState extends State<CategoryWizardScreen> {
  final TemplateCatalog _catalog = const TemplateCatalog();
  final OnboardingRepository _repository = const OnboardingRepository();

  late BusinessCategory _selectedCategory = _catalog.categories.first;
  late StoreTemplate _selectedTemplate = _catalog
      .templatesFor(_selectedCategory.id)
      .first;
  late String _selectedTemplateId = _selectedTemplate.id;
  bool _previewCreated = false;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _restorePersistedSelection();
  }

  /// If the wizard was already completed on this device, reopen it showing
  /// the previously chosen category/template instead of resetting to
  /// Coffee Shop every launch.
  void _restorePersistedSelection() {
    final profile = _repository.currentProfile();
    if (profile == null) return;

    final category = _catalog.categories.firstWhere(
      (item) => item.id == profile.categoryId,
      orElse: () => _catalog.categories.first,
    );
    final templatesForCategory = _catalog.templatesFor(category.id);
    final template = templatesForCategory.firstWhere(
      (item) => item.id == profile.templateId,
      orElse: () => templatesForCategory.first,
    );

    // Called from initState(), before the first build: assign fields
    // directly instead of calling setState (there's nothing to rebuild yet,
    // the pending build already picks up these values).
    _selectedCategory = category;
    _selectedTemplate = template;
    _selectedTemplateId = template.id;
    _previewCreated = true;
  }

  void _selectCategory(BusinessCategory category) {
    setState(() {
      _selectedCategory = category;
      _selectedTemplate = _catalog.templatesFor(category.id).first;
      _selectedTemplateId = _selectedTemplate.id;
      _previewCreated = false;
      _saveError = null;
    });
  }

  void _handleTemplateChange(String templateId) {
    final template = _catalog.templateById(templateId);
    if (template == null || template.categoryId != _selectedCategory.id) return;

    setState(() {
      _selectedTemplateId = templateId;
      _selectedTemplate = template;
      _previewCreated = false;
      _saveError = null;
    });
  }

  void _selectTemplate(StoreTemplate template) {
    setState(() {
      _selectedTemplate = template;
      _selectedTemplateId = template.id;
      _previewCreated = false;
      _saveError = null;
    });
  }

  Future<void> _createPreview() async {
    setState(() {
      _isSaving = true;
      _saveError = null;
      _previewCreated = true;
    });

    try {
      await _repository.applyTemplate(
        category: _selectedCategory,
        template: _selectedTemplate,
      );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _previewCreated = true;
        _saveError = 'ไม่สามารถบันทึกร้านค้าทดลองได้ กรุณาลองใหม่อีกครั้ง';
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final templates = _catalog.templatesFor(_selectedCategory.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('บิซิเนส OS'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            },
            icon: const Icon(Icons.dashboard_outlined),
            label: const Text('แดชบอร์ด'),
          ),
          const SizedBox(width: 4),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.groups_2_outlined),
            label: const Text('พนักงาน'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 920;
            final content = [
              _CategoryStep(
                categories: _catalog.categories,
                selectedCategory: _selectedCategory,
                onSelected: _selectCategory,
              ),
              _TemplateStep(
                category: _selectedCategory,
                templates: templates,
                selectedTemplate: _selectedTemplate,
                selectedTemplateId: _selectedTemplateId,
                onSelected: _selectTemplate,
                onSelectedTemplateId: _handleTemplateChange,
              ),
              _StorePreviewStep(
                template: _selectedTemplate,
                previewCreated: _previewCreated,
                isSaving: _isSaving,
                errorMessage: _saveError,
                onCreatePreview: _createPreview,
              ),
            ];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: content[0]),
                            const SizedBox(width: 16),
                            Expanded(child: content[1]),
                            const SizedBox(width: 16),
                            Expanded(child: content[2]),
                          ],
                        )
                      : Column(
                          children: [
                            content[0],
                            const SizedBox(height: 16),
                            content[1],
                            const SizedBox(height: 16),
                            content[2],
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StepShell extends StatelessWidget {
  const _StepShell({
    required this.step,
    required this.title,
    required this.child,
  });

  final String step;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(step, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _CategoryStep extends StatelessWidget {
  const _CategoryStep({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<BusinessCategory> categories;
  final BusinessCategory selectedCategory;
  final ValueChanged<BusinessCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return _StepShell(
      step: 'หมวด 1',
      title: 'เลือกประเภทธุรกิจ/ร้านค้า',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final category in categories)
            ChoiceChip(
              avatar: Icon(category.icon, size: 18),
              label: Text(category.name),
              selected: category.id == selectedCategory.id,
              onSelected: (_) => onSelected(category),
            ),
        ],
      ),
    );
  }
}

class _TemplateStep extends StatelessWidget {
  const _TemplateStep({
    required this.category,
    required this.templates,
    required this.selectedTemplate,
    required this.selectedTemplateId,
    required this.onSelected,
    required this.onSelectedTemplateId,
  });

  final BusinessCategory category;
  final List<StoreTemplate> templates;
  final StoreTemplate selectedTemplate;
  final String selectedTemplateId;
  final ValueChanged<StoreTemplate> onSelected;
  final ValueChanged<String> onSelectedTemplateId;

  @override
  Widget build(BuildContext context) {
    return _StepShell(
      step: 'หมวด 2',
      title: 'เลือกเทมเพลตร้านค้าต้นแบบ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(category.description),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              isDense: true,
              decoration: const InputDecoration(
                labelText: 'รูปแบบร้านค้า',
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(overflow: TextOverflow.ellipsis),
              initialValue: selectedTemplateId,
              items: templates
                  .map(
                    (template) => DropdownMenuItem(
                      value: template.id,
                      child: Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (templateId) {
                if (templateId != null) {
                  onSelectedTemplateId(templateId);
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          for (final template in templates) ...[
            _TemplateTile(
              template: template,
              selected: template.id == selectedTemplate.id,
              onTap: () => onSelected(template),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final StoreTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? colors.primary : const Color(0xffdbe5e2),
            width: selected ? 2 : 1,
          ),
          color: selected
              ? colors.primaryContainer.withValues(alpha: 0.35)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              template.products.isEmpty
                  ? Icons.add_box_outlined
                  : Icons.inventory_2_outlined,
              color: colors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(template.description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StorePreviewStep extends StatelessWidget {
  const _StorePreviewStep({
    required this.template,
    required this.previewCreated,
    required this.isSaving,
    required this.errorMessage,
    required this.onCreatePreview,
  });

  final StoreTemplate template;
  final bool previewCreated;
  final bool isSaving;
  final String? errorMessage;
  final VoidCallback onCreatePreview;

  @override
  Widget build(BuildContext context) {
    final productCount = template.products.length;
    final averageProfit = productCount == 0
        ? 0
        : template.products
                  .map((product) => product.profit)
                  .reduce((left, right) => left + right) ~/
              productCount;

    return _StepShell(
      step: 'หมวด 3',
      title: 'เปิดใช้งานร้านค้า',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: isSaving ? null : onCreatePreview,
            icon: const Icon(Icons.auto_awesome_motion),
            label: Text(isSaving ? 'กำลังสร้าง...' : '🚀 สร้างร้านค้าทดลองทันที'),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: previewCreated
                ? Column(
                    key: const ValueKey('preview'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('พร้อมเปิดขายแล้ว'),
                      const SizedBox(height: 12),
                      MetricCard(
                        label: 'หมวดหมู่',
                        value: '${template.categories.length}',
                        icon: Icons.category_outlined,
                      ),
                      const SizedBox(height: 8),
                      MetricCard(
                        label: 'สินค้า',
                        value: '$productCount',
                        icon: Icons.shopping_bag_outlined,
                      ),
                      const SizedBox(height: 8),
                      MetricCard(
                        label: 'กำไรเฉลี่ย',
                        value: '฿ $averageProfit',
                        icon: Icons.trending_up,
                      ),
                      const SizedBox(height: 16),
                      if (template.categories.isNotEmpty) ...[
                        Text(
                          'หมวดหมู่',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: template.categories
                              .map(
                                (category) => Chip(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  label: Text(category),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      _ProductSeedList(products: template.products),
                    ],
                  )
                : const Text(
                    'ระบบจะสร้างหมวดหมู่ สินค้า ราคา หน่วย สต็อก และรายละเอียดร้านค้าให้พร้อมขายทันที',
                    key: ValueKey('placeholder'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProductSeedList extends StatelessWidget {
  const _ProductSeedList({required this.products});

  final List<ProductSeed> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Text(
        'ยังไม่มีสินค้าในร้าน ลองสร้างร้านเปล่าหรือเพิ่มสินค้าจากระบบจัดการสินค้า',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('รายการสินค้าเริ่มต้น', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final product in products)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              child: Text(product.name.characters.first.toUpperCase()),
            ),
            title: Text(product.name),
            subtitle: Text(
              '${product.category} / ${product.unit} / ${product.imageKeyword}',
            ),
            trailing: Text('฿ ${product.price}'),
          ),
      ],
    );
  }
}

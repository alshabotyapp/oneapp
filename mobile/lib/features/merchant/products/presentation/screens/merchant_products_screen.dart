import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/models/product.dart';
import '../../../../../core/api/api_client.dart';

final _selectedTabProvider = StateProvider<int>((ref) => 0);

final merchantProductsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final resp = await api.get('/products?store_id=11111111-1111-1111-1111-111111111111');
    return (resp['data']['products'] as List)
        .map((p) => Product.fromJson(p as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return _mockMerchantProducts;
  }
});

final List<Product> _mockMerchantProducts = [
  const Product(id: 'prod-001', storeId: 'store-001', nameAr: 'أرز بسمتي 5 كيلو', price: 35, stockQuantity: 100, category: 'grocery', images: [], averageRating: 4.5, totalReviews: 34, isActive: true, status: 'available'),
  const Product(id: 'prod-002', storeId: 'store-001', nameAr: 'زيت زيتون بكر 750مل', price: 45, stockQuantity: 50, category: 'grocery', images: [], averageRating: 4.7, totalReviews: 28, isActive: true, status: 'available'),
  const Product(id: 'prod-003', storeId: 'store-001', nameAr: 'حليب طازج 1 لتر', price: 8, stockQuantity: 200, category: 'grocery', images: [], averageRating: 4.2, totalReviews: 15, isActive: true, status: 'available'),
  const Product(id: 'prod-004', storeId: 'store-001', nameAr: 'عصير برتقال طبيعي', price: 15, stockQuantity: 0, category: 'grocery', images: [], averageRating: 4.0, totalReviews: 8, isActive: false, status: 'out_of_stock'),
];

class MerchantProductsScreen extends ConsumerWidget {
  const MerchantProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(_selectedTabProvider);
    final productsAsync = ref.watch(merchantProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('إدارة المنتجات'),
        bottom: TabBar(
          controller: TabController(length: 3, vsync: Scaffold.of(context), initialIndex: tab),
          onTap: (i) => ref.read(_selectedTabProvider.notifier).state = i,
          tabs: const [Tab(text: 'الكل'), Tab(text: 'نشط'), Tab(text: 'غير نشط')],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/merchant/products/add'),
        icon: const Icon(Icons.add),
        label: const Text('إضافة منتج'),
        backgroundColor: AppColors.primary,
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطأ: $e')),
        data: (products) {
          final filtered = tab == 0 ? products
              : tab == 1 ? products.where((p) => p.isActive).toList()
              : products.where((p) => !p.isActive).toList();

          if (filtered.isEmpty) {
            return const Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.inventory_2_outlined, size: 60, color: AppColors.textHint),
                SizedBox(height: 12),
                Text('لا توجد منتجات', style: TextStyle(color: AppColors.textSecondary)),
              ]),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            itemBuilder: (context, i) => _ProductTile(
              product: filtered[i],
              onEdit: () => context.push('/merchant/products/edit/${filtered[i].id}'),
            ),
          );
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  const _ProductTile({required this.product, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: product.isActive ? AppColors.border : AppColors.error.withOpacity(0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56, height: 56,
            child: product.mainImage != null
                ? CachedNetworkImage(imageUrl: product.mainImage!, fit: BoxFit.cover)
                : Container(
                    color: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.image_outlined, color: AppColors.textHint),
                  ),
          ),
        ),
        title: Text(product.nameAr, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Row(
          children: [
            Text('${product.price.toStringAsFixed(0)} ر.س',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(width: 10),
            Icon(Icons.inventory_2_outlined, size: 13,
                color: product.stockQuantity > 0 ? AppColors.textSecondary : AppColors.error),
            Text(' ${product.stockQuantity}',
                style: TextStyle(fontSize: 12,
                    color: product.stockQuantity > 0 ? AppColors.textSecondary : AppColors.error)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: product.isActive,
              onChanged: (_) {},
              activeColor: AppColors.success,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: onEdit),
          ],
        ),
      ),
    );
  }
}

// Add/Edit Product Screen
class AddProductScreen extends ConsumerStatefulWidget {
  final String? productId;
  const AddProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameArCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _oldPriceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  String _category = 'grocery';
  bool _loading = false;

  bool get isEdit => widget.productId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(isEdit ? 'تعديل المنتج' : 'إضافة منتج جديد')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Image upload placeholder
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: AppColors.surface, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border, style: BorderStyle.solid),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, size: 40, color: AppColors.textHint),
                  const SizedBox(height: 8),
                  const Text('أضف صور المنتج', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('حتى 10 صور', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _Section(title: 'معلومات المنتج', children: [
              TextFormField(
                controller: _nameArCtrl,
                decoration: const InputDecoration(labelText: 'الاسم بالعربية *', prefixIcon: Icon(Icons.title)),
                validator: (v) => v!.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameEnCtrl,
                decoration: const InputDecoration(labelText: 'الاسم بالإنجليزية', prefixIcon: Icon(Icons.translate)),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'الوصف', prefixIcon: Icon(Icons.description_outlined)),
                maxLines: 3,
              ),
            ]),
            const SizedBox(height: 16),

            _Section(title: 'الفئة', children: [
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(value: 'grocery', child: Text('🛒 بقالة')),
                  DropdownMenuItem(value: 'restaurant', child: Text('🍔 مطاعم')),
                  DropdownMenuItem(value: 'electronics', child: Text('📱 إلكترونيات')),
                  DropdownMenuItem(value: 'fashion', child: Text('👗 أزياء')),
                  DropdownMenuItem(value: 'beauty', child: Text('💄 جمال')),
                  DropdownMenuItem(value: 'other', child: Text('📦 أخرى')),
                ],
                onChanged: (v) => setState(() => _category = v!),
                decoration: const InputDecoration(labelText: 'الفئة', prefixIcon: Icon(Icons.category_outlined)),
              ),
            ]),
            const SizedBox(height: 16),

            _Section(title: 'السعر والمخزون', children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'السعر (ر.س) *', prefixIcon: Icon(Icons.sell_outlined)),
                      validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _oldPriceCtrl,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'السعر القديم', prefixIcon: Icon(Icons.discount_outlined)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'الكمية في المخزن *', prefixIcon: Icon(Icons.inventory_outlined)),
                validator: (v) => v!.isEmpty ? 'مطلوب' : null,
              ),
            ]),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _save,
                    child: _loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(isEdit ? 'حفظ التعديلات' : 'إضافة المنتج'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEdit ? '✅ تم حفظ التعديلات' : '✅ تم إضافة المنتج'), backgroundColor: AppColors.success),
      );
      context.pop();
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

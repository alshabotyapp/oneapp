import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_provider.dart';
import '../widgets/store_card.dart';
import '../widgets/category_chip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storesAsync = ref.watch(nearbyStoresProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final openOnly = ref.watch(filterOpenOnlyProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('OneApp', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(nearbyStoresProvider),
        child: CustomScrollView(
          slivers: [
            // Location bar
            SliverToBoxAdapter(
              child: _LocationBar(),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: _SearchBar(),
            ),

            // Categories
            SliverToBoxAdapter(
              child: categoriesAsync.when(
                data: (cats) => _CategoriesRow(
                  categories: cats,
                  selected: selectedCategory,
                  onSelect: (id) => ref
                      .read(selectedCategoryProvider.notifier)
                      .state = id == selectedCategory ? null : id,
                ),
                loading: () => const SizedBox(height: 60, child: Center(child: CircularProgressIndicator())),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),

            // Filter row
            SliverToBoxAdapter(
              child: _FilterRow(
                openOnly: openOnly,
                onOpenOnly: (v) => ref.read(filterOpenOnlyProvider.notifier).state = v,
              ),
            ),

            // Stores header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    storesAsync.when(
                      data: (stores) => Text('${stores.length} متجر قريب منك',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      loading: () => const Text('جارٍ التحميل...'),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('خريطة'),
                      onPressed: () => context.go('/map'),
                    ),
                  ],
                ),
              ),
            ),

            // Stores list
            storesAsync.when(
              data: (stores) => stores.isEmpty
                  ? const SliverToBoxAdapter(child: _EmptyState())
                  : SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: StoreCard(
                              store: stores[i],
                              onTap: () => context.push('/store/${stores[i].id}'),
                            ),
                          ),
                          childCount: stores.length,
                        ),
                      ),
                    ),
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: _StoreSkeleton(),
                  ),
                  childCount: 4,
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text('خطأ: $e',
                        style: const TextStyle(color: AppColors.error)),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _LocationBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('الرياض، المملكة العربية السعودية',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('تغيير', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {/* open search */},
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textHint),
            const SizedBox(width: 10),
            Text('ابحث عن متجر أو منتج...',
                style: TextStyle(color: AppColors.textHint, fontSize: 15)),
            const Spacer(),
            const Icon(Icons.tune, color: AppColors.textHint, size: 20),
          ],
        ),
      ),
    );
  }
}

class _CategoriesRow extends StatelessWidget {
  final List<Map<String, dynamic>> categories;
  final String? selected;
  final Function(String) onSelect;

  const _CategoriesRow(
      {required this.categories, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final cat = categories[i];
          return CategoryChip(
            icon: cat['icon'] as String,
            label: cat['name_ar'] as String,
            selected: selected == cat['id'],
            onTap: () => onSelect(cat['id'] as String),
          );
        },
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final bool openOnly;
  final Function(bool) onOpenOnly;
  const _FilterRow({required this.openOnly, required this.onOpenOnly});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          FilterChip(
            label: const Text('مفتوح الآن'),
            selected: openOnly,
            onSelected: onOpenOnly,
            avatar: Icon(Icons.circle, size: 8,
                color: openOnly ? AppColors.success : AppColors.textHint),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('توصيل مجاني'),
            selected: false,
            onSelected: (_) {},
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(48),
      child: Column(
        children: [
          Icon(Icons.store_outlined, size: 64, color: AppColors.textHint),
          SizedBox(height: 16),
          Text('لا توجد متاجر قريبة منك',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _StoreSkeleton extends StatelessWidget {
  const _StoreSkeleton();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 110,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
          ),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonLine(width: 0.6),
                  SizedBox(height: 8),
                  _SkeletonLine(width: 0.4),
                  SizedBox(height: 8),
                  _SkeletonLine(width: 0.8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  final double width;
  const _SkeletonLine({required this.width});
  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: width,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

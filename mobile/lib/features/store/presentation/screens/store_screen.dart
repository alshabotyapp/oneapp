import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/store.dart';
import '../../../home/presentation/providers/home_provider.dart';

class StoreScreen extends ConsumerWidget {
  final String storeId;
  const StoreScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(storeDetailProvider(storeId));

    return storeAsync.when(
      data: (store) => _StoreView(store: store),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('خطأ: $e')),
      ),
    );
  }
}

class _StoreView extends StatefulWidget {
  final Store store;
  const _StoreView({required this.store});
  @override
  State<_StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends State<_StoreView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: store.coverUrl != null
                  ? CachedNetworkImage(
                      imageUrl: store.coverUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          Container(color: AppColors.primary.withOpacity(0.3)),
                    )
                  : Container(
                      color: AppColors.primary.withOpacity(0.3),
                      child: Center(
                        child: Text(store.categoryEmoji,
                            style: const TextStyle(fontSize: 64)),
                      ),
                    ),
            ),
            actions: [
              IconButton(
                icon: Icon(_isFav ? Icons.favorite : Icons.favorite_border,
                    color: Colors.white),
                onPressed: () => setState(() => _isFav = !_isFav),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),

          // Store info card
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Logo
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 60,
                          height: 60,
                          child: store.logoUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: store.logoUrl!,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: AppColors.primary.withOpacity(0.1),
                                  child: Center(
                                    child: Text(store.categoryEmoji,
                                        style:
                                            const TextStyle(fontSize: 28)),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(store.nameAr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18)),
                                if (store.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified_rounded,
                                      size: 18, color: AppColors.primary),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 15, color: Color(0xFFF59E0B)),
                                Text(' ${store.averageRating}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text(' (${store.totalReviews} تقييم)',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Open/closed
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: store.isOpen
                              ? AppColors.success.withOpacity(0.12)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          store.isOpen ? 'مفتوح' : 'مغلق',
                          style: TextStyle(
                            color: store.isOpen
                                ? AppColors.success
                                : AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Info chips
                  Wrap(
                    spacing: 12,
                    children: [
                      _InfoItem(Icons.location_on_outlined,
                          store.distanceLabel, AppColors.textSecondary),
                      _InfoItem(Icons.access_time_outlined,
                          store.deliveryTimeLabel, AppColors.textSecondary),
                      _InfoItem(Icons.delivery_dining_outlined,
                          store.deliveryFeeLabel,
                          store.deliveryFee == 0
                              ? AppColors.success
                              : AppColors.textSecondary),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.phone_outlined, size: 18),
                          label: const Text('اتصال'),
                          onPressed: store.phone != null ? () {} : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.chat_outlined, size: 18),
                          label: const Text('واتساب'),
                          onPressed: store.whatsapp != null ? () {} : null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF25D366),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.directions_outlined, size: 18),
                          label: const Text('خريطة'),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Tabs
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabDelegate(
              TabBar(
                controller: _tabs,
                tabs: const [
                  Tab(text: 'المنتجات'),
                  Tab(text: 'عن المتجر'),
                  Tab(text: 'التقييمات'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _ProductsTab(store: store),
            _AboutTab(store: store),
            _ReviewsTab(store: store),
          ],
        ),
      ),
    );
  }
}

class _ProductsTab extends StatelessWidget {
  final Store store;
  const _ProductsTab({required this.store});

  // Mock products for the store
  static List<Map<String, dynamic>> _mockProducts(String storeId) => [
        {'id': 'p1', 'name': 'منتج 1', 'price': 25.0, 'old_price': 35.0, 'emoji': '🥛'},
        {'id': 'p2', 'name': 'منتج 2', 'price': 45.0, 'old_price': null, 'emoji': '🍎'},
        {'id': 'p3', 'name': 'منتج 3', 'price': 15.0, 'old_price': null, 'emoji': '🧃'},
        {'id': 'p4', 'name': 'منتج 4', 'price': 80.0, 'old_price': 100.0, 'emoji': '🍫'},
      ];

  @override
  Widget build(BuildContext context) {
    final products = _mockProducts(store.id);
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, i) => _ProductCard(product: products[i]),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image placeholder
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Center(
                child: Text(product['emoji'] as String,
                    style: const TextStyle(fontSize: 48)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('${(product['price'] as double).toStringAsFixed(0)} ر.س',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            fontSize: 14)),
                    if (product['old_price'] != null) ...[
                      const SizedBox(width: 6),
                      Text(
                          '${(product['old_price'] as double).toStringAsFixed(0)}',
                          style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textHint,
                              fontSize: 12)),
                    ],
                    const Spacer(),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add,
                          color: Colors.white, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  final Store store;
  const _AboutTab({required this.store});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (store.descriptionAr != null)
          _AboutSection('عن المتجر', store.descriptionAr!),
        _AboutSection('العنوان', store.addressAr),
        _AboutSection('وقت التوصيل',
            '${store.estimatedDeliveryTime} دقيقة تقريباً'),
        _AboutSection('الحد الأدنى للطلب',
            '${store.minimumOrder.toStringAsFixed(0)} ر.س'),
        _AboutSection('نطاق التوصيل', '${store.deliveryRadius} كم'),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  final String title;
  final String value;
  const _AboutSection(this.title, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  fontSize: 13)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final Store store;
  const _ReviewsTab({required this.store});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              Text(store.averageRating.toStringAsFixed(1),
                  style: const TextStyle(
                      fontSize: 48, fontWeight: FontWeight.bold)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return Icon(
                    i < store.averageRating.floor()
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 24,
                  );
                }),
              ),
              Text('${store.totalReviews} تقييم',
                  style: const TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Mock reviews
        ...[
          ('محمد أحمد', 5, 'خدمة ممتازة وسرعة في التوصيل 👍'),
          ('سارة محمد', 4, 'جيد جداً، سأطلب مرة أخرى'),
          ('خالد العلي', 5, 'أنصح الجميع بالطلب منه!'),
        ].map((r) => _ReviewItem(name: r.$1, rating: r.$2, comment: r.$3)),
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String name;
  final int rating;
  final String comment;
  const _ReviewItem(
      {required this.name, required this.rating, required this.comment});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withOpacity(0.15),
                child: Text(name[0],
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 14,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(comment,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoItem(this.icon, this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 13, color: color)),
      ],
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabDelegate(this.tabBar);
  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  Widget build(context, shrinkOffset, overlapsContent) =>
      Container(color: AppColors.surface, child: tabBar);
  @override
  bool shouldRebuild(_) => false;
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/theme/app_colors.dart';
import '../providers/merchant_provider.dart';

class MerchantHomeScreen extends ConsumerWidget {
  const MerchantHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeId = ref.watch(merchantStoreIdProvider);
    final analyticsAsync = ref.watch(merchantAnalyticsProvider(storeId));
    final ordersAsync = ref.watch(merchantOrdersProvider((storeId: storeId, status: 'pending')));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          // Switch to customer view
          IconButton(
            icon: const Icon(Icons.storefront_outlined),
            tooltip: 'عرض العميل',
            onPressed: () => context.go('/home'),
          ),
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(merchantAnalyticsProvider);
          ref.invalidate(merchantOrdersProvider);
        },
        child: analyticsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text('خطأ في تحميل البيانات')),
          data: (analytics) {
            final summary = analytics['summary'] as Map<String, dynamic>;
            final dailySales = analytics['daily_sales'] as List;
            final topProducts = analytics['top_products'] as List;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Welcome banner
                _WelcomeBanner(),
                const SizedBox(height: 16),

                // Stats cards
                _StatsGrid(summary: summary),
                const SizedBox(height: 16),

                // Quick actions
                _QuickActions(),
                const SizedBox(height: 16),

                // New orders alert
                ordersAsync.whenOrNull(data: (orders) => orders.isNotEmpty
                  ? _NewOrdersAlert(count: orders.length)
                  : null,
                ) ?? const SizedBox.shrink(),
                if (ordersAsync.value?.isNotEmpty == true) const SizedBox(height: 16),

                // Sales chart
                _SalesChart(dailySales: dailySales),
                const SizedBox(height: 16),

                // Top products
                _TopProducts(products: topProducts),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'صباح الخير' : hour < 17 ? 'مساء الخير' : 'مساء النور';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF1D4ED8)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$greeting 👋', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                const Text('سوبرماركت النور', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 8, color: Color(0xFF4ADE80)),
                      SizedBox(width: 5),
                      Text('المتجر مفتوح', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.store_rounded, size: 56, color: Colors.white24),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final Map<String, dynamic> summary;
  const _StatsGrid({required this.summary});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _StatCard(label: 'إجمالي الطلبات', value: '${summary['total_orders']}', icon: Icons.receipt_long, color: AppColors.primary),
        _StatCard(label: 'الإيرادات', value: '${(summary['total_revenue'] as num).toStringAsFixed(0)} ر.س', icon: Icons.attach_money, color: AppColors.success),
        _StatCard(label: 'متوسط الطلب', value: '${(summary['avg_order_value'] as num).toStringAsFixed(0)} ر.س', icon: Icons.trending_up, color: Colors.orange),
        _StatCard(label: 'تقييم المتجر', value: '4.5 ⭐', icon: Icons.star_rounded, color: const Color(0xFFF59E0B)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('الإجراءات السريعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _ActionBtn(icon: Icons.add_circle_outline, label: 'إضافة منتج', color: AppColors.primary, onTap: () => context.push('/merchant/products/add'))),
            const SizedBox(width: 10),
            Expanded(child: _ActionBtn(icon: Icons.receipt_long_outlined, label: 'الطلبات الجديدة', color: AppColors.success, onTap: () => context.go('/merchant/orders'))),
            const SizedBox(width: 10),
            Expanded(child: _ActionBtn(icon: Icons.bar_chart_outlined, label: 'التقارير', color: Colors.purple, onTap: () => context.go('/merchant/analytics'))),
          ],
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _NewOrdersAlert extends StatelessWidget {
  final int count;
  const _NewOrdersAlert({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: Colors.orange.shade100, shape: BoxShape.circle),
            child: const Icon(Icons.notifications_active, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count طلبات جديدة تنتظر تأكيدك!',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                const Text('اضغط لعرض الطلبات', style: TextStyle(fontSize: 12, color: Colors.orange)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.go('/merchant/orders'),
            child: const Text('عرض', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }
}

class _SalesChart extends StatelessWidget {
  final List dailySales;
  const _SalesChart({required this.dailySales});

  @override
  Widget build(BuildContext context) {
    final maxRevenue = dailySales.fold<double>(
        0, (m, d) => (d['revenue'] as num).toDouble() > m ? (d['revenue'] as num).toDouble() : m);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('المبيعات (7 أيام)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              Text(
                '${dailySales.fold<num>(0, (s, d) => s + (d['revenue'] as num)).toStringAsFixed(0)} ر.س',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: dailySales.asMap().entries.map((e) {
                final d = e.value;
                final revenue = (d['revenue'] as num).toDouble();
                final heightFactor = maxRevenue > 0 ? revenue / maxRevenue : 0.1;
                final date = (d['date'] as String).substring(8); // day only
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${revenue.toInt()}', style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: heightFactor.toDouble().clamp(0.05, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(date, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopProducts extends StatelessWidget {
  final List products;
  const _TopProducts({required this.products});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الأكثر مبيعاً', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          ...products.asMap().entries.map((e) {
            final idx = e.key;
            final p = e.value as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: idx == 0 ? const Color(0xFFFEF08A) : idx == 1 ? const Color(0xFFE5E7EB) : const Color(0xFFFED7AA),
                      shape: BoxShape.circle,
                    ),
                    child: Center(child: Text('${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(p['product_name'] as String, style: const TextStyle(fontWeight: FontWeight.w500))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${p['qty_sold']} مبيع', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text('${p['revenue']} ر.س', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

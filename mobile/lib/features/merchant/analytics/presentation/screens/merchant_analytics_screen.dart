import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../dashboard/presentation/providers/merchant_provider.dart';

final _periodProvider = StateProvider<int>((ref) => 7);

class MerchantAnalyticsScreen extends ConsumerWidget {
  const MerchantAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeId = ref.watch(merchantStoreIdProvider);
    final period = ref.watch(_periodProvider);
    final analyticsAsync = ref.watch(merchantAnalyticsProvider(storeId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('التقارير والإحصاءات'),
        actions: [
          PopupMenuButton<int>(
            initialValue: period,
            icon: const Icon(Icons.tune),
            onSelected: (v) => ref.read(_periodProvider.notifier).state = v,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 7, child: Text('آخر 7 أيام')),
              PopupMenuItem(value: 30, child: Text('آخر 30 يوم')),
              PopupMenuItem(value: 90, child: Text('آخر 3 أشهر')),
            ],
          ),
        ],
      ),
      body: analyticsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('خطأ في تحميل البيانات')),
        data: (analytics) {
          final summary = analytics['summary'] as Map<String, dynamic>;
          final dailySales = analytics['daily_sales'] as List;
          final ordersByStatus = analytics['orders_by_status'] as List;
          final topProducts = analytics['top_products'] as List;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Period selector chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [7, 30, 90].map((p) {
                    final selected = p == period;
                    return GestureDetector(
                      onTap: () => ref.read(_periodProvider.notifier).state = p,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                        ),
                        child: Text(
                          p == 7 ? '7 أيام' : p == 30 ? '30 يوم' : '3 أشهر',
                          style: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // KPI cards
              _KpiCards(summary: summary),
              const SizedBox(height: 16),

              // Revenue chart
              _RevenueChart(dailySales: dailySales),
              const SizedBox(height: 16),

              // Orders by status
              _OrdersStatusChart(ordersByStatus: ordersByStatus),
              const SizedBox(height: 16),

              // Top products table
              _TopProductsTable(products: topProducts),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _KpiCards extends StatelessWidget {
  final Map<String, dynamic> summary;
  const _KpiCards({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _KpiCard(
              label: 'إجمالي الإيرادات',
              value: '${(summary['total_revenue'] as num).toStringAsFixed(0)}',
              unit: 'ر.س',
              icon: Icons.monetization_on_outlined,
              color: AppColors.success,
              trend: '+12%',
            )),
            const SizedBox(width: 12),
            Expanded(child: _KpiCard(
              label: 'عدد الطلبات',
              value: '${summary['total_orders']}',
              unit: 'طلب',
              icon: Icons.shopping_bag_outlined,
              color: AppColors.primary,
              trend: '+8%',
            )),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _KpiCard(
              label: 'متوسط الطلب',
              value: '${(summary['avg_order_value'] as num).toStringAsFixed(0)}',
              unit: 'ر.س',
              icon: Icons.trending_up,
              color: Colors.purple,
              trend: '+3%',
            )),
            const SizedBox(width: 12),
            Expanded(child: _KpiCard(
              label: 'معدل الإلغاء',
              value: '10',
              unit: '%',
              icon: Icons.cancel_outlined,
              color: AppColors.error,
              trend: '-2%',
              trendPositive: true,
            )),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label, value, unit, trend;
  final IconData icon;
  final Color color;
  final bool trendPositive;
  const _KpiCard({required this.label, required this.value, required this.unit, required this.icon, required this.color, required this.trend, this.trendPositive = false});

  @override
  Widget build(BuildContext context) {
    final isGood = trendPositive ? !trend.startsWith('-') : trend.startsWith('+');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isGood ? AppColors.success.withOpacity(0.12) : AppColors.error.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(trend, style: TextStyle(fontSize: 11, color: isGood ? AppColors.success : AppColors.error, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RichText(text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              TextSpan(text: value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              TextSpan(text: ' $unit', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            ],
          )),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _RevenueChart extends StatelessWidget {
  final List dailySales;
  const _RevenueChart({required this.dailySales});

  @override
  Widget build(BuildContext context) {
    final maxRevenue = dailySales.fold<double>(0, (m, d) => (d['revenue'] as num).toDouble() > m ? (d['revenue'] as num).toDouble() : m);
    final total = dailySales.fold<num>(0, (s, d) => s + (d['revenue'] as num));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('الإيرادات اليومية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              Text('${total.toStringAsFixed(0)} ر.س', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: dailySales.asMap().entries.map((e) {
                final d = e.value;
                final revenue = (d['revenue'] as num).toDouble();
                final h = maxRevenue > 0 ? (revenue / maxRevenue).clamp(0.05, 1.0) : 0.05;
                final date = (d['date'] as String).substring(8);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${revenue.toInt()}', style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                        const SizedBox(height: 3),
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: h,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                                  colors: [AppColors.primary, Color(0xFF3B82F6)],
                                ),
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

class _OrdersStatusChart extends StatelessWidget {
  final List ordersByStatus;
  const _OrdersStatusChart({required this.ordersByStatus});

  @override
  Widget build(BuildContext context) {
    final total = ordersByStatus.fold<int>(0, (s, d) => s + (d['count'] as int));
    final statusColors = {
      'delivered': AppColors.success,
      'pending': Colors.orange,
      'cancelled': AppColors.error,
      'confirmed': AppColors.primary,
      'preparing': Colors.blue,
    };
    final statusLabels = {'delivered': 'مُوصَّل', 'pending': 'في الانتظار', 'cancelled': 'ملغي', 'confirmed': 'مؤكد', 'preparing': 'يُحضَّر'};

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الطلبات حسب الحالة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 16),
          ...ordersByStatus.map((d) {
            final status = d['status'] as String;
            final count = d['count'] as int;
            final pct = total > 0 ? count / total : 0.0;
            final color = statusColors[status] ?? AppColors.textSecondary;
            final label = statusLabels[status] ?? status;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(width: 70, child: Text(label, style: const TextStyle(fontSize: 13))),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 10,
                        backgroundColor: AppColors.background,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('$count', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TopProductsTable extends StatelessWidget {
  final List products;
  const _TopProductsTable({required this.products});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('أفضل المنتجات مبيعاً', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {0: FixedColumnWidth(30), 1: FlexColumnWidth(), 2: FixedColumnWidth(60), 3: FixedColumnWidth(80)},
            children: [
              TableRow(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                children: ['#', 'المنتج', 'المبيعات', 'الإيراد'].map((h) =>
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(h, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)))
                ).toList(),
              ),
              ...products.asMap().entries.map((e) {
                final idx = e.key;
                final p = e.value as Map<String, dynamic>;
                return TableRow(children: [
                  Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text('${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary))),
                  Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(p['product_name'] as String, style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text('${p['qty_sold']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13))),
                  Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text('${p['revenue']} ر.س', style: const TextStyle(fontSize: 12))),
                ]);
              }),
            ],
          ),
        ],
      ),
    );
  }
}

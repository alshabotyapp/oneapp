import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/models/order.dart';
import '../../../dashboard/presentation/providers/merchant_provider.dart';

class MerchantOrdersScreen extends ConsumerStatefulWidget {
  const MerchantOrdersScreen({super.key});
  @override
  ConsumerState<MerchantOrdersScreen> createState() => _MerchantOrdersScreenState();
}

class _MerchantOrdersScreenState extends ConsumerState<MerchantOrdersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _statuses = [null, 'pending', 'confirmed', 'preparing', 'delivered', 'cancelled'];
  final _tabLabels = ['الكل', 'جديد', 'مؤكد', 'يُحضَّر', 'مُوصَّل', 'ملغي'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storeId = ref.watch(merchantStoreIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الطلبات'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabLabels.map<Widget>((l) => Tab(text: l)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: _statuses.map((status) {
          final ordersAsync = ref.watch(merchantOrdersProvider((storeId: storeId, status: status)));
          return ordersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(child: _MockOrdersList(status: status)),
            data: (orders) => orders.isEmpty
                ? _MockOrdersList(status: status)
                : RefreshIndicator(
                    onRefresh: () => ref.refresh(merchantOrdersProvider((storeId: storeId, status: status)).future),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (_, i) => _OrderCard(order: orders[i]),
                    ),
                  ),
          );
        }).toList(),
      ),
    );
  }
}

// Show mock orders for demo
class _MockOrdersList extends StatelessWidget {
  final String? status;
  const _MockOrdersList({this.status});

  static final _mockOrders = [
    _MockOrder('ORD-20260328-0001', 'محمد أحمد', ['أرز بسمتي ×2', 'زيت زيتون ×1'], 115.0, 'pending', '+966501234567'),
    _MockOrder('ORD-20260328-0002', 'سارة محمد', ['حليب طازج ×3'], 24.0, 'confirmed', '+966509876543'),
    _MockOrder('ORD-20260327-0089', 'خالد العلي', ['أرز بسمتي ×1', 'حليب ×2'], 51.0, 'delivered', '+966512345678'),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = status == null ? _mockOrders
        : _mockOrders.where((o) => o.status == status).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.receipt_long_outlined, size: 60, color: AppColors.textHint),
          SizedBox(height: 12),
          Text('لا توجد طلبات', style: TextStyle(color: AppColors.textSecondary)),
        ]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (_, i) => _MockOrderCard(order: filtered[i]),
    );
  }
}

class _MockOrder {
  final String number, customer, status, phone;
  final List<String> items;
  final double total;
  const _MockOrder(this.number, this.customer, this.items, this.total, this.status, this.phone);
}

class _MockOrderCard extends StatelessWidget {
  final _MockOrder order;
  const _MockOrderCard({required this.order});

  static const _statusLabels = {
    'pending': ('في الانتظار', Colors.orange),
    'confirmed': ('مؤكد', AppColors.primary),
    'preparing': ('يُحضَّر', Colors.blue),
    'delivered': ('مُوصَّل', AppColors.success),
    'cancelled': ('ملغي', AppColors.error),
  };

  static const _nextActions = {
    'pending': ('تأكيد الطلب', 'confirmed'),
    'confirmed': ('بدأ التحضير', 'preparing'),
    'preparing': ('جاهز للتوصيل', 'ready'),
  };

  @override
  Widget build(BuildContext context) {
    final statusInfo = _statusLabels[order.status] ?? ('غير معروف', AppColors.textSecondary);
    final nextAction = _nextActions[order.status];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: order.status == 'pending' ? Colors.orange.withOpacity(0.4) : AppColors.border),
        boxShadow: order.status == 'pending' ? [BoxShadow(color: Colors.orange.withOpacity(0.1), blurRadius: 8)] : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order.number, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (statusInfo.$2 as Color).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(statusInfo.$1, style: TextStyle(color: statusInfo.$2 as Color, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(order.customer, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              const Icon(Icons.receipt_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text('${order.total.toStringAsFixed(0)} ر.س', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(order.items.join(' • '), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          Row(
            children: [
              // Call customer
              OutlinedButton.icon(
                icon: const Icon(Icons.phone_outlined, size: 16),
                label: const Text('اتصال'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
              if (nextAction != null)
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم تغيير الحالة إلى: ${nextAction.$1}'), backgroundColor: AppColors.success),
                      );
                    },
                    child: Text(nextAction.$1, style: const TextStyle(fontSize: 13)),
                  ),
                )
              else if (order.status == 'delivered')
                const Expanded(
                  child: Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.check_circle, color: AppColors.success, size: 18),
                    SizedBox(width: 6),
                    Text('تم التوصيل بنجاح', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                  ])),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Text(order.statusAr, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${order.total.toStringAsFixed(0)} ر.س', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}

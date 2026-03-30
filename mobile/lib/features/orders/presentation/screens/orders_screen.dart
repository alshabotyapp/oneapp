import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/order.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('طلباتي')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('خطأ في تحميل الطلبات')),
        data: (orders) => orders.isEmpty
            ? const _EmptyOrders()
            : RefreshIndicator(
                onRefresh: () => ref.refresh(ordersProvider.future),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, i) => _OrderCard(
                    order: orders[i],
                    onTap: () => context.push('/order/${orders[i].id}'),
                  ),
                ),
              ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(order.statusAr, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (order.items.isNotEmpty) ...[
              Text(
                order.items.map((i) => '${i.productName} ×${i.quantity}').join(' • '),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                const Icon(Icons.receipt_outlined, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${order.total.toStringAsFixed(0)} ر.س', style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(
                  _formatDate(order.createdAt),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_left, size: 18, color: AppColors.textHint),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return AppColors.primary;
      case 'preparing': return Colors.blue;
      case 'ready': return Colors.purple;
      case 'out_for_delivery': return Colors.teal;
      case 'delivered': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.textSecondary;
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));
    return orderAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(appBar: AppBar(), body: const Center(child: Text('خطأ'))),
      data: (order) => _OrderDetailView(order: order),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  final Order order;
  const _OrderDetailView({required this.order});

  static const _statuses = [
    ('pending', '📝', 'تم الاستلام'),
    ('confirmed', '✅', 'تم التأكيد'),
    ('preparing', '👨‍🍳', 'جارٍ التحضير'),
    ('ready', '📦', 'جاهز'),
    ('out_for_delivery', '🛵', 'في الطريق'),
    ('delivered', '🏠', 'تم التوصيل'),
  ];

  int get _currentStatusIndex {
    for (int i = 0; i < _statuses.length; i++) {
      if (_statuses[i].$1 == order.status) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final statusIdx = _currentStatusIndex;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(order.orderNumber)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status card
          if (order.status != 'cancelled' && order.status != 'refunded')
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تتبع طلبك', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 16),
                  ..._statuses.asMap().entries.map((e) {
                    final idx = e.key;
                    final s = e.value;
                    final done = idx <= statusIdx;
                    final active = idx == statusIdx;
                    return Row(
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done ? AppColors.primary : AppColors.background,
                                border: Border.all(color: done ? AppColors.primary : AppColors.border, width: 2),
                              ),
                              child: Center(child: Text(s.$2, style: const TextStyle(fontSize: 14))),
                            ),
                            if (idx < _statuses.length - 1)
                              Container(width: 2, height: 24, color: idx < statusIdx ? AppColors.primary : AppColors.border),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Text(
                            s.$3,
                            style: TextStyle(
                              fontWeight: active ? FontWeight.bold : FontWeight.normal,
                              color: done ? AppColors.textPrimary : AppColors.textHint,
                              fontSize: active ? 15 : 14,
                            ),
                          ),
                        ),
                        if (active) ...[
                          const SizedBox(width: 8),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 24),
                            child: _PulsingDot(),
                          ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cancel_outlined, color: AppColors.error),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('تم إلغاء الطلب', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                      if (order.cancellationReason != null)
                        Text(order.cancellationReason!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  )),
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Items
          _InfoCard(
            title: '📦 المنتجات',
            child: Column(
              children: order.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text('${item.productName} × ${item.quantity}', style: const TextStyle(fontSize: 14))),
                    Text('${item.subtotal.toStringAsFixed(0)} ر.س', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Payment summary
          _InfoCard(
            title: '💰 الفاتورة',
            child: Column(
              children: [
                _Row('المجموع الفرعي', '${order.subtotal.toStringAsFixed(0)} ر.س'),
                _Row('رسوم التوصيل', '${order.deliveryFee.toStringAsFixed(0)} ر.س'),
                if (order.discount > 0) _Row('خصم', '-${order.discount.toStringAsFixed(0)} ر.س', color: AppColors.success),
                const Divider(height: 16),
                _Row('الإجمالي', '${order.total.toStringAsFixed(0)} ر.س', bold: true),
                _Row('طريقة الدفع', _paymentLabel(order.paymentMethod)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Delivery address
          _InfoCard(
            title: '📍 عنوان التوصيل',
            child: Text(
              order.deliveryAddress['full_address']?.toString() ?? 'غير محدد',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _paymentLabel(String method) {
    const map = {'cash': 'الدفع عند الاستلام', 'card': 'بطاقة بنكية', 'wallet': 'محفظة'};
    return map[method] ?? method;
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoCard({required this.title, required this.child});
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
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final bool bold;
  final Color? color;
  const _Row(this.label, this.value, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const Spacer(),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: color, fontSize: bold ? 15 : 13)),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatelessWidget {
  const _PulsingDot();
  @override
  Widget build(BuildContext context) {
    return Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle));
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 80, color: AppColors.textHint),
          const SizedBox(height: 16),
          const Text('لا توجد طلبات بعد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ابدأ تسوقك الآن!', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => context.go('/home'), child: const Text('تسوّق الآن')),
        ],
      ),
    );
  }
}

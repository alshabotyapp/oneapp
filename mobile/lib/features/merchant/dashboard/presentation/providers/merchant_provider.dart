import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/api/api_client.dart';
import '../../../../../core/models/order.dart';

// Default mock store ID for demo
const _mockStoreId = '11111111-1111-1111-1111-111111111111';
final merchantStoreIdProvider = StateProvider<String>((ref) => _mockStoreId);

// Analytics
final merchantAnalyticsProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, storeId) async {
  final api = ref.watch(apiClientProvider);
  try {
    final resp = await api.get('/stores/$storeId/analytics?period=7');
    return resp['data'] as Map<String, dynamic>;
  } catch (_) {
    return _mockAnalytics;
  }
});

// Store orders
final merchantOrdersProvider = FutureProvider.autoDispose.family<List<Order>, ({String storeId, String? status})>((ref, args) async {
  final api = ref.watch(apiClientProvider);
  try {
    final params = <String, dynamic>{};
    if (args.status != null) params['status'] = args.status;
    final resp = await api.get('/stores/${args.storeId}/orders', params: params);
    return (resp['data']['orders'] as List)
        .map((o) => Order.fromJson(o as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return _mockOrders;
  }
});

// Mock data for demo
final _mockAnalytics = {
  'summary': {'total_orders': 47, 'total_revenue': 4230.0, 'avg_order_value': 89.9},
  'daily_sales': [
    {'date': '2026-03-22', 'orders': 5, 'revenue': 450},
    {'date': '2026-03-23', 'orders': 7, 'revenue': 620},
    {'date': '2026-03-24', 'orders': 6, 'revenue': 540},
    {'date': '2026-03-25', 'orders': 8, 'revenue': 710},
    {'date': '2026-03-26', 'orders': 9, 'revenue': 810},
    {'date': '2026-03-27', 'orders': 6, 'revenue': 530},
    {'date': '2026-03-28', 'orders': 6, 'revenue': 570},
  ],
  'orders_by_status': [
    {'status': 'delivered', 'count': 38},
    {'status': 'pending', 'count': 4},
    {'status': 'cancelled', 'count': 5},
  ],
  'top_products': [
    {'product_name': 'أرز بسمتي 5 كيلو', 'qty_sold': 45, 'revenue': 1575},
    {'product_name': 'زيت زيتون', 'qty_sold': 28, 'revenue': 1260},
    {'product_name': 'حليب طازج', 'qty_sold': 95, 'revenue': 760},
  ],
};

final List<Order> _mockOrders = [];

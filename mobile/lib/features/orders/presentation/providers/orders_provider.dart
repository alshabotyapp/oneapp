import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/models/order.dart';

final ordersProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final resp = await api.get('/orders');
    final orders = (resp['data']['orders'] as List)
        .map((o) => Order.fromJson(o as Map<String, dynamic>))
        .toList();
    return orders;
  } catch (_) {
    return [];
  }
});

final orderDetailProvider = FutureProvider.autoDispose.family<Order, String>((ref, id) async {
  final api = ref.watch(apiClientProvider);
  final resp = await api.get('/orders/$id');
  return Order.fromJson(resp['data'] as Map<String, dynamic>);
});

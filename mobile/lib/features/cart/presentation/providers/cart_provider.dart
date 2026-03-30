import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/models/cart.dart';

class CartNotifier extends StateNotifier<AsyncValue<Cart>> {
  final ApiClient _api;

  CartNotifier(this._api) : super(const AsyncValue.data(Cart.empty())) {
    fetchCart();
  }

  Future<void> fetchCart() async {
    state = const AsyncValue.loading();
    try {
      final resp = await _api.get('/cart');
      state = AsyncValue.data(Cart.fromJson(resp['data'] as Map<String, dynamic>));
    } catch (e) {
      state = AsyncValue.data(const Cart.empty());
    }
  }

  Future<String?> addItem(String productId, {int quantity = 1}) async {
    try {
      final resp = await _api.post('/cart/items', data: {
        'product_id': productId,
        'quantity': quantity,
      });
      state = AsyncValue.data(Cart.fromJson(resp['data'] as Map<String, dynamic>));
      return null; // success
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('MIXED_STORE_CART')) return 'سلتك تحتوي منتجات من متجر آخر. افرغ السلة أولاً';
      if (msg.contains('INSUFFICIENT_STOCK')) return 'الكمية المطلوبة غير متوفرة';
      return 'لم نتمكن من إضافة المنتج';
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    try {
      final resp = await _api.put('/cart/items/$productId', data: {'quantity': quantity});
      state = AsyncValue.data(Cart.fromJson(resp['data'] as Map<String, dynamic>));
    } catch (_) {}
  }

  Future<void> removeItem(String productId) async {
    try {
      final resp = await _api.delete('/cart/items/$productId');
      state = AsyncValue.data(Cart.fromJson(resp['data'] as Map<String, dynamic>));
    } catch (_) {}
  }

  Future<void> clearCart() async {
    try {
      await _api.delete('/cart');
      state = const AsyncValue.data(Cart.empty());
    } catch (_) {
      state = const AsyncValue.data(Cart.empty());
    }
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, AsyncValue<Cart>>(
  (ref) => CartNotifier(ref.watch(apiClientProvider)),
);

// Cart item count for badge
final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).whenOrNull(data: (c) => c.itemCount) ?? 0;
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/cart.dart';
import '../providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('سلة التسوق'),
        actions: [
          cartAsync.whenOrNull(data: (cart) => cart.isEmpty ? null :
            TextButton.icon(
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('إفراغ'),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () => _confirmClear(context, ref),
            ),
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: cartAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('خطأ في تحميل السلة')),
        data: (cart) => cart.isEmpty
            ? const _EmptyCart()
            : Column(
                children: [
                  // Store info banner
                  if (cart.storeName != null)
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.store_outlined, color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Text(cart.storeName!, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Text('${cart.itemCount} منتج', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),

                  // Items
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: cart.items.length,
                      itemBuilder: (context, i) => _CartItemCard(
                        item: cart.items[i],
                        onIncrease: () => ref.read(cartProvider.notifier)
                            .updateQuantity(cart.items[i].productId, cart.items[i].quantity + 1),
                        onDecrease: () {
                          if (cart.items[i].quantity <= 1) {
                            ref.read(cartProvider.notifier).removeItem(cart.items[i].productId);
                          } else {
                            ref.read(cartProvider.notifier)
                                .updateQuantity(cart.items[i].productId, cart.items[i].quantity - 1);
                          }
                        },
                        onRemove: () => ref.read(cartProvider.notifier).removeItem(cart.items[i].productId),
                      ),
                    ),
                  ),

                  // Summary + checkout
                  _CartSummary(cart: cart),
                ],
              ),
      ),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إفراغ السلة'),
        content: const Text('هل تريد إزالة جميع المنتجات من السلة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('إفراغ'),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 72,
              height: 72,
              child: item.productImage != null
                  ? CachedNetworkImage(imageUrl: item.productImage!, fit: BoxFit.cover)
                  : Container(color: AppColors.background, child: const Icon(Icons.image_outlined, size: 30, color: AppColors.textHint)),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Text('${item.unitPrice.toStringAsFixed(0)} ر.س',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // Quantity + remove
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: onRemove,
                child: const Icon(Icons.close, size: 18, color: AppColors.textHint),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _QtyBtn(icon: Icons.remove, onTap: onDecrease),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  _QtyBtn(icon: Icons.add, onTap: onIncrease, filled: true),
                ],
              ),
              const SizedBox(height: 4),
              Text('${item.subtotal.toStringAsFixed(0)} ر.س',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;
  const _QtyBtn({required this.icon, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: filled ? null : Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 16, color: filled ? Colors.white : AppColors.textPrimary),
      ),
    );
  }
}

class _CartSummary extends ConsumerWidget {
  final Cart cart;
  const _CartSummary({required this.cart});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: Column(
        children: [
          Row(children: [
            const Text('المجموع الفرعي'),
            const Spacer(),
            Text('${cart.subtotal.toStringAsFixed(0)} ر.س', style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.push('/checkout'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: Text('إتمام الطلب (${cart.subtotal.toStringAsFixed(0)} ر.س)',
                  style: const TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.textHint),
          const SizedBox(height: 16),
          const Text('سلتك فارغة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('أضف منتجات من المتاجر القريبة', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            child: const Text('تسوّق الآن'),
          ),
        ],
      ),
    );
  }
}

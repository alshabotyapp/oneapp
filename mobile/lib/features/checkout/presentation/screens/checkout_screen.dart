import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController(text: 'Test User');
  final _phoneCtrl = TextEditingController(text: '+966501234567');
  final _addressCtrl = TextEditingController(text: 'شارع الملك فهد، حي العليا');
  final _notesCtrl = TextEditingController();
  String _paymentMethod = 'cash';
  bool _loading = false;
  int _currentStep = 0;

  final _steps = ['العنوان', 'الدفع', 'تأكيد'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final cart = ref.read(cartProvider).value;
    if (cart == null || cart.isEmpty) {
      setState(() => _loading = false);
      return;
    }

    try {
      // Simulate order creation (in real app: call /api/v1/orders)
      await Future.delayed(const Duration(seconds: 1));

      // Clear cart
      await ref.read(cartProvider.notifier).clearCart();

      if (mounted) {
        context.go('/orders');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم تقديم طلبك بنجاح!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartProvider);
    final cart = cartAsync.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Step indicator
            _StepIndicator(steps: _steps, current: _currentStep),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Address section
                    _SectionCard(
                      title: '📍 عنوان التوصيل',
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'الاسم الكامل', prefixIcon: Icon(Icons.person_outline)),
                            validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneCtrl,
                            decoration: const InputDecoration(labelText: 'رقم الجوال', prefixIcon: Icon(Icons.phone_outlined)),
                            validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressCtrl,
                            decoration: const InputDecoration(labelText: 'العنوان التفصيلي', prefixIcon: Icon(Icons.location_on_outlined)),
                            maxLines: 2,
                            validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Payment section
                    _SectionCard(
                      title: '💳 طريقة الدفع',
                      child: Column(
                        children: [
                          _PaymentOption(value: 'cash', label: 'الدفع عند الاستلام', icon: Icons.money, selected: _paymentMethod, onSelect: (v) => setState(() => _paymentMethod = v)),
                          _PaymentOption(value: 'card', label: 'بطاقة بنكية', icon: Icons.credit_card_outlined, selected: _paymentMethod, onSelect: (v) => setState(() => _paymentMethod = v)),
                          _PaymentOption(value: 'wallet', label: 'محفظة إلكترونية', icon: Icons.account_balance_wallet_outlined, selected: _paymentMethod, onSelect: (v) => setState(() => _paymentMethod = v)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Notes section
                    _SectionCard(
                      title: '📝 ملاحظات (اختياري)',
                      child: TextFormField(
                        controller: _notesCtrl,
                        decoration: const InputDecoration(
                          hintText: 'أي تعليمات خاصة للتوصيل...',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Order summary
                    if (cart != null && !cart.isEmpty)
                      _SectionCard(
                        title: '🧾 ملخص الطلب',
                        child: Column(
                          children: [
                            ...cart.items.map((item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(child: Text('${item.productName} × ${item.quantity}', style: const TextStyle(fontSize: 14))),
                                  Text('${item.subtotal.toStringAsFixed(0)} ر.س', style: const TextStyle(fontWeight: FontWeight.w600)),
                                ],
                              ),
                            )),
                            const Divider(height: 20),
                            _SummaryRow('المجموع الفرعي', '${cart.subtotal.toStringAsFixed(0)} ر.س'),
                            const _SummaryRow('رسوم التوصيل', '10 ر.س'),
                            const Divider(height: 20),
                            Row(
                              children: [
                                const Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const Spacer(),
                                Text('${(cart.subtotal + 10).toStringAsFixed(0)} ر.س',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _loading ? null : _placeOrder,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              backgroundColor: AppColors.success,
            ),
            child: _loading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 20),
                      SizedBox(width: 8),
                      Text('تأكيد الطلب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final List<String> steps;
  final int current;
  const _StepIndicator({required this.steps, required this.current});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(child: Container(height: 2, color: i ~/ 2 < current ? AppColors.primary : AppColors.border));
          }
          final idx = i ~/ 2;
          final done = idx < current;
          final active = idx == current;
          return Column(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done || active ? AppColors.primary : AppColors.background,
                  border: Border.all(color: done || active ? AppColors.primary : AppColors.border, width: 2),
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text('${idx + 1}', style: TextStyle(color: active ? Colors.white : AppColors.textHint, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 4),
              Text(steps[idx], style: TextStyle(fontSize: 11, color: active ? AppColors.primary : AppColors.textSecondary)),
            ],
          );
        }),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});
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
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String value, label, selected;
  final IconData icon;
  final Function(String) onSelect;
  const _PaymentOption({required this.value, required this.label, required this.icon, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onSelect(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1),
          color: isSelected ? AppColors.primary.withOpacity(0.05) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            const Spacer(),
            if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value),
        ],
      ),
    );
  }
}

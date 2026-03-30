import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final merchantTabProvider = StateProvider<int>((ref) => 0);

class MerchantMainScreen extends ConsumerWidget {
  final Widget child;
  const MerchantMainScreen({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    if (loc.startsWith('/merchant/home')) return 0;
    if (loc.startsWith('/merchant/products')) return 1;
    if (loc.startsWith('/merchant/orders')) return 2;
    if (loc.startsWith('/merchant/analytics')) return 3;
    if (loc.startsWith('/merchant/settings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex(context),
        onTap: (i) {
          switch (i) {
            case 0: context.go('/merchant/home'); break;
            case 1: context.go('/merchant/products'); break;
            case 2: context.go('/merchant/orders'); break;
            case 3: context.go('/merchant/analytics'); break;
            case 4: context.go('/merchant/settings'); break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'لوحة التحكم'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'المنتجات'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'الطلبات'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: 'التقارير'),
          BottomNavigationBarItem(icon: Icon(Icons.store_outlined), activeIcon: Icon(Icons.store), label: 'متجري'),
        ],
      ),
    );
  }
}

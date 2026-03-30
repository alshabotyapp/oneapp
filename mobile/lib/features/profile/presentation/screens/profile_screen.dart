import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        children: [
          // Avatar header
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: Text(
                    user?['full_name'] != null ? (user!['full_name'] as String)[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 36, color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?['full_name'] as String? ?? 'المستخدم',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  user?['email'] as String? ?? '',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user?['role'] == 'merchant' ? '🏪 تاجر' : '👤 عميل',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Menu items
          _MenuSection(
            title: 'حسابي',
            items: [
              _MenuItem(icon: Icons.person_outline, label: 'تعديل الملف الشخصي', onTap: () {}),
              _MenuItem(icon: Icons.location_on_outlined, label: 'عناويني', onTap: () {}),
              _MenuItem(icon: Icons.favorite_border, label: 'المفضلة', onTap: () {}),
              _MenuItem(icon: Icons.receipt_long_outlined, label: 'طلباتي', onTap: () => context.go('/orders')),
            ],
          ),
          const SizedBox(height: 12),

          _MenuSection(
            title: 'الإعدادات',
            items: [
              _MenuItem(icon: Icons.notifications_outlined, label: 'الإشعارات', onTap: () {}),
              _MenuItem(icon: Icons.language_outlined, label: 'اللغة', trailing: const Text('عربي', style: TextStyle(color: AppColors.textSecondary)), onTap: () {}),
              _MenuItem(icon: Icons.security_outlined, label: 'الأمان', onTap: () {}),
            ],
          ),
          const SizedBox(height: 12),

          _MenuSection(
            title: 'المساعدة',
            items: [
              _MenuItem(icon: Icons.help_outline, label: 'الدعم الفني', onTap: () {}),
              _MenuItem(icon: Icons.info_outline, label: 'عن التطبيق', onTap: () {
                showAboutDialog(context: context, applicationName: 'OneApp', applicationVersion: '1.0.0');
              }),
            ],
          ),
          const SizedBox(height: 12),

          // Switch to merchant
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.store_outlined),
              label: const Text('لوحة تحكم التاجر', style: TextStyle(fontSize: 15)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => context.go('/merchant/home'),
            ),
          ),
          const SizedBox(height: 8),

          // Logout
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: AppColors.error),
              label: const Text('تسجيل الخروج', style: TextStyle(color: AppColors.error, fontSize: 15)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/auth/login');
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          ...items.map((item) => _MenuTile(item: item)),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, this.trailing, required this.onTap});
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(item.icon, color: AppColors.textSecondary),
      title: Text(item.label),
      trailing: item.trailing ?? const Icon(Icons.chevron_left, color: AppColors.textHint),
      onTap: item.onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';

class MerchantStoreSettingsScreen extends StatefulWidget {
  const MerchantStoreSettingsScreen({super.key});
  @override
  State<MerchantStoreSettingsScreen> createState() => _State();
}

class _State extends State<MerchantStoreSettingsScreen> {
  bool _isOpen = true;
  double _deliveryFee = 10;
  double _minOrder = 20;
  int _deliveryRadius = 5;
  int _deliveryTime = 30;

  static const _days = ['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];
  final Map<String, bool> _openDays = {for (var d in ['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت']) d: true, 'الأحد': false};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('إعدادات المتجر'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.save_outlined),
            label: const Text('حفظ'),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ تم حفظ الإعدادات'), backgroundColor: AppColors.success),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Store status
          _Card(
            title: '🏪 حالة المتجر',
            child: Row(
              children: [
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('المتجر مفتوح للطلبات', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('يمكن للعملاء إتمام طلباتهم', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                )),
                Switch(
                  value: _isOpen,
                  onChanged: (v) => setState(() => _isOpen = v),
                  activeColor: AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Delivery settings
          _Card(
            title: '🛵 إعدادات التوصيل',
            child: Column(
              children: [
                _SliderRow(
                  label: 'رسوم التوصيل',
                  value: _deliveryFee,
                  unit: 'ر.س',
                  min: 0, max: 50,
                  onChanged: (v) => setState(() => _deliveryFee = v),
                ),
                const Divider(height: 24),
                _SliderRow(
                  label: 'الحد الأدنى للطلب',
                  value: _minOrder,
                  unit: 'ر.س',
                  min: 0, max: 200,
                  onChanged: (v) => setState(() => _minOrder = v),
                ),
                const Divider(height: 24),
                _SliderRow(
                  label: 'نطاق التوصيل',
                  value: _deliveryRadius.toDouble(),
                  unit: 'كم',
                  min: 1, max: 20,
                  divisions: 19,
                  onChanged: (v) => setState(() => _deliveryRadius = v.round()),
                ),
                const Divider(height: 24),
                _SliderRow(
                  label: 'وقت التوصيل المتوقع',
                  value: _deliveryTime.toDouble(),
                  unit: 'دقيقة',
                  min: 10, max: 120,
                  divisions: 11,
                  onChanged: (v) => setState(() => _deliveryTime = v.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Business hours
          _Card(
            title: '🕐 ساعات العمل',
            child: Column(
              children: _days.map((day) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(width: 80, child: Text(day, style: const TextStyle(fontSize: 14))),
                    Switch(
                      value: _openDays[day] ?? false,
                      onChanged: (v) => setState(() => _openDays[day] = v),
                      activeColor: AppColors.success,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    const Spacer(),
                    if (_openDays[day] == true) ...[
                      _TimeChip('09:00'),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('—', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                      _TimeChip('22:00'),
                    ] else
                      const Text('مغلق', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Store info
          _Card(
            title: '📝 معلومات المتجر',
            child: Column(
              children: [
                TextFormField(
                  initialValue: 'سوبرماركت النور',
                  decoration: const InputDecoration(labelText: 'اسم المتجر (عربي)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: 'Al Noor Supermarket',
                  decoration: const InputDecoration(labelText: 'Store Name (English)'),
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: '+966501234567',
                  decoration: const InputDecoration(labelText: 'رقم التواصل', prefixIcon: Icon(Icons.phone_outlined)),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label, unit;
  final double value, min, max;
  final int? divisions;
  final Function(double) onChanged;
  const _SliderRow({required this.label, required this.value, required this.unit, required this.min, required this.max, this.divisions, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 14)),
            const Spacer(),
            Text('${value.round()} $unit', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
        Slider(value: value, min: min, max: max, divisions: divisions, onChanged: onChanged, activeColor: AppColors.primary),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String time;
  const _TimeChip(this.time);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(time, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
    );
  }
}

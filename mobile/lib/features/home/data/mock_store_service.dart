import 'dart:math';
import '../../../core/models/store.dart';
import 'store_service_interface.dart';

/// 🟡 MOCK DATA — Replace with RealStoreService when API key is ready
/// To switch: change provider in shared/providers/app_providers.dart
class MockStoreService implements StoreServiceInterface {
  static final List<Store> _stores = [
    const Store(
      id: 'store-001',
      nameAr: 'سوبرماركت النور',
      nameEn: 'Al Noor Supermarket',
      slug: 'al-noor-supermarket',
      descriptionAr: 'سوبرماركت متكامل بأسعار مناسبة',
      descriptionEn: 'Full-service supermarket with affordable prices',
      logoUrl: 'https://picsum.photos/seed/store1/200/200',
      coverUrl: 'https://picsum.photos/seed/store1cover/800/400',
      category: 'grocery',
      latitude: 24.7136,
      longitude: 46.6753,
      addressAr: 'شارع الأمير محمد، الرياض',
      addressEn: 'Prince Mohammed St, Riyadh',
      city: 'Riyadh',
      phone: '+966501234567',
      whatsapp: '+966501234567',
      isActive: true,
      isVerified: true,
      isOpen: true,
      minimumOrder: 20,
      deliveryFee: 10,
      deliveryRadius: 5,
      estimatedDeliveryTime: 30,
      averageRating: 4.5,
      totalReviews: 128,
      totalOrders: 1540,
      distanceKm: 0.8,
      subscriptionPlan: 'premium',
    ),
    const Store(
      id: 'store-002',
      nameAr: 'مطعم الشيف كريم',
      nameEn: 'Chef Kareem Restaurant',
      slug: 'chef-kareem-restaurant',
      descriptionAr: 'أشهى المأكولات العربية والعالمية',
      descriptionEn: 'Best Arabic and international cuisine',
      logoUrl: 'https://picsum.photos/seed/store2/200/200',
      coverUrl: 'https://picsum.photos/seed/store2cover/800/400',
      category: 'restaurant',
      latitude: 24.7200,
      longitude: 46.6820,
      addressAr: 'حي النخيل، الرياض',
      addressEn: 'Al Nakheel District, Riyadh',
      city: 'Riyadh',
      phone: '+966509876543',
      whatsapp: '+966509876543',
      isActive: true,
      isVerified: true,
      isOpen: true,
      minimumOrder: 30,
      deliveryFee: 0,
      deliveryRadius: 7,
      estimatedDeliveryTime: 45,
      averageRating: 4.8,
      totalReviews: 312,
      totalOrders: 3200,
      distanceKm: 1.2,
      subscriptionPlan: 'premium',
    ),
    const Store(
      id: 'store-003',
      nameAr: 'صيدلية الشفاء',
      nameEn: 'Al Shifa Pharmacy',
      slug: 'al-shifa-pharmacy',
      descriptionAr: 'صيدلية متكاملة على مدار الساعة',
      descriptionEn: '24/7 full-service pharmacy',
      logoUrl: 'https://picsum.photos/seed/store3/200/200',
      coverUrl: 'https://picsum.photos/seed/store3cover/800/400',
      category: 'beauty',
      latitude: 24.7080,
      longitude: 46.6700,
      addressAr: 'شارع التحلية، الرياض',
      addressEn: 'Tahlia St, Riyadh',
      city: 'Riyadh',
      phone: '+966555123456',
      whatsapp: '+966555123456',
      isActive: true,
      isVerified: true,
      isOpen: true,
      minimumOrder: 0,
      deliveryFee: 5,
      deliveryRadius: 3,
      estimatedDeliveryTime: 20,
      averageRating: 4.3,
      totalReviews: 89,
      totalOrders: 760,
      distanceKm: 1.8,
      subscriptionPlan: 'standard',
    ),
    const Store(
      id: 'store-004',
      nameAr: 'متجر الأزياء العصرية',
      nameEn: 'Modern Fashion Store',
      slug: 'modern-fashion-store',
      descriptionAr: 'أحدث صيحات الموضة بأسعار تنافسية',
      descriptionEn: 'Latest fashion trends at competitive prices',
      logoUrl: 'https://picsum.photos/seed/store4/200/200',
      coverUrl: 'https://picsum.photos/seed/store4cover/800/400',
      category: 'fashion',
      latitude: 24.7160,
      longitude: 46.6900,
      addressAr: 'مول الرياض، الرياض',
      addressEn: 'Riyadh Mall, Riyadh',
      city: 'Riyadh',
      phone: '+966512345678',
      whatsapp: '+966512345678',
      isActive: true,
      isVerified: false,
      isOpen: false,
      minimumOrder: 50,
      deliveryFee: 15,
      deliveryRadius: 10,
      estimatedDeliveryTime: 60,
      averageRating: 4.1,
      totalReviews: 54,
      totalOrders: 320,
      distanceKm: 2.4,
      subscriptionPlan: 'basic',
    ),
    const Store(
      id: 'store-005',
      nameAr: 'إلكترونيات المستقبل',
      nameEn: 'Future Electronics',
      slug: 'future-electronics',
      descriptionAr: 'أحدث الأجهزة الإلكترونية والتقنية',
      descriptionEn: 'Latest electronics and technology',
      logoUrl: 'https://picsum.photos/seed/store5/200/200',
      coverUrl: 'https://picsum.photos/seed/store5cover/800/400',
      category: 'electronics',
      latitude: 24.7050,
      longitude: 46.6650,
      addressAr: 'العليا، الرياض',
      addressEn: 'Al Olaya, Riyadh',
      city: 'Riyadh',
      phone: '+966598765432',
      whatsapp: '+966598765432',
      isActive: true,
      isVerified: true,
      isOpen: true,
      minimumOrder: 100,
      deliveryFee: 20,
      deliveryRadius: 15,
      estimatedDeliveryTime: 120,
      averageRating: 4.6,
      totalReviews: 201,
      totalOrders: 890,
      distanceKm: 3.1,
      subscriptionPlan: 'premium',
    ),
    const Store(
      id: 'store-006',
      nameAr: 'مخبز البيت',
      nameEn: 'Home Bakery',
      slug: 'home-bakery',
      descriptionAr: 'خبز طازج ومعجنات يومية',
      descriptionEn: 'Fresh bread and daily pastries',
      logoUrl: 'https://picsum.photos/seed/store6/200/200',
      coverUrl: 'https://picsum.photos/seed/store6cover/800/400',
      category: 'restaurant',
      latitude: 24.7250,
      longitude: 46.6780,
      addressAr: 'حي الملقا، الرياض',
      addressEn: 'Al Malqa District, Riyadh',
      city: 'Riyadh',
      phone: '+966544332211',
      whatsapp: '+966544332211',
      isActive: true,
      isVerified: true,
      isOpen: true,
      minimumOrder: 15,
      deliveryFee: 8,
      deliveryRadius: 4,
      estimatedDeliveryTime: 25,
      averageRating: 4.9,
      totalReviews: 445,
      totalOrders: 5600,
      distanceKm: 0.5,
      subscriptionPlan: 'premium',
    ),
  ];

  static double _calcDistance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLng = (lng2 - lng1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) * sin(dLng / 2) * sin(dLng / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  @override
  Future<List<Store>> getNearbyStores({
    required double lat,
    required double lng,
    double radiusKm = 10,
    String? category,
    bool? isOpen,
    String sort = 'distance',
  }) async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate network

    var stores = _stores.map((s) {
      final dist = _calcDistance(lat, lng, s.latitude, s.longitude);
      return Store(
        id: s.id, nameAr: s.nameAr, nameEn: s.nameEn, slug: s.slug,
        descriptionAr: s.descriptionAr, descriptionEn: s.descriptionEn,
        logoUrl: s.logoUrl, coverUrl: s.coverUrl, category: s.category,
        latitude: s.latitude, longitude: s.longitude,
        addressAr: s.addressAr, addressEn: s.addressEn, city: s.city,
        phone: s.phone, whatsapp: s.whatsapp,
        isActive: s.isActive, isVerified: s.isVerified, isOpen: s.isOpen,
        minimumOrder: s.minimumOrder, deliveryFee: s.deliveryFee,
        deliveryRadius: s.deliveryRadius, estimatedDeliveryTime: s.estimatedDeliveryTime,
        averageRating: s.averageRating, totalReviews: s.totalReviews,
        totalOrders: s.totalOrders, distanceKm: double.parse(dist.toStringAsFixed(1)),
        subscriptionPlan: s.subscriptionPlan,
      );
    }).toList();

    stores = stores.where((s) => (s.distanceKm ?? 99) <= radiusKm).toList();
    if (category != null) stores = stores.where((s) => s.category == category).toList();
    if (isOpen == true) stores = stores.where((s) => s.isOpen).toList();

    if (sort == 'distance') {
      stores.sort((a, b) => (a.distanceKm ?? 99).compareTo(b.distanceKm ?? 99));
    } else if (sort == 'rating') {
      stores.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    }
    return stores;
  }

  @override
  Future<Store> getStoreById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _stores.firstWhere((s) => s.id == id || s.slug == id);
  }

  @override
  Future<List<Map<String, dynamic>>> getCategories() async {
    return [
      {'id': 'grocery', 'name_ar': 'بقالة', 'name_en': 'Grocery', 'icon': '🛒'},
      {'id': 'restaurant', 'name_ar': 'مطاعم', 'name_en': 'Restaurant', 'icon': '🍔'},
      {'id': 'fashion', 'name_ar': 'أزياء', 'name_en': 'Fashion', 'icon': '👗'},
      {'id': 'electronics', 'name_ar': 'إلكترونيات', 'name_en': 'Electronics', 'icon': '📱'},
      {'id': 'beauty', 'name_ar': 'جمال', 'name_en': 'Beauty', 'icon': '💄'},
      {'id': 'sports', 'name_ar': 'رياضة', 'name_en': 'Sports', 'icon': '⚽'},
      {'id': 'other', 'name_ar': 'أخرى', 'name_en': 'Other', 'icon': '📦'},
    ];
  }

  @override
  Future<List<Store>> searchStores(String query, {double? lat, double? lng}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final q = query.toLowerCase();
    return _stores.where((s) =>
      s.nameAr.contains(q) ||
      s.nameEn.toLowerCase().contains(q) ||
      s.category.contains(q)
    ).toList();
  }

  @override
  Future<List<Store>> getFeaturedStores() async {
    return _stores.where((s) => s.subscriptionPlan == 'premium' && s.isActive).toList();
  }
}

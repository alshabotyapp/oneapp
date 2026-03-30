class Store {
  final String id;
  final String nameAr;
  final String nameEn;
  final String slug;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? logoUrl;
  final String? coverUrl;
  final String category;
  final double latitude;
  final double longitude;
  final String addressAr;
  final String? addressEn;
  final String city;
  final String? phone;
  final String? whatsapp;
  final bool isActive;
  final bool isVerified;
  final bool isOpen;
  final double minimumOrder;
  final double deliveryFee;
  final int deliveryRadius;
  final int estimatedDeliveryTime;
  final double averageRating;
  final int totalReviews;
  final int totalOrders;
  final double? distanceKm;
  final String subscriptionPlan;

  const Store({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.slug,
    this.descriptionAr,
    this.descriptionEn,
    this.logoUrl,
    this.coverUrl,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.addressAr,
    this.addressEn,
    required this.city,
    this.phone,
    this.whatsapp,
    required this.isActive,
    required this.isVerified,
    required this.isOpen,
    required this.minimumOrder,
    required this.deliveryFee,
    required this.deliveryRadius,
    required this.estimatedDeliveryTime,
    required this.averageRating,
    required this.totalReviews,
    required this.totalOrders,
    this.distanceKm,
    required this.subscriptionPlan,
  });

  factory Store.fromJson(Map<String, dynamic> json) => Store(
        id: json['id'] as String,
        nameAr: json['name_ar'] as String,
        nameEn: json['name_en'] as String? ?? json['name_ar'] as String,
        slug: json['slug'] as String,
        descriptionAr: json['description_ar'] as String?,
        descriptionEn: json['description_en'] as String?,
        logoUrl: json['logo_url'] as String?,
        coverUrl: json['cover_url'] as String?,
        category: json['category'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        addressAr: json['address_ar'] as String,
        addressEn: json['address_en'] as String?,
        city: json['city'] as String,
        phone: json['phone'] as String?,
        whatsapp: json['whatsapp'] as String?,
        isActive: json['is_active'] as bool? ?? true,
        isVerified: json['is_verified'] as bool? ?? false,
        isOpen: json['is_open'] as bool? ?? false,
        minimumOrder: (json['minimum_order'] as num?)?.toDouble() ?? 0,
        deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
        deliveryRadius: json['delivery_radius'] as int? ?? 5,
        estimatedDeliveryTime: json['estimated_delivery_time'] as int? ?? 30,
        averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
        totalReviews: json['total_reviews'] as int? ?? 0,
        totalOrders: json['total_orders'] as int? ?? 0,
        distanceKm: (json['distance_km'] as num?)?.toDouble(),
        subscriptionPlan: json['subscription_plan'] as String? ?? 'basic',
      );

  String get distanceLabel {
    if (distanceKm == null) return '';
    if (distanceKm! < 1) return '${(distanceKm! * 1000).round()} م';
    return '${distanceKm!.toStringAsFixed(1)} كم';
  }

  String get deliveryTimeLabel => '$estimatedDeliveryTime دقيقة';

  String get deliveryFeeLabel =>
      deliveryFee == 0 ? 'توصيل مجاني' : '${deliveryFee.toStringAsFixed(0)} ر.س';

  String get categoryEmoji {
    const icons = {
      'grocery': '🛒',
      'restaurant': '🍔',
      'fashion': '👗',
      'electronics': '📱',
      'beauty': '💄',
      'furniture': '🛋️',
      'sports': '⚽',
      'books': '📚',
      'services': '🔧',
      'other': '📦',
    };
    return icons[category] ?? '📦';
  }
}

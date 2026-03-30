class Product {
  final String id;
  final String storeId;
  final String nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final double price;
  final double? oldPrice;
  final int stockQuantity;
  final String category;
  final List<String> images;
  final String? mainImage;
  final double averageRating;
  final int totalReviews;
  final bool isActive;
  final String status;
  final List<Map<String, dynamic>>? variants;
  final Map<String, dynamic>? store;

  const Product({
    required this.id,
    required this.storeId,
    required this.nameAr,
    this.nameEn,
    this.descriptionAr,
    required this.price,
    this.oldPrice,
    required this.stockQuantity,
    required this.category,
    required this.images,
    this.mainImage,
    required this.averageRating,
    required this.totalReviews,
    required this.isActive,
    required this.status,
    this.variants,
    this.store,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        storeId: json['store_id'] as String,
        nameAr: json['name_ar'] as String,
        nameEn: json['name_en'] as String?,
        descriptionAr: json['description_ar'] as String?,
        price: (json['price'] as num).toDouble(),
        oldPrice: json['old_price'] != null ? (json['old_price'] as num).toDouble() : null,
        stockQuantity: json['stock_quantity'] as int? ?? 0,
        category: json['category'] as String,
        images: json['images'] != null
            ? List<String>.from(json['images'] as List)
            : [],
        mainImage: json['main_image'] as String?,
        averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
        totalReviews: json['total_reviews'] as int? ?? 0,
        isActive: json['is_active'] as bool? ?? true,
        status: json['status'] as String? ?? 'available',
        variants: json['variants'] != null
            ? List<Map<String, dynamic>>.from(json['variants'] as List)
            : null,
        store: json['store'] as Map<String, dynamic>?,
      );

  bool get hasDiscount => oldPrice != null && oldPrice! > price;
  int get discountPercent => hasDiscount ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;
  bool get isAvailable => isActive && status == 'available' && stockQuantity > 0;
}

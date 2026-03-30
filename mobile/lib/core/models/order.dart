class OrderItem {
  final String productName;
  final String? productImage;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  const OrderItem({
    required this.productName,
    this.productImage,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        productName: json['product_name'] as String,
        productImage: json['product_image'] as String?,
        unitPrice: (json['unit_price'] as num).toDouble(),
        quantity: json['quantity'] as int,
        subtotal: (json['subtotal'] as num).toDouble(),
      );
}

class Order {
  final String id;
  final String orderNumber;
  final String status;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final Map<String, dynamic> deliveryAddress;
  final String paymentMethod;
  final String paymentStatus;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime? estimatedDeliveryTime;
  final String? customerNotes;
  final String? cancellationReason;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.items,
    required this.createdAt,
    this.estimatedDeliveryTime,
    this.customerNotes,
    this.cancellationReason,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        orderNumber: json['order_number'] as String,
        status: json['status'] as String,
        subtotal: (json['subtotal'] as num).toDouble(),
        deliveryFee: (json['delivery_fee'] as num).toDouble(),
        discount: (json['discount'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        deliveryAddress: json['delivery_address'] is String
            ? {'full_address': json['delivery_address']}
            : Map<String, dynamic>.from(json['delivery_address'] as Map),
        paymentMethod: json['payment_method'] as String,
        paymentStatus: json['payment_status'] as String,
        items: json['items'] != null
            ? (json['items'] as List)
                .map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
                .toList()
            : [],
        createdAt: DateTime.parse(json['created_at'] as String),
        estimatedDeliveryTime: json['estimated_delivery_time'] != null
            ? DateTime.tryParse(json['estimated_delivery_time'] as String)
            : null,
        customerNotes: json['customer_notes'] as String?,
        cancellationReason: json['cancellation_reason'] as String?,
      );

  String get statusAr {
    const map = {
      'pending': 'في الانتظار',
      'confirmed': 'تم التأكيد',
      'preparing': 'جارٍ التحضير',
      'ready': 'جاهز للاستلام',
      'out_for_delivery': 'في الطريق إليك',
      'delivered': 'تم التوصيل',
      'cancelled': 'ملغي',
      'refunded': 'مسترد',
    };
    return map[status] ?? status;
  }

  bool get canCancel => status == 'pending' || status == 'confirmed';
  bool get isActive => !['delivered', 'cancelled', 'refunded'].contains(status);
}

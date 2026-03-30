class CartItem {
  final String productId;
  final String productName;
  final String? productImage;
  final double unitPrice;
  int quantity;
  double subtotal;
  final String storeId;
  final String storeName;

  CartItem({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    required this.storeId,
    required this.storeName,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['product_id'] as String,
        productName: json['product_name'] as String,
        productImage: json['product_image'] as String?,
        unitPrice: (json['unit_price'] as num).toDouble(),
        quantity: json['quantity'] as int,
        subtotal: (json['subtotal'] as num).toDouble(),
        storeId: json['store_id'] as String,
        storeName: json['store_name'] as String,
      );
}

class Cart {
  final List<CartItem> items;
  final String? storeId;
  final String? storeName;
  final double subtotal;
  final int itemCount;

  const Cart({
    required this.items,
    this.storeId,
    this.storeName,
    required this.subtotal,
    required this.itemCount,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
        items: (json['items'] as List)
            .map((i) => CartItem.fromJson(i as Map<String, dynamic>))
            .toList(),
        storeId: json['store_id'] as String?,
        storeName: json['store_name'] as String?,
        subtotal: (json['subtotal'] as num).toDouble(),
        itemCount: json['item_count'] as int,
      );

  const Cart.empty()
      : items = const [],
        storeId = null,
        storeName = null,
        subtotal = 0,
        itemCount = 0;

  bool get isEmpty => items.isEmpty;
}

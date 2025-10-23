class CartItem {
  final String productId;
  final String productName;
  final String brand;
  final int quantity;
  final double price;
  final double calories;
  final String? image;
  final Map<String, double>? nutrients;

  CartItem({
    required this.productId,
    required this.productName,
    required this.brand,
    required this.quantity,
    required this.price,
    required this.calories,
    this.image,
    this.nutrients,
  });

  double get total => quantity * price;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'brand': brand,
      'quantity': quantity,
      'price': price,
      'calories': calories,
      'total': total,
      'image': image,
      'nutrients': nutrients,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      brand: map['brand'] ?? 'Genérico',
      quantity: map['quantity'] ?? 1,
      price: (map['price'] ?? 0).toDouble(),
      calories: (map['calories'] ?? 0).toDouble(),
      image: map['image'],
      nutrients: map['nutrients'] != null
          ? Map<String, double>.from(map['nutrients'])
          : null,
    );
  }

  // Método para crear CartItem desde Product
  factory CartItem.fromProduct({
    required String productId,
    required String productName,
    required String brand,
    required double price,
    required double calories,
    String? image,
    Map<String, double>? nutrients,
    int quantity = 1,
  }) {
    return CartItem(
      productId: productId,
      productName: productName,
      brand: brand,
      quantity: quantity,
      price: price,
      calories: calories,
      image: image,
      nutrients: nutrients,
    );
  }
}
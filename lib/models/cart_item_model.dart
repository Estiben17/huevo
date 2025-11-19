import 'product_model.dart';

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

  // ✅ MÉTODO PARA CREAR DESDE PRODUCT (CORREGIDO)
  factory CartItem.fromProduct(Product product, {int quantity = 1}) {
    return CartItem(
      productId: product.id,
      productName: product.name,
      brand: product.brand,
      quantity: quantity,
      price: product.price,
      calories: product.calories,
      image: product.image,
      nutrients: product.nutrients,
    );
  }

  // ✅ MÉTODO PARA CONVERTIR A PRODUCT
  Product toProduct() {
    return Product(
      id: productId,
      name: productName,
      brand: brand,
      calories: calories,
      price: price,
      image: image ?? '',
      nutrients: nutrients ?? {},
    );
  }

  // ✅ MÉTODO PARA ACTUALIZAR CANTIDAD
  CartItem copyWith({
    int? quantity,
    double? price,
  }) {
    return CartItem(
      productId: productId,
      productName: productName,
      brand: brand,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      calories: calories,
      image: image,
      nutrients: nutrients,
    );
  }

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

  @override
  String toString() {
    return 'CartItem(product: $productName, quantity: $quantity, total: \$$total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.productId == productId;
  }

  @override
  int get hashCode {
    return productId.hashCode;
  }
}
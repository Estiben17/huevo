import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items); // ✅ Lista inmutable

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount {
    return _items.fold(0.0, (sum, item) => sum + item.total);
  }

  void addProduct(Product product) {
    print('🛒 === AGREGANDO PRODUCTO AL CARRITO ===');
    print('🛒 Producto: ${product.name}');
    print('🛒 ID: ${product.id}');

    final index = _items.indexWhere((item) => item.productId == product.id);

    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      print('✅ Producto existente, nueva cantidad: ${_items[index].quantity}');
    } else {
      _items.add(CartItem.fromProduct(product));
      print('🆕 Nuevo producto agregado');
    }

    _logCartState();
    notifyListeners();
  }

  void removeProduct(String productId) {
    final initialLength = _items.length; // ✅ Guardar longitud inicial
    _items.removeWhere((item) => item.productId == productId);
    final removedCount = initialLength - _items.length; // ✅ Calcular cuántos se removieron

    if (removedCount > 0) {
      print('🗑️ Producto removido: $productId');
      _logCartState();
      notifyListeners();
    }
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeProduct(productId);
      return;
    }

    final index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      print('📊 Cantidad actualizada: ${_items[index].productName} -> $quantity');
      _logCartState();
      notifyListeners();
    }
  }

  void clearCart() {
    print('🧹 Limpiando carrito completo');
    _items.clear();
    notifyListeners();
  }

  bool containsProduct(Product product) {
    return _items.any((item) => item.productId == product.id);
  }

  int getProductQuantity(Product product) {
    final item = _items.firstWhere(
          (item) => item.productId == product.id,
      orElse: () => CartItem.fromProduct(product, quantity: 0),
    );
    return item.quantity;
  }

  // Método para incrementar cantidad
  void incrementQuantity(String productId) {
    updateQuantity(productId, getQuantity(productId) + 1);
  }

  // Método para decrementar cantidad
  void decrementQuantity(String productId) {
    updateQuantity(productId, getQuantity(productId) - 1);
  }

  // Obtener cantidad específica de un producto
  int getQuantity(String productId) {
    final item = _items.firstWhere(
          (item) => item.productId == productId,
      orElse: () => CartItem(
        productId: productId,
        productName: '',
        brand: '',
        quantity: 0,
        price: 0,
        calories: 0,
      ),
    );
    return item.quantity;
  }

  // Verificar si el carrito está vacío
  bool get isEmpty => _items.isEmpty;

  // ✅ NUEVOS MÉTODOS MEJORADOS

  // Verificar si un producto específico está en el carrito
  bool isProductInCart(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  // Obtener un item específico del carrito
  CartItem? getItem(String productId) {
    try {
      return _items.firstWhere((item) => item.productId == productId);
    } catch (e) {
      return null;
    }
  }

  // Obtener resumen del carrito
  Map<String, dynamic> get cartSummary {
    return {
      'totalItems': itemCount,
      'totalAmount': totalAmount,
      'items': _items.map((item) => item.toMap()).toList(),
      'isEmpty': isEmpty,
    };
  }

  // Método para obtener el resumen como texto
  String get cartSummaryText {
    if (_items.isEmpty) return 'Carrito vacío';

    final buffer = StringBuffer();
    buffer.writeln('=== RESUMEN DEL CARRITO ===');
    buffer.writeln('Total items: $itemCount');
    buffer.writeln('Total amount: \$${totalAmount.toStringAsFixed(2)}');
    buffer.writeln('Productos:');
    for (var item in _items) {
      buffer.writeln('  - ${item.productName} x${item.quantity} = \$${item.total.toStringAsFixed(2)}');
    }
    return buffer.toString();
  }

  // Método para persistir el carrito
  Map<String, dynamic> toMap() {
    return {
      'items': _items.map((item) => item.toMap()).toList(),
      'totalItems': itemCount,
      'totalAmount': totalAmount,
      'lastUpdated': DateTime.now().toIso8601String(),
    };
  }

  // Método para cargar desde mapa
  void loadFromMap(Map<String, dynamic> map) {
    try {
      final itemsList = map['items'] as List?;
      if (itemsList != null) {
        _items = itemsList.map((itemMap) => CartItem.fromMap(itemMap)).toList();
        print('📥 Carrito cargado desde persistencia: ${_items.length} items');
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cart from map: $e');
    }
  }

  // ✅ MÉTODO PRIVADO PARA LOGGING
  void _logCartState() {
    print('📦 Estado actual del carrito:');
    print('   - Total items: $itemCount');
    print('   - Total amount: \$${totalAmount.toStringAsFixed(2)}');
    print('   - Productos en carrito: ${_items.length}');
    for (var item in _items) {
      print('     • ${item.productName} x${item.quantity} = \$${item.total.toStringAsFixed(2)}');
    }
  }

  @override
  String toString() {
    return 'CartProvider(items: ${_items.length}, total: \$${totalAmount.toStringAsFixed(2)})';
  }
}
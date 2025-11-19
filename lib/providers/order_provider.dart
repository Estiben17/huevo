import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart' as my_models;
import '../models/cart_item_model.dart';

class OrderProvider with ChangeNotifier {
  List<my_models.Order> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<my_models.Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<my_models.Order> get pendingOrders => _orders.where((order) => order.status == 'pendiente').toList();
  List<my_models.Order> get inProcessOrders => _orders.where((order) => order.status == 'en_proceso').toList();
  List<my_models.Order> get completedOrders => _orders.where((order) => order.status == 'entregado').toList();
  List<my_models.Order> get cancelledOrders => _orders.where((order) => order.status == 'cancelado').toList();

  int get totalOrdersCount => _orders.length;

  double get totalRevenue {
    return completedOrders.fold(0.0, (sum, order) => sum + order.total);
  }

  void addOrder(my_models.Order order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  // ✅ MÉTODO CORREGIDO: crear orden desde el carrito y guardar en Firestore
  Future<void> createOrderFromCart({
    required String clientId,
    required List<CartItem> items,
    String? deliveryAddress,
    String? phone,
  }) async {
    try {
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();

      final total = items.fold(0.0, (sum, item) => sum + item.total);

      final newOrder = my_models.Order(
        id: orderId,
        clientId: clientId,
        date: DateTime.now(),
        status: 'pendiente',
        total: total,
        items: List.from(items),
        deliveryAddress: deliveryAddress,
        phone: phone,
      );

      // ✅ GUARDAR EN FIRESTORE PRIMERO
      await saveOrderToFirestore(newOrder);

      // ✅ LUEGO AGREGAR A LA LISTA LOCAL
      addOrder(newOrder);

      print('✅ Orden creada y guardada en Firestore: $orderId');

    } catch (e) {
      print('❌ Error al crear orden: $e');
      throw e;
    }
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index >= 0) {
      _orders[index] = my_models.Order(
        id: _orders[index].id,
        clientId: _orders[index].clientId,
        date: _orders[index].date,
        status: newStatus,
        total: _orders[index].total,
        items: _orders[index].items,
        deliveryAddress: _orders[index].deliveryAddress,
        phone: _orders[index].phone,
      );
      notifyListeners();

      // Actualizar también en Firestore
      _updateOrderStatusInFirestore(orderId, newStatus);
    }
  }

  Future<void> _updateOrderStatusInFirestore(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': newStatus});
    } catch (e) {
      print('Error updating order status in Firestore: $e');
    }
  }

  void deleteOrder(String orderId) {
    _orders.removeWhere((order) => order.id == orderId);
    notifyListeners();
  }

  my_models.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  List<my_models.Order> getOrdersByClient(String clientId) {
    return _orders.where((order) => order.clientId == clientId).toList();
  }

  // Método para obtener estadísticas
  Map<String, dynamic> getOrderStats() {
    final now = DateTime.now();
    final todayOrders = _orders.where((order) =>
    order.date.year == now.year &&
        order.date.month == now.month &&
        order.date.day == now.day
    ).toList();

    final weekOrders = _orders.where((order) =>
        order.date.isAfter(now.subtract(Duration(days: 7)))
    ).toList();

    return {
      'today': {
        'count': todayOrders.length,
        'revenue': todayOrders.fold(0.0, (sum, order) => sum + order.total),
      },
      'week': {
        'count': weekOrders.length,
        'revenue': weekOrders.fold(0.0, (sum, order) => sum + order.total),
      },
      'total': {
        'count': totalOrdersCount,
        'revenue': totalRevenue,
      },
    };
  }

  // ✅ MÉTODO MEJORADO: Cargar órdenes con manejo de índice
  Future<void> loadOrdersFromFirestore(String clientId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('clientId', isEqualTo: clientId)
          .orderBy('date', descending: true)
          .get();

      _orders = querySnapshot.docs.map((doc) {
        return my_models.Order.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      print('Error loading orders from Firestore: $e');

      // Solo cargar órdenes de muestra si es un error de índice
      if (_isIndexError(e.toString())) {
        _loadSampleOrders();
      }
    }
  }

  // ✅ STREAM MEJORADO: Con manejo de errores de índice
  Stream<List<my_models.Order>> getOrdersStream(String clientId) {
    try {
      return FirebaseFirestore.instance
          .collection('orders')
          .where('clientId', isEqualTo: clientId)
          .orderBy('date', descending: true)
          .snapshots()
          .handleError((error) {
        print('Error en stream: $error');
        // Si hay error de índice, retornar stream de lista vacía temporalmente
        if (_isIndexError(error.toString())) {
          return Stream.value([]);
        }
        throw error;
      })
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return my_models.Order.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();
      });
    } catch (e) {
      print('Error creating stream: $e');
      return Stream.value([]);
    }
  }

  // ✅ MÉTODO AUXILIAR: Detectar errores de índice
  bool _isIndexError(String error) {
    return error.contains('index') ||
        error.contains('Index') ||
        error.contains('requires an index') ||
        error.contains('composite index');
  }

  // ✅ MÉTODO PARA REINTENTAR CARGA
  Future<void> retryLoadOrders(String clientId) async {
    _error = null;
    await loadOrdersFromFirestore(clientId);
  }

  // ✅ MÉTODO TEMPORAL: Cargar sin ordenar (para mientras se crea el índice)
  Future<void> loadOrdersWithoutIndex(String clientId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('clientId', isEqualTo: clientId)
          .get();

      // Ordenar manualmente
      var loadedOrders = querySnapshot.docs.map((doc) {
        return my_models.Order.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      loadedOrders.sort((a, b) => b.date.compareTo(a.date));
      _orders = loadedOrders;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      print('Error loading orders without index: $e');
    }
  }

  // Métodos para Firestore
  Future<void> saveOrderToFirestore(my_models.Order order) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id)
          .set(order.toFirestore());
    } catch (e) {
      print('Error saving order to Firestore: $e');
      throw e;
    }
  }

  // Método para administradores: cargar todas las órdenes
  Future<void> loadAllOrders() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .orderBy('date', descending: true)
          .get();

      _orders = querySnapshot.docs.map((doc) {
        return my_models.Order.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      notifyListeners();
    } catch (e) {
      print('Error loading all orders: $e');
      _loadSampleOrders();
    }
  }

  // ✅ CORREGIDO: método renombrado para evitar conflicto
  void _loadSampleOrders() {
    _orders = [
      my_models.Order(
        id: '1',
        clientId: 'client1',
        date: DateTime.now().subtract(Duration(days: 2)),
        status: 'entregado',
        total: 25.50,
        items: [
          CartItem(
            productId: '1',
            productName: 'Huevos Frescos de Granja',
            brand: 'Huevos de Sofi',
            quantity: 2,
            price: 12.50,
            calories: 155.0,
          ),
        ],
        deliveryAddress: 'Calle Principal 123',
        phone: '555-1234',
      ),
      my_models.Order(
        id: '2',
        clientId: 'client2',
        date: DateTime.now().subtract(Duration(days: 1)),
        status: 'en_proceso',
        total: 18.75,
        items: [
          CartItem(
            productId: '2',
            productName: 'Huevos Orgánicos Premium',
            brand: 'Huevos de Sofi',
            quantity: 1,
            price: 15.00,
            calories: 148.0,
          ),
          CartItem(
            productId: '4',
            productName: 'Leche Entera Fresca',
            brand: 'Lácteos Natural',
            quantity: 1,
            price: 8.50,
            calories: 61.0,
          ),
        ],
        deliveryAddress: 'Avenida Central 456',
        phone: '555-5678',
      ),
      my_models.Order(
        id: '3',
        clientId: 'client1',
        date: DateTime.now(),
        status: 'pendiente',
        total: 32.25,
        items: [
          CartItem(
            productId: '3',
            productName: 'Huevos con Omega-3',
            brand: 'Huevos de Sofi',
            quantity: 2,
            price: 14.50,
            calories: 150.0,
          ),
          CartItem(
            productId: '6',
            productName: 'Pan Integral Artesanal',
            brand: 'Panadería Saludable',
            quantity: 1,
            price: 6.00,
            calories: 265.0,
          ),
        ],
        deliveryAddress: 'Calle Principal 123',
        phone: '555-1234',
      ),
    ];
    notifyListeners();
  }

  // Método público para cargar datos de ejemplo
  void loadSampleOrders() {
    _loadSampleOrders();
  }

  void clearOrders() {
    _orders.clear();
    notifyListeners();
  }

  String getStatusText(String status) {
    switch (status) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_proceso':
        return 'En proceso';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return status;
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
        return Colors.blue;
      case 'entregado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
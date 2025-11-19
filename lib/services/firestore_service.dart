import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/order_model.dart' as my_models;
import '../models/cart_item_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== USUARIOS ==========

  Future<void> createUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set({
      'name': user.name,
      'email': user.email,
      'role': user.role,
      'phone': user.phone,
      'address': user.address,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserModel?> getUser(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) return UserModel.fromFirestore(doc);
    return null;
  }

  Future<void> updateUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).update({
      'name': user.name,
      'email': user.email,
      'role': user.role,
      'phone': user.phone,
      'address': user.address,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => UserModel.fromFirestore(doc))
        .toList());
  }

  // ========== ÓRDENES ==========

  Future<void> createOrder(my_models.Order order) async {
    final orderId = order.id.isNotEmpty
        ? order.id
        : _firestore.collection('orders').doc().id;

    await _firestore
        .collection('orders')
        .doc(orderId)
        .set(order.toFirestore());
  }

  Stream<List<my_models.Order>> getOrdersByClient(String clientId) {
    return _firestore
        .collection('orders')
        .where('clientId', isEqualTo: clientId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => my_models.Order.fromFirestore(
        doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<List<my_models.Order>> getOrdersByClientFuture(String clientId) async {
    final querySnapshot = await _firestore
        .collection('orders')
        .where('clientId', isEqualTo: clientId)
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => my_models.Order.fromFirestore(
        doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Stream<List<my_models.Order>> getAllOrders() {
    return _firestore
        .collection('orders')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => my_models.Order.fromFirestore(
        doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<my_models.Order>> getOrdersByStatus(String status) {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: status)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => my_models.Order.fromFirestore(
        doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteOrder(String orderId) async {
    await _firestore.collection('orders').doc(orderId).delete();
  }

  Future<my_models.Order?> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return my_models.Order.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting order by ID: $e');
      return null;
    }
  }

  // ========== REPORTES ==========

  Future<Map<String, dynamic>> getDailyReports() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final query = await _firestore
          .collection('orders')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .get();

      final totalOrders = query.docs.length;
      final deliveredOrders =
          query.docs.where((doc) => doc['status'] == 'entregado').length;
      final totalRevenue = query.docs.fold(
          0.0, (sum, doc) => sum + (doc['total'] ?? 0).toDouble());

      return {
        'totalOrders': totalOrders,
        'deliveredOrders': deliveredOrders,
        'totalRevenue': totalRevenue,
        'averageOrderValue':
        totalOrders > 0 ? totalRevenue / totalOrders : 0.0,
      };
    } catch (e) {
      print('Error getting daily reports: $e');
      return {
        'totalOrders': 0,
        'deliveredOrders': 0,
        'totalRevenue': 0,
        'averageOrderValue': 0.0,
      };
    }
  }

  // (Los demás métodos de reportes permanecen igual — no requieren cambio de tipo)

  // ========== PRODUCTOS ==========

  Future<void> saveProduct(Map<String, dynamic> product) async {
    final productId =
    (product['id'] ?? DateTime.now().millisecondsSinceEpoch.toString())
        .toString();

    await _firestore.collection('products').doc(productId).set({
      ...product,
      'id': productId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  Future<Map<String, dynamic>?> getProductById(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();
      if (doc.exists) return {'id': doc.id, ...doc.data()!};
      return null;
    } catch (e) {
      print('Error getting product by ID: $e');
      return null;
    }
  }

  Future<void> updateProduct(
      String productId, Map<String, dynamic> updates) async {
    await _firestore.collection('products').doc(productId).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  // ========== UTILITARIOS ==========

  Future<bool> documentExists(String collection, String? docId) async {
    if (docId == null || docId.isEmpty) return false;
    final doc = await _firestore.collection(collection).doc(docId).get();
    return doc.exists;
  }

  Future<int> getDocumentCount(String collection,
      {Map<String, dynamic>? filters}) async {
    try {
      Query query = _firestore.collection(collection);

      if (filters != null) {
        filters.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            query = query.where(key, isEqualTo: value);
          }
        });
      }

      final aggregateQuery = query.count();
      final snapshot = await aggregateQuery.get();
      return snapshot.count ?? 0;
    } catch (e) {
      print('Error getting document count for collection $collection: $e');
      return 0;
    }
  }

  Future<Map<String, int>> getMultipleCounts(
      List<String> collections) async {
    final counts = <String, int>{};

    for (final collection in collections) {
      counts[collection] = await getDocumentCount(collection);
    }
    return counts;
  }

  Future<List<UserModel>> searchUsers(String query) async {
    try {
      if (query.isEmpty) return [];

      final usersSnapshot = await _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: query + 'z')
          .get();

      return usersSnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  Future<List<my_models.Order>> searchOrders(
      {String? clientId, String? status}) async {
    try {
      Query query = _firestore.collection('orders');

      if (clientId != null && clientId.isNotEmpty) {
        query = query.where('clientId', isEqualTo: clientId);
      }

      if (status != null && status.isNotEmpty) {
        query = query.where('status', isEqualTo: status);
      }

      query = query.orderBy('date', descending: true);

      final querySnapshot = await query.get();
      return querySnapshot.docs
          .map((doc) => my_models.Order.fromFirestore(
          doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error searching orders: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final usersCount = await getDocumentCount('users');
      final ordersCount = await getDocumentCount('orders');
      final pendingOrdersCount =
      await getDocumentCount('orders', filters: {'status': 'pendiente'});
      final dailyReports = await getDailyReports();

      return {
        'totalUsers': usersCount,
        'totalOrders': ordersCount,
        'pendingOrders': pendingOrdersCount,
        'todayOrders': dailyReports['totalOrders'],
        'todayRevenue': dailyReports['totalRevenue'],
        'deliveryRate': ordersCount > 0
            ? (dailyReports['deliveredOrders'] / ordersCount) * 100
            : 0.0,
      };
    } catch (e) {
      print('Error getting dashboard stats: $e');
      return {
        'totalUsers': 0,
        'totalOrders': 0,
        'pendingOrders': 0,
        'todayOrders': 0,
        'todayRevenue': 0,
        'deliveryRate': 0.0,
      };
    }
  }

  Stream<List<my_models.Order>> getRecentOrders({int limit = 10}) {
    return _firestore
        .collection('orders')
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => my_models.Order.fromFirestore(
        doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<UserModel>> getRecentUsers({int limit = 10}) {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }
}

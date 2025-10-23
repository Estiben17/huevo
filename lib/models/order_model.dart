import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart'; // ✅ IMPORTAR CART_ITEM

class Order {
  final String id;
  final String clientId;
  final DateTime date;
  final String status; // 'pendiente', 'en_proceso', 'entregado'
  final double total;
  final List<CartItem> items;
  final String? deliveryAddress;
  final String? phone;

  Order({
    required this.id,
    required this.clientId,
    required this.date,
    required this.status,
    required this.total,
    required this.items,
    this.deliveryAddress,
    this.phone,
  });

  factory Order.fromFirestore(Map<String, dynamic> data, String id) {
    // Convertir items de Firestore a List<CartItem>
    List<CartItem> orderItems = [];
    if (data['items'] != null) {
      final itemsList = data['items'] as List<dynamic>;
      orderItems = itemsList.map((item) {
        return CartItem.fromMap(Map<String, dynamic>.from(item));
      }).toList();
    }

    return Order(
      id: id,
      clientId: data['clientId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      status: data['status'] ?? 'pendiente',
      total: (data['total'] ?? 0).toDouble(),
      items: orderItems,
      deliveryAddress: data['deliveryAddress'],
      phone: data['phone'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'clientId': clientId,
      'date': Timestamp.fromDate(date),
      'status': status,
      'total': total,
      'items': items.map((item) => item.toMap()).toList(),
      'deliveryAddress': deliveryAddress,
      'phone': phone,
    };
  }
}
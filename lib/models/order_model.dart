import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';
import 'package:flutter/material.dart';

class Order {
  final String id;
  final String clientId;
  final DateTime date;
  final String status; // 'pendiente', 'en_proceso', 'entregado', 'cancelado'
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

  // ✅ FACTORY METHOD MEJORADO: Más robusto para manejar errores
  factory Order.fromFirestore(Map<String, dynamic> data, String id) {
    try {
      List<CartItem> orderItems = [];
      if (data['items'] != null) {
        final itemsList = data['items'] as List<dynamic>;
        orderItems = itemsList.map((item) {
          if (item is Map<String, dynamic>) {
            return CartItem.fromMap(item);
          } else if (item is Map) {
            return CartItem.fromMap(Map<String, dynamic>.from(item));
          }
          throw FormatException('Formato de item inválido: $item');
        }).toList();
      }

      // Manejo seguro de fechas
      DateTime orderDate;
      if (data['date'] is Timestamp) {
        orderDate = (data['date'] as Timestamp).toDate();
      } else if (data['date'] is DateTime) {
        orderDate = data['date'] as DateTime;
      } else if (data['date'] is String) {
        orderDate = DateTime.parse(data['date'] as String);
      } else {
        orderDate = DateTime.now();
      }

      // Manejo seguro del total
      double orderTotal;
      if (data['total'] is double) {
        orderTotal = data['total'] as double;
      } else if (data['total'] is int) {
        orderTotal = (data['total'] as int).toDouble();
      } else if (data['total'] is String) {
        orderTotal = double.tryParse(data['total'] as String) ?? 0.0;
      } else {
        orderTotal = 0.0;
      }

      return Order(
        id: id,
        clientId: data['clientId']?.toString() ?? '',
        date: orderDate,
        status: data['status']?.toString() ?? 'pendiente',
        total: orderTotal,
        items: orderItems,
        deliveryAddress: data['deliveryAddress']?.toString(),
        phone: data['phone']?.toString(),
      );
    } catch (e) {
      print('❌ Error parsing Order from Firestore: $e');
      print('❌ Data: $data');
      // Retornar una orden por defecto en caso de error
      return Order(
        id: id,
        clientId: 'error',
        date: DateTime.now(),
        status: 'pendiente',
        total: 0.0,
        items: [],
      );
    }
  }

  // ✅ TO FIRESTORE MEJORADO: Más campos útiles
  Map<String, dynamic> toFirestore() {
    return {
      'clientId': clientId,
      'date': Timestamp.fromDate(date),
      'status': status,
      'total': total,
      'items': items.map((item) => item.toMap()).toList(),
      'deliveryAddress': deliveryAddress,
      'phone': phone,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'totalItems': totalItems,
      'statusText': statusText,
    };
  }

  // ✅ MÉTODOS ADICIONALES MEJORADOS:

  String get statusText {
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

  Color get statusColor {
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

  IconData get statusIcon {
    switch (status) {
      case 'pendiente':
        return Icons.pending_actions;
      case 'en_proceso':
        return Icons.auto_mode;
      case 'entregado':
        return Icons.check_circle;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String get formattedDate {
    return '${_formatNumber(date.day)}/${_formatNumber(date.month)}/${date.year}';
  }

  String get formattedTime {
    return '${_formatNumber(date.hour)}:${_formatNumber(date.minute)}';
  }

  String get formattedDateTime {
    return '$formattedDate $formattedTime';
  }

  // Formato de fecha más legible
  String get longFormattedDate {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  }

  String _formatNumber(int number) {
    return number.toString().padLeft(2, '0');
  }

  Order copyWith({
    String? id,
    String? clientId,
    DateTime? date,
    String? status,
    double? total,
    List<CartItem>? items,
    String? deliveryAddress,
    String? phone,
  }) {
    return Order(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      date: date ?? this.date,
      status: status ?? this.status,
      total: total ?? this.total,
      items: items ?? List.from(this.items),
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      phone: phone ?? this.phone,
    );
  }

  bool isStatus(String statusToCheck) {
    return status == statusToCheck;
  }

  // Método mejorado para obtener el número total de productos
  int get totalItems {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  // Método para obtener los nombres de los productos como lista
  List<String> get productNames {
    return items.map((item) => item.productName).toList();
  }

  // Método para verificar si la orden es reciente (menos de 24 horas)
  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(date);
    return difference.inHours < 24;
  }

  // Método para obtener el tiempo transcurrido desde la orden
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Hace unos segundos';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return formattedDate;
    }
  }

  // Método para convertir a Map para uso interno (no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'date': date.millisecondsSinceEpoch,
      'status': status,
      'total': total,
      'items': items.map((item) => item.toMap()).toList(),
      'deliveryAddress': deliveryAddress,
      'phone': phone,
      'statusText': statusText,
      'formattedDate': formattedDate,
      'formattedTime': formattedTime,
      'totalItems': totalItems,
      'isRecent': isRecent,
      'timeAgo': timeAgo,
    };
  }

  // Constructor desde Map (para uso interno) - MEJORADO
  factory Order.fromMap(Map<String, dynamic> data) {
    try {
      List<CartItem> orderItems = [];
      if (data['items'] != null) {
        final itemsList = data['items'] as List<dynamic>;
        orderItems = itemsList.map((item) {
          return CartItem.fromMap(Map<String, dynamic>.from(item));
        }).toList();
      }

      DateTime orderDate;
      if (data['date'] is int) {
        orderDate = DateTime.fromMillisecondsSinceEpoch(data['date'] as int);
      } else if (data['date'] is String) {
        orderDate = DateTime.parse(data['date'] as String);
      } else {
        orderDate = DateTime.now();
      }

      return Order(
        id: data['id']?.toString() ?? '',
        clientId: data['clientId']?.toString() ?? '',
        date: orderDate,
        status: data['status']?.toString() ?? 'pendiente',
        total: (data['total'] ?? 0).toDouble(),
        items: orderItems,
        deliveryAddress: data['deliveryAddress']?.toString(),
        phone: data['phone']?.toString(),
      );
    } catch (e) {
      print('❌ Error parsing Order from Map: $e');
      return Order(
        id: 'error',
        clientId: 'error',
        date: DateTime.now(),
        status: 'pendiente',
        total: 0.0,
        items: [],
      );
    }
  }

  // Método para crear orden desde el carrito - MEJORADO
  factory Order.fromCart({
    required String id,
    required String clientId,
    required List<CartItem> items,
    String? deliveryAddress,
    String? phone,
  }) {
    final total = items.fold(0.0, (sum, item) => sum + item.total);

    return Order(
      id: id,
      clientId: clientId,
      date: DateTime.now(),
      status: 'pendiente',
      total: total,
      items: List.from(items), // Crear copia para evitar mutaciones
      deliveryAddress: deliveryAddress,
      phone: phone,
    );
  }

  // Método para validar la orden
  bool get isValid {
    return id.isNotEmpty &&
        clientId.isNotEmpty &&
        total > 0 &&
        items.isNotEmpty &&
        status.isNotEmpty;
  }

  // Método para obtener resumen de productos
  String get productsSummary {
    if (items.isEmpty) return 'Sin productos';
    if (items.length == 1) return items.first.productName;

    final firstProduct = items.first.productName;
    final remainingCount = items.length - 1;
    return '$firstProduct + $remainingCount más';
  }

  @override
  String toString() {
    return 'Order(id: $id, clientId: $clientId, total: \$$total, status: $status, items: ${items.length}, date: $formattedDateTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order &&
        other.id == id &&
        other.clientId == clientId;
  }

  @override
  int get hashCode {
    return Object.hash(id, clientId, date);
  }

  // Método para comparar por fecha (útil para ordenar)
  int compareByDate(Order other) {
    return other.date.compareTo(date); // Orden descendente
  }

  // Método para verificar si contiene un producto específico
  bool containsProduct(String productId) {
    return items.any((item) => item.productId == productId);
  }

  // Método para obtener la cantidad de un producto específico
  int getProductQuantity(String productId) {
    final item = items.firstWhere(
          (item) => item.productId == productId,
      orElse: () => CartItem(
        productId: '',
        productName: '',
        brand: '',
        quantity: 0,
        price: 0,
        calories: 0,
      ),
    );
    return item.quantity;
  }
}
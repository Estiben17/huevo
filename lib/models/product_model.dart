class Product {
  final String id;
  final String name;
  final String brand;
  final double calories;
  final double price;
  final String image;
  final Map<String, double> nutrients;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.calories,
    required this.price,
    required this.image,
    required this.nutrients,
  });

  // Constructor desde Open Food Facts
  factory Product.fromOpenFoodFacts(Map<String, dynamic> data) {
    // Procesar nombre
    String productName = data['product_name']?.toString() ?? 'Producto sin nombre';
    if (productName.toLowerCase().contains('test')) {
      productName = 'Producto sin nombre';
    }

    // Procesar marca
    String productBrand = data['brands']?.toString() ?? 'Marca no especificada';
    if (productBrand.length > 30) {
      productBrand = productBrand.substring(0, 30) + '...';
    }

    // Procesar imagen
    String productImage = data['image_url']?.toString() ?? '';

    // Procesar nutrientes
    Map<String, double> productNutrients = {};

    try {
      final nutriments = data['nutriments'] ?? {};

      // Proteínas
      if (nutriments['proteins'] != null) {
        productNutrients['proteínas'] = _parseDouble(nutriments['proteins']);
      }

      // Carbohidratos
      if (nutriments['carbohydrates'] != null) {
        productNutrients['carbohidratos'] = _parseDouble(nutriments['carbohydrates']);
      }

      // Grasas
      if (nutriments['fat'] != null) {
        productNutrients['grasas'] = _parseDouble(nutriments['fat']);
      }

      // Energía (calorías)
      double productCalories = 0.0;
      if (nutriments['energy-kcal'] != null) {
        productCalories = _parseDouble(nutriments['energy-kcal']);
      } else if (nutriments['energy'] != null) {
        // Convertir de kJ a kcal si es necesario
        productCalories = _parseDouble(nutriments['energy']) / 4.184;
      }

      // Si no hay nutrientes, usar valores por defecto para huevos
      if (productNutrients.isEmpty && productName.toLowerCase().contains('huevo')) {
        productNutrients = {
          'proteínas': 13.0,
          'carbohidratos': 1.1,
          'grasas': 11.0,
        };
        productCalories = productCalories > 0 ? productCalories : 155.0;
      }

      // Precio
      double productPrice = 0.0;
      if (data['price'] != null) {
        productPrice = _parseDouble(data['price']);
      } else {
        // Precio por defecto basado en el tipo de producto
        if (productName.toLowerCase().contains('huevo')) {
          productPrice = 12.50;
        } else if (productName.toLowerCase().contains('leche')) {
          productPrice = 8.50;
        } else if (productName.toLowerCase().contains('pan')) {
          productPrice = 6.00;
        } else {
          productPrice = 10.00;
        }
      }

      return Product(
        id: data['code']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: productName,
        brand: productBrand,
        calories: productCalories,
        price: productPrice,
        image: productImage,
        nutrients: productNutrients,
      );

    } catch (e) {
      print('Error procesando nutrientes: $e');

      // Producto de respuesto si hay error
      return Product(
        id: data['code']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: productName,
        brand: productBrand,
        calories: 150.0,
        price: 12.00,
        image: productImage,
        nutrients: {
          'proteínas': 10.0,
          'carbohidratos': 5.0,
          'grasas': 8.0,
        },
      );
    }
  }

  // Helper para parsear doubles
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  // Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'calories': calories,
      'price': price,
      'image': image,
      'nutrients': nutrients,
    };
  }

  // Constructor desde Map
  factory Product.fromMap(Map<String, dynamic> data) {
    return Product(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      brand: data['brand'] ?? '',
      calories: data['calories']?.toDouble() ?? 0.0,
      price: data['price']?.toDouble() ?? 0.0,
      image: data['image'] ?? '',
      nutrients: Map<String, double>.from(data['nutrients'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'Product: $name - $price\$ - $calories kcal';
  }
}
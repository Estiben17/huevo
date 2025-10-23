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
  factory Product.fromOpenFoodFacts(Map<String, dynamic> json) {
    final nutrients = json['nutriments'] ?? {};
    final productName = json['product_name']?.toString() ?? 'Producto sin nombre';
    final brands = json['brands']?.toString() ?? 'Marca no especificada';

    double calories = 0;
    if (nutrients['energy-kcal_100g'] != null) {
      calories = (nutrients['energy-kcal_100g'] ?? 0).toDouble();
    } else if (nutrients['energy_100g'] != null) {
      calories = (nutrients['energy_100g'] ?? 0).toDouble() / 4.184;
    }

    return Product(
      id: json['code']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: productName,
      brand: brands,
      calories: calories,
      price: _calculatePrice(calories, nutrients),
      image: json['image_url']?.toString() ?? '',
      nutrients: {
        'proteínas': (nutrients['proteins_100g'] ?? 0).toDouble(),
        'carbohidratos': (nutrients['carbohydrates_100g'] ?? 0).toDouble(),
        'grasas': (nutrients['fat_100g'] ?? 0).toDouble(),
        'azúcar': (nutrients['sugars_100g'] ?? 0).toDouble(),
        'sal': (nutrients['salt_100g'] ?? 0).toDouble(),
        'fibra': (nutrients['fiber_100g'] ?? 0).toDouble(),
      },
    );
  }

  static double _calculatePrice(double calories, Map<String, dynamic> nutrients) {
    double basePrice = 3.0;
    double calorieFactor = calories / 100;
    double proteinFactor = (nutrients['proteins_100g'] ?? 0) * 0.3;
    return basePrice + calorieFactor + proteinFactor;
  }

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

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      calories: (map['calories'] ?? 0).toDouble(),
      price: (map['price'] ?? 0).toDouble(),
      image: map['image'] ?? '',
      nutrients: Map<String, double>.from(map['nutrients'] ?? {}),
    );
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class FoodApiService {
  static const String baseUrl = 'https://world.openfoodfacts.org';

  static Future<List<Product>> searchProducts(String query) async {
    try {
      print('🔍 Buscando en Open Food Facts: $query');

      final response = await http.get(
        Uri.parse('$baseUrl/cgi/search.pl?search_terms=$query&search_simple=1&action=process&json=1&page_size=10'),
      ).timeout(Duration(seconds: 5), onTimeout: () {
        print('⏰ Timeout después de 5 segundos');
        throw Exception('La búsqueda está tomando demasiado tiempo');
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<Product> products = [];

        if (data['products'] != null) {
          for (var item in data['products']) {
            try {
              if (item['product_name'] != null &&
                  item['product_name'].toString().isNotEmpty &&
                  !item['product_name'].toString().toLowerCase().contains('test')) {

                final product = Product.fromOpenFoodFacts(item);
                if (product.name != 'Producto sin nombre' && product.calories > 0) {
                  products.add(product);
                }
              }
            } catch (e) {
              print('⚠️ Error procesando producto: $e');
            }
          }
        }

        print('✅ Encontrados ${products.length} productos reales');

        if (products.isEmpty) {
          print('🔄 No se encontraron productos reales, usando datos de ejemplo');
          return getMockProducts(query); // ✅ MÉTODO PÚBLICO
        }

        return products;
      } else {
        print('❌ Error HTTP ${response.statusCode} - Usando datos de ejemplo');
        return getMockProducts(query); // ✅ MÉTODO PÚBLICO
      }
    } catch (e) {
      print('❌ Error de conexión: $e - Usando datos de ejemplo');
      return getMockProducts(query); // ✅ MÉTODO PÚBLICO
    }
  }

  // ✅ MÉTODO PÚBLICO (sin _ al inicio)
  static List<Product> getMockProducts(String query) {
    List<Product> allProducts = [
      Product(
        id: '1',
        name: 'Huevos Frescos de Granja',
        brand: 'Huevos de Sofi',
        calories: 155.0,
        price: 12.50,
        image: '',
        nutrients: {
          'proteínas': 13.0,
          'carbohidratos': 1.1,
          'grasas': 11.0,
          'vitamina_a': 450.0,
        },
      ),
      Product(
        id: '2',
        name: 'Huevos Orgánicos Premium',
        brand: 'Huevos de Sofi',
        calories: 148.0,
        price: 15.00,
        image: '',
        nutrients: {
          'proteínas': 12.6,
          'carbohidratos': 0.9,
          'grasas': 9.9,
          'omega_3': 0.1,
        },
      ),
      Product(
        id: '3',
        name: 'Huevos con Omega-3',
        brand: 'Huevos de Sofi',
        calories: 150.0,
        price: 14.50,
        image: '',
        nutrients: {
          'proteínas': 13.0,
          'carbohidratos': 1.0,
          'grasas': 10.0,
          'omega_3': 0.3,
        },
      ),
      Product(
        id: '4',
        name: 'Leche Entera Fresca',
        brand: 'Lácteos Natural',
        calories: 61.0,
        price: 8.50,
        image: '',
        nutrients: {
          'proteínas': 3.2,
          'carbohidratos': 4.8,
          'grasas': 3.3,
          'calcio': 120.0,
        },
      ),
      Product(
        id: '5',
        name: 'Leche Deslactosada',
        brand: 'Lácteos Natural',
        calories: 58.0,
        price: 9.00,
        image: '',
        nutrients: {
          'proteínas': 3.3,
          'carbohidratos': 4.5,
          'grasas': 2.8,
          'calcio': 125.0,
        },
      ),
      Product(
        id: '6',
        name: 'Pan Integral Artesanal',
        brand: 'Panadería Saludable',
        calories: 265.0,
        price: 6.00,
        image: '',
        nutrients: {
          'proteínas': 9.0,
          'carbohidratos': 49.0,
          'grasas': 3.5,
          'fibra': 7.0,
        },
      ),
      Product(
        id: '7',
        name: 'Pan Blanco Baguette',
        brand: 'Panadería Tradicional',
        calories: 290.0,
        price: 4.50,
        image: '',
        nutrients: {
          'proteínas': 8.5,
          'carbohidratos': 56.0,
          'grasas': 2.0,
          'fibra': 2.5,
        },
      ),
      Product(
        id: '8',
        name: 'Pechuga de Pollo',
        brand: 'Avícola Premium',
        calories: 165.0,
        price: 18.00,
        image: '',
        nutrients: {
          'proteínas': 31.0,
          'carbohidratos': 0.0,
          'grasas': 3.6,
        },
      ),
      Product(
        id: '9',
        name: 'Muslos de Pollo',
        brand: 'Avícola Premium',
        calories: 209.0,
        price: 15.00,
        image: '',
        nutrients: {
          'proteínas': 26.0,
          'carbohidratos': 0.0,
          'grasas': 11.0,
        },
      ),
      Product(
        id: '10',
        name: 'Manzanas Rojas',
        brand: 'Frutas Frescas',
        calories: 52.0,
        price: 7.00,
        image: '',
        nutrients: {
          'proteínas': 0.3,
          'carbohidratos': 14.0,
          'grasas': 0.2,
          'fibra': 2.4,
        },
      ),
    ];

    // Filtrar por búsqueda si existe
    if (query.isNotEmpty) {
      final queryLower = query.toLowerCase();
      return allProducts.where((product) =>
      product.name.toLowerCase().contains(queryLower) ||
          product.brand.toLowerCase().contains(queryLower) ||
          _matchesCategory(queryLower, product.name.toLowerCase())
      ).toList();
    }

    // Si no hay búsqueda, devolver productos de huevos por defecto
    return allProducts.where((product) =>
        product.name.toLowerCase().contains('huevo')
    ).toList();
  }

  // ✅ MÉTODO PRIVADO (solo se usa internamente)
  static bool _matchesCategory(String query, String productName) {
    final categoryMap = {
      'leche': ['leche', 'lácteo', 'yogur'],
      'pan': ['pan', 'baguette', 'integral'],
      'pollo': ['pollo', 'pechuga', 'muslo'],
      'huevo': ['huevo', 'egg'],
      'fruta': ['manzana', 'plátano', 'fruta'],
      'arroz': ['arroz'],
    };

    for (var category in categoryMap.entries) {
      if (category.value.any((keyword) => query.contains(keyword))) {
        return category.value.any((keyword) => productName.contains(keyword));
      }
    }

    return false;
  }

  // ✅ NUEVO MÉTODO: Búsqueda inteligente que falla rápido
  static Future<List<Product>> searchProductsSmart(String query) async {
    if (query.isEmpty) {
      return getMockProducts('huevo'); // ✅ MÉTODO PÚBLICO
    }

    try {
      final products = await searchProducts(query);
      return products;
    } catch (e) {
      print('🔄 Búsqueda inteligente usando datos de ejemplo para: $query');
      return getMockProducts(query); // ✅ MÉTODO PÚBLICO
    }
  }
}
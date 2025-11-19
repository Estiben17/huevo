import 'package:flutter/material.dart';
import '../services/food_api_service.dart';
import '../models/product_model.dart';

class ProductsProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String _error = '';
  String _lastSearch = '';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get lastSearch => _lastSearch;

  // Buscar productos
  Future<void> searchProducts(String query) async {
    _isLoading = true;
    _error = '';
    _lastSearch = query;
    notifyListeners();

    try {
      _products = await FoodApiService.searchProductsSmart(query);
      if (_products.isEmpty) {
        _error = 'No se encontraron productos para "$query"';
      }
    } catch (e) {
      _error = 'Error al buscar productos: $e';
      _products = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar productos por defecto (huevos)
  Future<void> loadDefaultProducts() async {
    await searchProducts('huevo');
  }

  // Limpiar búsqueda
  void clearProducts() {
    _products = [];
    _error = '';
    _lastSearch = '';
    notifyListeners();
  }

  // Obtener producto por ID
  Product? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Obtener productos por categoría
  List<Product> getProductsByCategory(String category) {
    final categoryLower = category.toLowerCase();
    return _products.where((product) {
      return product.name.toLowerCase().contains(categoryLower) ||
          _matchesCategory(categoryLower, product.name.toLowerCase());
    }).toList();
  }

  // Helper para categorías
  bool _matchesCategory(String category, String productName) {
    final categoryMap = {
      'leche': ['leche', 'lácteo', 'yogur'],
      'pan': ['pan', 'baguette', 'integral'],
      'pollo': ['pollo', 'pechuga', 'muslo'],
      'huevo': ['huevo', 'egg'],
      'fruta': ['manzana', 'plátano', 'fruta'],
      'arroz': ['arroz'],
    };

    for (var cat in categoryMap.entries) {
      if (cat.value.any((keyword) => category.contains(keyword))) {
        return cat.value.any((keyword) => productName.contains(keyword));
      }
    }

    return false;
  }

  // Cargar productos populares (varias categorías)
  Future<void> loadPopularProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Combinar productos de diferentes categorías
      final List<Product> allProducts = [];

      // Huevos (siempre presentes)
      final eggs = await FoodApiService.searchProductsSmart('huevo');
      allProducts.addAll(eggs.take(3));

      // Lácteos
      final dairy = await FoodApiService.searchProductsSmart('leche');
      allProducts.addAll(dairy.take(2));

      // Pan
      final bread = await FoodApiService.searchProductsSmart('pan');
      allProducts.addAll(bread.take(2));

      _products = allProducts;

      if (_products.isEmpty) {
        _error = 'No se pudieron cargar productos populares';
      }
    } catch (e) {
      _error = 'Error al cargar productos populares: $e';
      _products = FoodApiService.getMockProducts('huevo').take(5).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void loadProducts() {}
}
import 'package:flutter/material.dart';
import '../services/food_api_service.dart';
import '../models/product_model.dart';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> _products = [];
  bool _isLoading = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadInitialProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  Future<void> _loadInitialProducts() async {
    setState(() => _isLoading = true);
    try {
      // ✅ USAR EL NUEVO MÉTODO INTELIGENTE
      final products = await FoodApiService.searchProductsSmart('huevo');
      setState(() => _products = products);
    } catch (e) {
      _loadExampleProducts();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchProducts() async {
    if (_searchQuery.isEmpty) {
      await _loadInitialProducts();
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ✅ USAR EL NUEVO MÉTODO INTELIGENTE
      final products = await FoodApiService.searchProductsSmart(_searchQuery);
      setState(() => _products = products);

      // ✅ MOSTRAR MENSAJE INFORMATIVO MEJORADO
      if (products.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${products.length} productos encontrados'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🔍 No se encontraron productos para "$_searchQuery"'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error en búsqueda: $e');
      _loadExampleProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🔄 Mostrando catálogo local'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _loadExampleProducts() {
    setState(() {
      _products = FoodApiService.getMockProducts(_searchQuery); // ✅ MÉTODO PÚBLICO
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _loadInitialProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Catálogo de Productos'),
        backgroundColor: Colors.orange,
        actions: [
          if (_searchQuery.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear),
              onPressed: _clearSearch,
              tooltip: 'Limpiar búsqueda',
            ),
        ],
      ),
      body: Column(
        children: [
          // ✅ BARRA DE BÚSQUEDA MEJORADA
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Buscar productos...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    hintText: 'huevo, leche, pan, pollo, fruta, arroz...',
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.clear),
                      onPressed: _clearSearch,
                    )
                        : null,
                  ),
                  onSubmitted: (_) => _searchProducts(),
                ),
                SizedBox(height: 10),
                // ✅ BOTONES DE BÚSQUEDA RÁPIDA
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildQuickSearchChip('🥚 Huevos'),
                      _buildQuickSearchChip('🥛 Leche'),
                      _buildQuickSearchChip('🍞 Pan'),
                      _buildQuickSearchChip('🍗 Pollo'),
                      _buildQuickSearchChip('🍎 Frutas'),
                      _buildQuickSearchChip('🍚 Arroz'),
                      _buildQuickSearchChip('🥛 Yogur'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Buscando productos...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
                : _products.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
                  SizedBox(height: 16),
                  Text(
                    'No se encontraron productos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Intenta con otra búsqueda',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loadExampleProducts,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Ver Catálogo de Ejemplo'),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return _buildProductCard(product);
              },
            ),
          ),
        ],
      ),
      // ✅ BOTÓN FLOTANTE PARA BÚSQUEDA RÁPIDA
      floatingActionButton: _searchQuery.isNotEmpty
          ? FloatingActionButton(
        onPressed: _searchProducts,
        backgroundColor: Colors.orange,
        child: Icon(Icons.search),
        tooltip: 'Buscar nuevamente',
      )
          : null,
    );
  }

  // ✅ WIDGET PARA BÚSQUEDA RÁPIDA
  Widget _buildQuickSearchChip(String label) {
    final query = label.split(' ')[1].toLowerCase(); // Tomar solo la palabra después del emoji
    return Container(
      margin: EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        onPressed: () {
          _searchController.text = query;
          _searchProducts();
        },
        backgroundColor: Colors.orange[50],
        labelStyle: TextStyle(color: Colors.orange[800]),
      ),
    );
  }

  // ✅ TARJETA DE PRODUCTO MEJORADA
  Widget _buildProductCard(Product product) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ÍCONO DEL PRODUCTO
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Center(
                child: _getProductIcon(product.name),
              ),
            ),

            SizedBox(width: 16),

            // INFORMACIÓN DEL PRODUCTO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 4),

                  Text(
                    product.brand,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),

                  SizedBox(height: 8),

                  // INFORMACIÓN NUTRICIONAL
                  Row(
                    children: [
                      _buildNutrientChip('${product.calories.toStringAsFixed(0)} cal'),
                      SizedBox(width: 8),
                      if (product.nutrients['proteínas']! > 0)
                        _buildNutrientChip('${product.nutrients['proteínas']?.toStringAsFixed(1)}g prot'),
                    ],
                  ),

                  SizedBox(height: 8),

                  // PRECIO Y BOTÓN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),

                      ElevatedButton.icon(
                        onPressed: () => _addToCart(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        icon: Icon(Icons.add_shopping_cart, size: 16),
                        label: Text('Añadir'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ ÍCONO DINÁMICO SEGÚN EL PRODUCTO
  Widget _getProductIcon(String productName) {
    final name = productName.toLowerCase();

    if (name.contains('huevo')) return Icon(Icons.egg_alt, color: Colors.orange, size: 30);
    if (name.contains('leche')) return Icon(Icons.local_drink, color: Colors.blue, size: 30);
    if (name.contains('pan')) return Icon(Icons.bakery_dining, color: Colors.brown, size: 30);
    if (name.contains('pollo')) return Icon(Icons.kebab_dining, color: Colors.red, size: 30);
    if (name.contains('fruta') || name.contains('manzana') || name.contains('plátano'))
      return Icon(Icons.apple, color: Colors.green, size: 30);
    if (name.contains('arroz')) return Icon(Icons.grain, color: Colors.amber, size: 30);
    if (name.contains('yogur')) return Icon(Icons.breakfast_dining, color: Colors.purple, size: 30);

    return Icon(Icons.shopping_basket, color: Colors.grey, size: 30);
  }

  // ✅ CHIP DE NUTRIENTES
  Widget _buildNutrientChip(String text) {
    return Chip(
      label: Text(
        text,
        style: TextStyle(fontSize: 11),
      ),
      backgroundColor: Colors.blue[50],
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  // ✅ AÑADIR AL CARRITO
  void _addToCart(Product product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${product.name}" añadido al carrito'),
        duration: Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            // Aquí iría la lógica para remover del carrito
          },
        ),
      ),
    );
  }
}
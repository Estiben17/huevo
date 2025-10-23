import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart'; // ✅ IMPORTAR USER_MODEL
import 'products_screen.dart'; // ✅ IMPORTAR PRODUCTS_SCREEN
import 'orders_screen.dart'; // ✅ IMPORTAR ORDERS_SCREEN
import 'cart_screen.dart'; // ✅ IMPORTAR CART_SCREEN

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Huevos de Sofi'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Notificaciones - Próximamente')),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => authProvider.signOut(),
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      drawer: _buildDrawer(context, user),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header de bienvenida
            _buildWelcomeHeader(user),

            SizedBox(height: 20),

            // Estadísticas rápidas
            if (user?.role == 'administrador') _buildAdminStats(),

            // Acciones principales
            _buildQuickActions(context, user),

            SizedBox(height: 20),

            // Productos destacados
            _buildFeaturedProducts(context),

            SizedBox(height: 20),

            // Estado del sistema
            _buildSystemStatus(),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  // DRAWER DE NAVEGACIÓN
  Widget _buildDrawer(BuildContext context, UserModel? user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.orange,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.egg_alt, color: Colors.orange),
                  radius: 30,
                ),
                SizedBox(height: 10),
                Text(
                  user?.name ?? 'Usuario',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.home),
            title: Text('Inicio'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.shopping_basket),
            title: Text('Productos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProductsScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.shopping_cart),
            title: Text('Mi Carrito'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CartScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.history),
            title: Text('Mis Pedidos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => OrdersScreen()),
              );
            },
          ),
          if (user?.role == 'administrador') ...[
            Divider(),
            ListTile(
              leading: Icon(Icons.bar_chart),
              title: Text('Reportes'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Reportes - Próximamente')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.people),
              title: Text('Gestión de Usuarios'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gestión de usuarios - Próximamente')),
                );
              },
            ),
          ],
          Divider(),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text('Configuración'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Configuración - Próximamente')),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.help),
            title: Text('Ayuda'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ayuda - Próximamente')),
              );
            },
          ),
        ],
      ),
    );
  }

  // HEADER DE BIENVENIDA
  Widget _buildWelcomeHeader(UserModel? user) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Row(
          children: [
            Icon(
              Icons.egg_alt,
              size: 60,
              color: Colors.orange,
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Bienvenido/a, ${user?.name ?? 'Usuario'}!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Chip(
                    label: Text(
                      user?.role.toUpperCase() ?? 'CLIENTE',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.orange,
                  ),
                  SizedBox(height: 8),
                  Text(
                    '¿Qué te gustaría hacer hoy?',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ESTADÍSTICAS PARA ADMIN
  Widget _buildAdminStats() {
    return Card(
      color: Colors.purple[50],
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📊 Panel Administrativo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.purple[800],
              ),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('15', 'Pedidos Hoy'),
                _buildStatItem('8', 'Productos'),
                _buildStatItem('3', 'Nuevos Clientes'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.purple[700],
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // ACCIONES RÁPIDAS
  Widget _buildQuickActions(BuildContext context, UserModel? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '⚡ Acciones Rápidas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildActionCard(
              context,
              Icons.shopping_basket,
              'Buscar Productos',
              Colors.orange,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductsScreen())),
            ),
            _buildActionCard(
              context,
              Icons.shopping_cart,
              'Mi Carrito',
              Colors.green,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => CartScreen())),
            ),
            _buildActionCard(
              context,
              Icons.history,
              'Mis Pedidos',
              Colors.blue,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrdersScreen())),
            ),
            if (user?.role == 'administrador')
              _buildActionCard(
                context,
                Icons.bar_chart,
                'Reportes',
                Colors.purple,
                    () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Reportes - Próximamente')),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PRODUCTOS DESTACADOS
  Widget _buildFeaturedProducts(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '⭐ Productos Destacados',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildFeaturedProductItem('Huevos Frescos', '12.50', Icons.egg_alt),
              _buildFeaturedProductItem('Huevos Orgánicos', '15.00', Icons.eco),
              _buildFeaturedProductItem('Huevos Omega-3', '14.50', Icons.favorite),
              _buildFeaturedProductItem('Leche Entera', '8.50', Icons.local_drink),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedProductItem(String name, String price, IconData icon) {
    return Container(
      width: 140,
      margin: EdgeInsets.only(right: 12),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.orange),
              SizedBox(height: 8),
              Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                maxLines: 2,
              ),
              SizedBox(height: 4),
              Text(
                '\$$price',
                style: TextStyle(
                  color: Colors.green[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ESTADO DEL SISTEMA
  Widget _buildSystemStatus() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔧 Estado del Sistema',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 12),
            _buildStatusItem(Icons.check_circle, 'Sistema', 'Operativo', Colors.green),
            _buildStatusItem(Icons.cloud, 'Base de Datos', 'Conectada', Colors.green),
            _buildStatusItem(Icons.shopping_basket, 'Productos', 'Disponibles', Colors.green),
            _buildStatusItem(Icons.payment, 'Pagos', 'Habilitados', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(IconData icon, String title, String status, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 12),
          Expanded(child: Text(title)),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // BOTÓN FLOTANTE
  Widget _buildFloatingActionButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProductsScreen()),
        );
      },
      backgroundColor: Colors.orange,
      child: Icon(Icons.search),
      tooltip: 'Buscar Productos',
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AdminScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Panel Administrador'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bienvenido, ${user?.name ?? 'Administrador'}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Rol: ${user?.role == 'admin' ? 'Administrador' : 'Usuario'}',
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: GridView(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                children: [
                  _buildAdminCard(
                    icon: Icons.people,
                    title: 'Gestionar\nClientes',
                    color: Colors.blue,
                    onTap: () {
                      // Navegar a gestión de clientes
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gestión de clientes - Próximamente')),
                      );
                    },
                  ),
                  _buildAdminCard(
                    icon: Icons.list_alt,
                    title: 'Gestionar\nPedidos',
                    color: Colors.green,
                    onTap: () {
                      // Navegar a gestión de pedidos
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gestión de pedidos - Próximamente')),
                      );
                    },
                  ),
                  _buildAdminCard(
                    icon: Icons.analytics,
                    title: 'Ver\nReportes',
                    color: Colors.purple,
                    onTap: () {
                      // Navegar a reportes
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Reportes - Próximamente')),
                      );
                    },
                  ),
                  _buildAdminCard(
                    icon: Icons.inventory,
                    title: 'Gestionar\nProductos',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.pushNamed(context, '/products');
                    },
                  ),
                  _buildAdminCard(
                    icon: Icons.settings,
                    title: 'Configuración',
                    color: Colors.grey,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Configuración - Próximamente')),
                      );
                    },
                  ),
                  _buildAdminCard(
                    icon: Icons.bar_chart,
                    title: 'Estadísticas',
                    color: Colors.red,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Estadísticas - Próximamente')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: color,
              ),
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
}
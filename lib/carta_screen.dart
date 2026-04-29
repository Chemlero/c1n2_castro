import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CartaScreen extends StatefulWidget {
  const CartaScreen({super.key});

  @override
  State<CartaScreen> createState() => _CartaScreenState();
}

class _CartaScreenState extends State<CartaScreen> {
  String _categoriaSeleccionada = 'Todos';
  final TextEditingController _busquedaController =
      TextEditingController(); // Controlador para búsqueda

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carta de Productos'),
        backgroundColor: Colors.brown[400],
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.brown[50],
              ),
              onChanged: (value) => setState(() {}), // Actualizar al escribir
            ),
          ),
          // Filtro por categoría
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(8),
              children:
                  [
                    'Todos',
                    'Cafés calientes',
                    'Cafés fríos',
                    'Postres',
                    'Snacks',
                    'Bebidas frías',
                  ].map((categoria) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(categoria),
                        selected: _categoriaSeleccionada == categoria,
                        onSelected: (selected) {
                          setState(() {
                            _categoriaSeleccionada = categoria;
                          });
                        },
                        backgroundColor: Colors.brown[100],
                        selectedColor: Colors.brown[400],
                        labelStyle: TextStyle(
                          color: _categoriaSeleccionada == categoria
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
          // Lista de productos
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('Productos')
                  .where('disponibilidad', isEqualTo: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No hay productos disponibles.'),
                  );
                }
                // Filtrar por categoría y nombre
                final productosFiltrados = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final coincideCategoria =
                      _categoriaSeleccionada == 'Todos' ||
                      data['categoria'] == _categoriaSeleccionada;
                  final nombre = data['nombre']?.toString().toLowerCase() ?? '';
                  final busqueda = _busquedaController.text.toLowerCase();
                  final coincideBusqueda =
                      busqueda.isEmpty || nombre.contains(busqueda);
                  return coincideCategoria && coincideBusqueda;
                }).toList();

                if (productosFiltrados.isEmpty) {
                  return const Center(
                    child: Text(
                      'No se encontraron productos con esos criterios.',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: productosFiltrados.length,
                  itemBuilder: (context, index) {
                    final producto = productosFiltrados[index];
                    final data = producto.data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.brown[100],
                          child: Icon(
                            _obtenerIconoCategoria(data['categoria']),
                            color: Colors.brown,
                          ),
                        ),
                        title: Text(
                          data['nombre'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${data['tamano'] ?? ''} - S/. ${data['precio']?.toStringAsFixed(2) ?? '0.00'}',
                            ),
                            Text(
                              data['disponibilidad']
                                  ? '✅ Disponible'
                                  : '❌ No disponible',
                              style: TextStyle(
                                color: data['disponibilidad']
                                    ? Colors.green
                                    : Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        trailing: Text(
                          data['categoria'] ?? '',
                          style: TextStyle(
                            color: Colors.brown[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _obtenerIconoCategoria(String categoria) {
    switch (categoria) {
      case 'Cafés calientes':
        return Icons.coffee;
      case 'Cafés fríos':
        return Icons.ac_unit;
      case 'Postres':
        return Icons.cake;
      case 'Snacks':
        return Icons.fastfood;
      case 'Bebidas frías':
        return Icons.local_drink;
      default:
        return Icons.food_bank;
    }
  }
}

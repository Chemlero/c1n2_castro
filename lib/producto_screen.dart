import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductoScreen extends StatefulWidget {
  const ProductoScreen({super.key});

  @override
  State<ProductoScreen> createState() => _ProductoScreenState();
}

class _ProductoScreenState extends State<ProductoScreen> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _busquedaController = TextEditingController();
  String? _categoriaSeleccionada;
  String? _tamanoSeleccionado;
  bool _disponibilidad = true;
  String? _idSeleccionado;

  // Listas con mayúsculas iniciales para coincidir con los datos de Firestore
  final List<String> _categorias = [
    'Cafés calientes',
    'Cafés fríos',
    'Postres',
    'Snacks',
    'Bebidas frías',
  ];

  final List<String> _tamanos = ['Pequeño', 'Mediano', 'Grande'];

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  bool _validarCampos() {
    if (_nombreController.text.isEmpty ||
        _precioController.text.isEmpty ||
        _categoriaSeleccionada == null ||
        _tamanoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, complete todos los campos")),
      );
      return false;
    }
    return true;
  }

  void _limpiarFormulario() {
    setState(() {
      _nombreController.clear();
      _precioController.clear();
      _categoriaSeleccionada = null;
      _tamanoSeleccionado = null;
      _disponibilidad = true;
      _idSeleccionado = null;
    });
  }

  Future<void> _createProducto() async {
    if (!_validarCampos()) return;
    final datos = {
      'nombre': _nombreController.text,
      'categoria': _categoriaSeleccionada!,
      'tamaño': _tamanoSeleccionado!,
      'precio': double.parse(_precioController.text),
      'disponibilidad': _disponibilidad,
    };
    try {
      await FirebaseFirestore.instance.collection('Productos').add(datos);
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Producto agregado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al crear producto: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateProducto(String id) async {
    if (!_validarCampos()) return;
    final datos = {
      'nombre': _nombreController.text,
      'categoria': _categoriaSeleccionada!,
      'tamaño': _tamanoSeleccionado!,
      'precio': double.parse(_precioController.text),
      'disponibilidad': _disponibilidad,
    };
    try {
      await FirebaseFirestore.instance
          .collection('Productos')
          .doc(id)
          .update(datos);
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Producto actualizado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al actualizar producto: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteProducto(String id) async {
    try {
      await FirebaseFirestore.instance.collection('Productos').doc(id).delete();
      if (_idSeleccionado == id) {
        _limpiarFormulario();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Producto eliminado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al eliminar producto: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Productos'),
        backgroundColor: Colors.brown[700],
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _nombreController,
                      decoration: InputDecoration(
                        labelText: 'Nombre del producto',
                        prefixIcon: const Icon(Icons.coffee),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _categoriaSeleccionada,
                      items: _categorias.map((String categoria) {
                        return DropdownMenuItem<String>(
                          value: categoria,
                          child: Text(categoria),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _categoriaSeleccionada = value),
                      decoration: InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: const Icon(Icons.category),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      isExpanded: true,
                      hint: const Text('Seleccione una categoría'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _tamanoSeleccionado,
                      items: _tamanos.map((String tamano) {
                        return DropdownMenuItem<String>(
                          value: tamano,
                          child: Text(tamano),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _tamanoSeleccionado = value),
                      decoration: InputDecoration(
                        labelText: 'Tamaño/Presentación',
                        prefixIcon: const Icon(Icons.straighten),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      isExpanded: true,
                      hint: const Text('Seleccione un tamaño'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _precioController,
                      decoration: InputDecoration(
                        labelText: 'Precio (S/. )',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Disponible'),
                      value: _disponibilidad,
                      onChanged: (value) =>
                          setState(() => _disponibilidad = value),
                      secondary: const Icon(Icons.check_circle_outline),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(
                          _idSeleccionado == null ? Icons.add : Icons.save,
                        ),
                        label: Text(
                          _idSeleccionado == null
                              ? 'Agregar Producto'
                              : 'Actualizar Producto',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _idSeleccionado == null
                              ? Colors.green[700]
                              : Colors.blue[700],
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          if (_idSeleccionado == null) {
                            _createProducto();
                          } else {
                            _updateProducto(_idSeleccionado!);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Lista de Productos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) => setState(() {}),
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('Productos')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No hay productos registrados.'),
                  );
                }
                final productosFiltrados = snapshot.data!.docs.where((
                  producto,
                ) {
                  final data = producto.data() as Map<String, dynamic>;
                  final nombre = data['nombre']?.toString().toLowerCase() ?? '';
                  final busqueda = _busquedaController.text.toLowerCase();
                  return nombre.contains(busqueda);
                }).toList();

                if (productosFiltrados.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No se encontraron productos con ese nombre.'),
                  );
                }

                return Column(
                  children: productosFiltrados.map((producto) {
                    final data = producto.data() as Map<String, dynamic>;
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.brown,
                          child: Icon(Icons.coffee_maker, color: Colors.white),
                        ),
                        title: Text(
                          data['nombre'] ?? 'Sin nombre',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Categoría: ${data['categoria'] ?? '---'}'),
                            Text('Tamaño: ${data['tamaño'] ?? '---'}'),
                            Text(
                              'Precio: S/. ${data['precio']?.toStringAsFixed(2) ?? '0.00'}',
                            ),
                            Text(
                              data['disponibilidad']
                                  ? 'Disponible'
                                  : 'No disponible',
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                setState(() {
                                  _idSeleccionado = producto.id;
                                  _nombreController.text = data['nombre'] ?? '';
                                  // Validar que la categoría exista en la lista
                                  _categoriaSeleccionada =
                                      _categorias.contains(data['categoria'])
                                      ? data['categoria']
                                      : null;
                                  // Validar que el tamaño exista en la lista
                                  _tamanoSeleccionado =
                                      _tamanos.contains(data['tamano'])
                                      ? data['tamano']
                                      : null;
                                  _precioController.text =
                                      data['precio']?.toString() ?? '';
                                  _disponibilidad =
                                      data['disponibilidad'] ?? true;
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteProducto(producto.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

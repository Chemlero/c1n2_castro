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
  final TextEditingController _marcaController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _busquedaController = TextEditingController();
  String? _categoriaSeleccionada;
  bool _disponibilidad = true;
  String? _idSeleccionado;

  final List<String> _categorias = [
    'Herramientas manuales',
    'Herramientas eléctricas',
    'Materiales de construcción',
    'Pintura',
    'Electricidad',
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _marcaController.dispose();
    _stockController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  bool _esNombreValido(String nombre) {
    // Verifica que el nombre no esté vacío y tenga al menos 3 caracteres
    return nombre.isNotEmpty && nombre.length >= 3;
  }

  bool _esPrecioValido(String precio) {
    // Verifica que el precio sea un número válido y positivo
    final numero = double.tryParse(precio);
    return numero != null && numero > 0;
  }

  bool _esNumeroValido(String texto) {
    // Verifica si el texto es un número válido (entero o decimal)
    if (texto.isEmpty) return false;
    return double.tryParse(texto) != null;
  }

  bool _validarCampos() {
    if (_nombreController.text.isEmpty ||
        _precioController.text.isEmpty ||
        _marcaController.text.isEmpty ||
        _stockController.text.isEmpty ||
        _categoriaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor, complete todos los campos obligatorios"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validar nombre (mínimo 3 caracteres)
    if (!_esNombreValido(_nombreController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("El nombre debe tener al menos 3 caracteres"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validar que el precio sea un número positivo
    if (!_esPrecioValido(_precioController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("El precio debe ser un número positivo"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validar que el stock sea un número entero válido
    if (int.tryParse(_stockController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("El stock debe ser un número entero válido"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  void _limpiarFormulario() {
    setState(() {
      _nombreController.clear();
      _precioController.clear();
      _marcaController.clear();
      _stockController.clear();
      _categoriaSeleccionada = null;
      _disponibilidad = true;
      _idSeleccionado = null;
    });
  }

  Future<void> _createProducto() async {
    if (!_validarCampos()) return;
    final datos = {
      'nombre': _nombreController.text,
      'categoria': _categoriaSeleccionada!,
      'marca': _marcaController.text,
      'precio': double.parse(_precioController.text),
      'stock': int.parse(_stockController.text),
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
      'marca': _marcaController.text,
      'precio': double.parse(_precioController.text),
      'stock': int.parse(_stockController.text),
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
        backgroundColor: const Color(0xFFF3B940),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF3B940),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              color: const Color(0xFFEEA23A),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _nombreController,
                      decoration: InputDecoration(
                        labelText: 'Nombre del producto',
                        prefixIcon: const Icon(Icons.inventory),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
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
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                      isExpanded: true,
                      hint: const Text('Seleccione una categoría'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _marcaController,
                      decoration: InputDecoration(
                        labelText: 'Marca',
                        prefixIcon: const Icon(Icons.branding_watermark),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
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
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _stockController,
                      decoration: InputDecoration(
                        labelText: 'Stock disponible',
                        prefixIcon: const Icon(Icons.storage),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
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
                          color: Colors.white,
                        ),
                        label: Text(
                          _idSeleccionado == null
                              ? 'Agregar Producto'
                              : 'Actualizar Producto',
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF32667F),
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
                color: Colors.black,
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
                filled: true,
                fillColor: const Color(0xFFEA8B33),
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
                    child: Text(
                      'No hay productos registrados.',
                      style: TextStyle(color: Colors.black),
                    ),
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
                    child: Text(
                      'No se encontraron productos con ese nombre.',
                      style: TextStyle(color: Colors.black),
                    ),
                  );
                }

                return Column(
                  children: productosFiltrados.map((producto) {
                    final data = producto.data() as Map<String, dynamic>;
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      color: const Color(0xFFEEA23A),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF32667F),
                          child: Icon(Icons.inventory, color: Colors.white),
                        ),
                        title: Text(
                          data['nombre'] ?? 'Sin nombre',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Categoría: ${data['categoria'] ?? '---'}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              'Marca: ${data['marca'] ?? '---'}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              'Precio: S/. ${data['precio']?.toStringAsFixed(2) ?? '0.00'}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              'Stock: ${data['stock'] ?? 0}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              data['disponibilidad'] == true
                                  ? 'Disponible'
                                  : 'No disponible',
                              style: const TextStyle(color: Colors.black),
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
                                  _categoriaSeleccionada =
                                      _categorias.contains(data['categoria'])
                                      ? data['categoria']
                                      : null;
                                  _marcaController.text = data['marca'] ?? '';
                                  _precioController.text =
                                      data['precio']?.toString() ?? '';
                                  _stockController.text =
                                      data['stock']?.toString() ?? '';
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

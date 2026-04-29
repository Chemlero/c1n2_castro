import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProveedorScreen extends StatefulWidget {
  const ProveedorScreen({super.key});

  @override
  State<ProveedorScreen> createState() => _ProveedorScreenState();
}

class _ProveedorScreenState extends State<ProveedorScreen> {
  final TextEditingController _razonSocialController = TextEditingController();
  final TextEditingController _rucController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _contactoController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _busquedaController = TextEditingController();
  String? _categoriaSeleccionada;
  String? _idSeleccionado;

  final List<String> _categorias = [
    'Herramientas',
    'Materiales de construcción',
    'Pinturas',
    'Equipos eléctricos',
    'Insumos varios',
  ];

  @override
  void dispose() {
    _razonSocialController.dispose();
    _rucController.dispose();
    _direccionController.dispose();
    _contactoController.dispose();
    _correoController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  bool _esRucValido(String ruc) {
    // Verifica que el RUC tenga exactamente 11 dígitos numéricos
    final regex = RegExp(r'^\d{11}$');
    return regex.hasMatch(ruc);
  }

  bool _esTelefonoValido(String telefono) {
    // Verifica que el contacto sea un número de teléfono válido (exactamente 9 dígitos)
    final regex = RegExp(r'^\d{9}$');
    return regex.hasMatch(telefono);
  }

  bool _esEmailValido(String email) {
    // Verifica que el email tenga un formato válido (con @ y .)
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return regex.hasMatch(email);
  }

  bool _validarCampos() {
    if (_razonSocialController.text.isEmpty ||
        _rucController.text.isEmpty ||
        _direccionController.text.isEmpty ||
        _contactoController.text.isEmpty ||
        _correoController.text.isEmpty ||
        _categoriaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor, complete todos los campos"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validar RUC (11 dígitos numéricos)
    if (!_esRucValido(_rucController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("El RUC debe tener exactamente 11 dígitos numéricos"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validar contacto (exactamente 9 dígitos)
    if (!_esTelefonoValido(_contactoController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "El contacto debe tener exactamente 9 dígitos numéricos",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validar email (formato válido)
    if (!_esEmailValido(_correoController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "El correo debe tener un formato válido (ejemplo: proveedor@gmail.com)",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  void _limpiarFormulario() {
    setState(() {
      _razonSocialController.clear();
      _rucController.clear();
      _direccionController.clear();
      _contactoController.clear();
      _correoController.clear();
      _categoriaSeleccionada = null;
      _idSeleccionado = null;
    });
  }

  Future<void> _createProveedor() async {
    if (!_validarCampos()) return;
    final datos = {
      'razón_social': _razonSocialController.text.trim(),
      'RUC': _rucController.text.trim(),
      'dirección': _direccionController.text.trim(),
      'contacto': _contactoController.text.trim(),
      'correo_electronico': _correoController.text.trim(),
      'categoria': _categoriaSeleccionada!,
    };
    try {
      await FirebaseFirestore.instance.collection('Proveedor').add(datos);
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Proveedor agregado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al crear proveedor: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateProveedor(String id) async {
    if (!_validarCampos()) return;
    final datos = {
      'razón_social': _razonSocialController.text.trim(),
      'RUC': _rucController.text.trim(),
      'dirección': _direccionController.text.trim(),
      'contacto': _contactoController.text.trim(),
      'correo_electronico': _correoController.text.trim(),
      'categoria': _categoriaSeleccionada!,
    };
    try {
      await FirebaseFirestore.instance
          .collection('Proveedor')
          .doc(id)
          .update(datos);
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Proveedor actualizado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al actualizar proveedor: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteProveedor(String id) async {
    try {
      await FirebaseFirestore.instance.collection('Proveedor').doc(id).delete();
      if (_idSeleccionado == id) {
        _limpiarFormulario();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Proveedor eliminado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al eliminar proveedor: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Proveedores'),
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
                      controller: _razonSocialController,
                      decoration: InputDecoration(
                        labelText: 'Razón Social',
                        prefixIcon: const Icon(Icons.business),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _rucController,
                      decoration: InputDecoration(
                        labelText: 'RUC',
                        prefixIcon: const Icon(Icons.credit_card),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 11,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _direccionController,
                      decoration: InputDecoration(
                        labelText: 'Dirección',
                        prefixIcon: const Icon(Icons.location_on),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _contactoController,
                      decoration: InputDecoration(
                        labelText: 'Contacto (Teléfono)',
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                      keyboardType: TextInputType.phone,
                      maxLength: 9,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _correoController,
                      decoration: InputDecoration(
                        labelText: 'Correo Electrónico',
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEA8B33),
                      ),
                      keyboardType: TextInputType.emailAddress,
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
                              ? 'Agregar Proveedor'
                              : 'Actualizar Proveedor',
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF32667F),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          if (_idSeleccionado == null) {
                            _createProveedor();
                          } else {
                            _updateProveedor(_idSeleccionado!);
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
              'Lista de Proveedores',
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
                labelText: 'Buscar por razón social',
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
                  .collection('Proveedor')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No hay proveedores registrados.',
                      style: TextStyle(color: Colors.black),
                    ),
                  );
                }
                final proveedoresFiltrados = snapshot.data!.docs.where((
                  proveedor,
                ) {
                  final data = proveedor.data() as Map<String, dynamic>;
                  final razonSocial =
                      data['razón_social']?.toString().toLowerCase() ?? '';
                  final busqueda = _busquedaController.text.toLowerCase();
                  return razonSocial.contains(busqueda);
                }).toList();

                if (proveedoresFiltrados.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No se encontraron proveedores con esa razón social.',
                      style: TextStyle(color: Colors.black),
                    ),
                  );
                }

                return Column(
                  children: proveedoresFiltrados.map((proveedor) {
                    final data = proveedor.data() as Map<String, dynamic>;
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      color: const Color(0xFFEEA23A),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF32667F),
                          child: Icon(
                            Icons.local_shipping,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          data['razón_social'] ?? 'Sin nombre',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RUC: ${data['RUC'] ?? '---'}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              'Categoría: ${data['categoria'] ?? '---'}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              'Contacto: ${data['contacto'] ?? '---'}',
                              style: const TextStyle(color: Colors.black),
                            ),
                            Text(
                              'Correo: ${data['correo_electronico'] ?? '---'}',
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
                                  _idSeleccionado = proveedor.id;
                                  _razonSocialController.text =
                                      data['razón_social'] ?? '';
                                  _rucController.text = data['RUC'] ?? '';
                                  _direccionController.text =
                                      data['dirección'] ?? '';
                                  _contactoController.text =
                                      data['contacto'] ?? '';
                                  _correoController.text =
                                      data['correo_electronico'] ?? '';
                                  _categoriaSeleccionada =
                                      _categorias.contains(data['categoria'])
                                      ? data['categoria']
                                      : null;
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteProveedor(proveedor.id),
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

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmpleadoScreen extends StatefulWidget {
  const EmpleadoScreen({super.key});

  @override
  State<EmpleadoScreen> createState() => _EmpleadoScreenState();
}

class _EmpleadoScreenState extends State<EmpleadoScreen> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _dniController = TextEditingController();
  final TextEditingController _cargoController = TextEditingController();
  final TextEditingController _busquedaController = TextEditingController();
  String? _areaSeleccionada;
  DateTime? _fechaIngreso;
  bool _estado = true;
  String? _idSeleccionado;

  // Lista con mayúscula inicial para coincidir con los datos de Firestore
  final List<String> _areas = ['Barista', 'Caja', 'Cocina', 'Administración'];

  @override
  void dispose() {
    _nombreController.dispose();
    _dniController.dispose();
    _cargoController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  bool _validarCampos() {
    if (_nombreController.text.isEmpty ||
        _dniController.text.isEmpty ||
        _cargoController.text.isEmpty ||
        _areaSeleccionada == null ||
        _fechaIngreso == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor, complete todos los campos"),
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
      _dniController.clear();
      _cargoController.clear();
      _areaSeleccionada = null;
      _fechaIngreso = null;
      _estado = true;
      _idSeleccionado = null;
    });
  }

  Future<void> _createEmpleado() async {
    if (!_validarCampos()) return;
    final datos = {
      'nombre': _nombreController.text.trim(),
      'DNI': _dniController.text.trim(),
      'area': _areaSeleccionada!,
      'cargo': _cargoController.text.trim(),
      'fecha_ingreso': _fechaIngreso!,
      'estado': _estado,
    };
    try {
      await FirebaseFirestore.instance.collection('Personal').add(datos);
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Empleado agregado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al crear empleado: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateEmpleado(String id) async {
    if (!_validarCampos()) return;
    final datos = {
      'nombre': _nombreController.text.trim(),
      'DNI': _dniController.text.trim(),
      'area': _areaSeleccionada!,
      'cargo': _cargoController.text.trim(),
      'fecha_ingreso': _fechaIngreso!,
      'estado': _estado,
    };
    try {
      await FirebaseFirestore.instance
          .collection('Personal')
          .doc(id)
          .update(datos);
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Empleado actualizado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al actualizar empleado: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteEmpleado(String id) async {
    try {
      await FirebaseFirestore.instance.collection('Personal').doc(id).delete();
      if (_idSeleccionado == id) {
        _limpiarFormulario();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Empleado eliminado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al eliminar empleado: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaIngreso ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _fechaIngreso = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Personal'),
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
                        labelText: 'Nombre',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dniController,
                      decoration: InputDecoration(
                        labelText: 'DNI',
                        prefixIcon: const Icon(Icons.badge),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _areaSeleccionada,
                      items: _areas.map((String area) {
                        return DropdownMenuItem<String>(
                          value: area,
                          child: Text(area),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _areaSeleccionada = value),
                      decoration: InputDecoration(
                        labelText: 'Área',
                        prefixIcon: const Icon(Icons.work),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      isExpanded: true,
                      hint: const Text('Seleccione un área'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _cargoController,
                      decoration: InputDecoration(
                        labelText: 'Cargo',
                        prefixIcon: const Icon(Icons.work_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.date_range),
                      title: Text(
                        _fechaIngreso == null
                            ? 'Selecciona fecha de ingreso'
                            : 'Fecha de ingreso: ${_fechaIngreso!.day}/${_fechaIngreso!.month}/${_fechaIngreso!.year}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () => _seleccionarFecha(context),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Activo'),
                      value: _estado,
                      onChanged: (value) => setState(() => _estado = value),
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
                              ? 'Agregar Empleado'
                              : 'Actualizar Empleado',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _idSeleccionado == null
                              ? Colors.green[700]
                              : Colors.blue[700],
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          if (_idSeleccionado == null) {
                            _createEmpleado();
                          } else {
                            _updateEmpleado(_idSeleccionado!);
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
              'Lista de Empleados',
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
                  .collection('Personal')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No hay empleados registrados.'),
                  );
                }
                final empleadosFiltrados = snapshot.data!.docs.where((
                  empleado,
                ) {
                  final data = empleado.data() as Map<String, dynamic>;
                  final nombre = data['nombre']?.toString().toLowerCase() ?? '';
                  final busqueda = _busquedaController.text.toLowerCase();
                  return nombre.contains(busqueda);
                }).toList();

                if (empleadosFiltrados.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No se encontraron empleados con ese nombre.'),
                  );
                }

                return Column(
                  children: empleadosFiltrados.map((empleado) {
                    final data = empleado.data() as Map<String, dynamic>;
                    DateTime fechaIngreso;
                    if (data['fecha_ingreso'] is Timestamp) {
                      fechaIngreso = (data['fecha_ingreso'] as Timestamp)
                          .toDate();
                    } else {
                      fechaIngreso = DateTime.now();
                    }
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.brown,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          data['nombre'] ?? 'Sin nombre',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DNI: ${data['DNI'] ?? '---'}'),
                            Text('Área: ${data['area'] ?? '---'}'),
                            Text('Cargo: ${data['cargo'] ?? '---'}'),
                            Text(
                              'Ingreso: ${fechaIngreso.day}/${fechaIngreso.month}/${fechaIngreso.year}',
                            ),
                            Text(data['estado'] ? 'Activo' : 'Inactivo'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                setState(() {
                                  _idSeleccionado = empleado.id;
                                  _nombreController.text = data['nombre'] ?? '';
                                  _dniController.text = data['DNI'] ?? '';
                                  // Validar que el área exista en la lista
                                  _areaSeleccionada =
                                      _areas.contains(data['area'])
                                      ? data['area']
                                      : null;
                                  _cargoController.text = data['cargo'] ?? '';
                                  _fechaIngreso = fechaIngreso;
                                  _estado = data['estado'] ?? true;
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteEmpleado(empleado.id),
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

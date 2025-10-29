import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MedHubApp());
}

class MedHubApp extends StatelessWidget {
  const MedHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedHub',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MedicamentoListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Medicamento {
  String nombre;
  String marca;
  String descripcion;
  double precio;
  String? imagenPath; // Ruta de la imagen en el dispositivo

  Medicamento({
    required this.nombre,
    required this.marca,
    required this.descripcion,
    required this.precio,
    this.imagenPath,
  });

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'marca': marca,
        'descripcion': descripcion,
        'precio': precio,
        'imagenPath': imagenPath,
      };

  factory Medicamento.fromJson(Map<String, dynamic> json) => Medicamento(
        nombre: json['nombre'],
        marca: json['marca'],
        descripcion: json['descripcion'],
        precio: json['precio'],
        imagenPath: json['imagenPath'],
      );
}

class MedicamentoListScreen extends StatefulWidget {
  const MedicamentoListScreen({super.key});

  @override
  State<MedicamentoListScreen> createState() => _MedicamentoListScreenState();
}

class _MedicamentoListScreenState extends State<MedicamentoListScreen> {
  List<Medicamento> medicamentos = [];
  List<Medicamento> filtro = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarMedicamentos();
    _searchController.addListener(_filtrarMedicamentos);
  }

  void _filtrarMedicamentos() {
    final texto = _searchController.text.toLowerCase();
    setState(() {
      filtro = medicamentos
          .where((med) =>
              med.nombre.toLowerCase().contains(texto) ||
              med.marca.toLowerCase().contains(texto))
          .toList();
    });
  }

  Future<void> _guardarMedicamentos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaJson =
        medicamentos.map((med) => jsonEncode(med.toJson())).toList();
    await prefs.setStringList('medicamentos', listaJson);
  }

  Future<void> _cargarMedicamentos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? listaJson = prefs.getStringList('medicamentos');
    if (listaJson != null) {
      setState(() {
        medicamentos =
            listaJson.map((med) => Medicamento.fromJson(jsonDecode(med))).toList();
        filtro = medicamentos;
      });
    }
  }

  void _agregarMedicamento(Medicamento med) {
    setState(() {
      medicamentos.add(med);
      filtro = medicamentos;
    });
    _guardarMedicamentos();
  }

  void _eliminarMedicamento(int index) {
    setState(() {
      medicamentos.removeAt(index);
      filtro = medicamentos;
    });
    _guardarMedicamentos();
  }

  void _abrirFormulario() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgregarMedicamentoScreen(
          onGuardar: _agregarMedicamento,
        ),
      ),
    );
  }

  void _mostrarDetalles(Medicamento med) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                med.imagenPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(File(med.imagenPath!),
                            height: 180, fit: BoxFit.cover),
                      )
                    : const Icon(Icons.medication, size: 100, color: Colors.teal),
                const SizedBox(height: 20),
                Text(
                  med.nombre,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                const SizedBox(height: 8),
                Text("Marca: ${med.marca}", style: const TextStyle(fontSize: 16)),
                Text("Precio: Q${med.precio.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 16, color: Colors.black87)),
                const SizedBox(height: 10),
                Text(med.descripcion,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: Colors.black54)),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  label: const Text("Cerrar"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('💊 MedHub', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar medicamento...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: filtro.isEmpty
                ? const Center(
                    child: Text("No hay medicamentos aún",
                        style: TextStyle(fontSize: 16)))
                : ListView.builder(
                    itemCount: filtro.length,
                    itemBuilder: (context, index) {
                      final med = filtro[index];
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: Slidable(
                          key: ValueKey(med.nombre),
                          endActionPane: ActionPane(
                            motion: const DrawerMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) => _eliminarMedicamento(index),
                                icon: Icons.delete,
                                backgroundColor: Colors.red.shade400,
                                borderRadius: BorderRadius.circular(12),
                                label: 'Eliminar',
                              ),
                            ],
                          ),
                          child: Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(10),
                              leading: med.imagenPath != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        File(med.imagenPath!),
                                        width: 70,
                                        height: 70,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Icon(Icons.medication,
                                      size: 50, color: Colors.teal),
                              title: Text(med.nombre,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18)),
                              subtitle: Text(
                                  "${med.marca}\nQ${med.precio.toStringAsFixed(2)}",
                                  style: const TextStyle(color: Colors.black54)),
                              onTap: () => _mostrarDetalles(med),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text("Agregar"),
        backgroundColor: Colors.teal,
      ),
    );
  }
}

class AgregarMedicamentoScreen extends StatefulWidget {
  final Function(Medicamento) onGuardar;

  const AgregarMedicamentoScreen({super.key, required this.onGuardar});

  @override
  State<AgregarMedicamentoScreen> createState() =>
      _AgregarMedicamentoScreenState();
}

class _AgregarMedicamentoScreenState extends State<AgregarMedicamentoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _marcaController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  File? _imagen;

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final XFile? imagen = await picker.pickImage(source: ImageSource.gallery);
    if (imagen != null) {
      setState(() {
        _imagen = File(imagen.path);
      });
    }
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      final nuevoMed = Medicamento(
        nombre: _nombreController.text,
        marca: _marcaController.text,
        descripcion: _descripcionController.text,
        precio: double.tryParse(_precioController.text) ?? 0.0,
        imagenPath: _imagen?.path,
      );
      widget.onGuardar(nuevoMed);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Medicamento'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _seleccionarImagen,
                child: _imagen != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(
                          _imagen!,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(Icons.add_a_photo,
                            color: Colors.teal, size: 60),
                      ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.medication),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Ingrese el nombre' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _marcaController,
                decoration: const InputDecoration(
                  labelText: 'Marca',
                  prefixIcon: Icon(Icons.local_hospital),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Ingrese la marca' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: const Text("Guardar"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

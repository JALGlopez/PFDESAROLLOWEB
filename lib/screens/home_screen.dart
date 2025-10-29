import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medhub_new2/models/medicamento.dart';
import 'package:medhub_new2/widgets/medicamento_card.dart';
import 'package:medhub_new2/screens/detalle_medicamento.dart';
import 'package:medhub_new2/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final nombreController = TextEditingController();
  final precioController = TextEditingController();
  final marcaController = TextEditingController();
  final descripcionController = TextEditingController();
  final imagenController = TextEditingController();
  final filtroController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  final api = ApiService(baseUrl: 'https://tuapi.com/api'); // Cambia por tu URL

  List<Medicamento> listaMedicamentos = [];
  List<Medicamento> listaFiltrada = [];

  @override
  void initState() {
    super.initState();
    cargarMedicamentos();
  }

  Future<void> cargarMedicamentos() async {
    try {
      final meds = await api.obtenerMedicamentos();
      setState(() {
        listaMedicamentos = meds;
        listaFiltrada = List.from(listaMedicamentos);
      });
    } catch (e) {
      print('Error al cargar medicamentos: $e');
    }
  }

  void filtrar(String query) {
    setState(() {
      listaFiltrada = listaMedicamentos
          .where((m) =>
              m.nombre.toLowerCase().contains(query.toLowerCase()) ||
              m.marca.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> mostrarFormulario({Medicamento? editar}) async {
    if (editar != null) {
      nombreController.text = editar.nombre;
      precioController.text = editar.precio.toString();
      marcaController.text = editar.marca;
      descripcionController.text = editar.descripcion;
      imagenController.text = editar.imagen ?? '';
    } else {
      nombreController.clear();
      precioController.clear();
      marcaController.clear();
      descripcionController.clear();
      imagenController.clear();
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombreController, decoration: const InputDecoration(labelText: "Nombre")),
            TextField(controller: precioController, decoration: const InputDecoration(labelText: "Precio"), keyboardType: TextInputType.number),
            TextField(controller: marcaController, decoration: const InputDecoration(labelText: "Marca")),
            TextField(controller: descripcionController, decoration: const InputDecoration(labelText: "Descripción")),
            TextField(controller: imagenController, decoration: const InputDecoration(labelText: "URL de imagen (opcional)")),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  imagenController.text = image.path;
                }

                final nuevoMedicamento = Medicamento(
                  id: editar?.id ?? '',
                  nombre: nombreController.text,
                  precio: double.tryParse(precioController.text) ?? 0,
                  marca: marcaController.text,
                  descripcion: descripcionController.text,
                  imagen: imagenController.text,
                );

                try {
                  if (editar != null) {
                    await api.actualizarMedicamento(editar.id, nuevoMedicamento);
                    final index = listaMedicamentos.indexWhere((m) => m.id == editar.id);
                    listaMedicamentos[index] = nuevoMedicamento;
                  } else {
                    final creado = await api.crearMedicamento(nuevoMedicamento);
                    listaMedicamentos.add(creado);
                  }

                  setState(() {
                    listaFiltrada = List.from(listaMedicamentos);
                  });

                  Navigator.pop(context);
                } catch (e) {
                  print('Error al guardar medicamento: $e');
                }
              },
              child: Text(editar != null ? "Actualizar" : "Guardar"),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> eliminarMedicamento(Medicamento med) async {
    try {
      await api.eliminarMedicamento(med.id);
      setState(() {
        listaMedicamentos.remove(med);
        listaFiltrada = List.from(listaMedicamentos);
      });
    } catch (e) {
      print('Error al eliminar medicamento: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[100], // fondo amarillo para prueba
      appBar: AppBar(
        title: const Text("Farmacia - prueba color"),
        backgroundColor: Colors.red, // AppBar rojo para prueba
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: BusquedaMedicamento(listaMedicamentos));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarFormulario(),
        child: const Icon(Icons.add_alert), // icono diferente
        backgroundColor: Colors.green, // botón verde
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: listaFiltrada.isEmpty
            ? const Center(child: Text("No hay medicamentos registrados"))
            : ListView.builder(
                itemCount: listaFiltrada.length,
                itemBuilder: (context, index) {
                  final med = listaFiltrada[index];
                  return MedicamentoCard(
                    medicamento: med,
                    onTap: () => mostrarFormulario(editar: med),
                    onDelete: () => eliminarMedicamento(med),
                  );
                },
              ),
      ),
    );
  }
}

class BusquedaMedicamento extends SearchDelegate {
  final List<Medicamento> lista;
  BusquedaMedicamento(this.lista);

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) {
    final resultados = lista
        .where((m) =>
            m.nombre.toLowerCase().contains(query.toLowerCase()) ||
            m.marca.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: resultados.length,
      itemBuilder: (_, i) {
        final med = resultados[i];
        return ListTile(
          title: Text(med.nombre),
          subtitle: Text("${med.marca} - \$${med.precio.toStringAsFixed(2)}"),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleMedicamento(medicamento: med)));
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) => buildResults(context);
}

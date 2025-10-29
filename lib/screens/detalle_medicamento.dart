import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medhub_new2/models/medicamento.dart';
import 'package:medhub_new2/api_service.dart';

class DetalleMedicamento extends StatefulWidget {
  final Medicamento medicamento;
  const DetalleMedicamento({super.key, required this.medicamento});

  @override
  State<DetalleMedicamento> createState() => _DetalleMedicamentoState();
}

class _DetalleMedicamentoState extends State<DetalleMedicamento> {
  late TextEditingController nombreController;
  late TextEditingController precioController;
  late TextEditingController marcaController;
  late TextEditingController descripcionController;
  late TextEditingController imagenController;

  final ImagePicker picker = ImagePicker();
  final api = ApiService(baseUrl: 'https://tuapi.com/api'); // Cambia por tu URL

  @override
  void initState() {
    super.initState();
    nombreController = TextEditingController(text: widget.medicamento.nombre);
    precioController =
        TextEditingController(text: widget.medicamento.precio.toString());
    marcaController = TextEditingController(text: widget.medicamento.marca);
    descripcionController =
        TextEditingController(text: widget.medicamento.descripcion);
    imagenController =
        TextEditingController(text: widget.medicamento.imagen ?? '');
  }

  Future<void> guardarCambios() async {
    final actualizado = Medicamento(
      id: widget.medicamento.id,
      nombre: nombreController.text,
      precio: double.tryParse(precioController.text) ?? 0,
      marca: marcaController.text,
      descripcion: descripcionController.text,
      imagen: imagenController.text,
    );

    try {
      await api.actualizarMedicamento(widget.medicamento.id, actualizado);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medicamento actualizado")),
      );
      setState(() {
        widget.medicamento.nombre = actualizado.nombre;
        widget.medicamento.precio = actualizado.precio;
        widget.medicamento.marca = actualizado.marca;
        widget.medicamento.descripcion = actualizado.descripcion;
        widget.medicamento.imagen = actualizado.imagen;
      });
    } catch (e) {
      print('Error al actualizar medicamento: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle del Medicamento"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: "Nombre"),
              ),
              TextField(
                controller: precioController,
                decoration: const InputDecoration(labelText: "Precio"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: marcaController,
                decoration: const InputDecoration(labelText: "Marca"),
              ),
              TextField(
                controller: descripcionController,
                decoration: const InputDecoration(labelText: "Descripción"),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: imagenController,
                      decoration: const InputDecoration(
                          labelText: "URL de imagen (opcional)"),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.image),
                    onPressed: () async {
                      final XFile? image =
                          await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setState(() {
                          imagenController.text = image.path;
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: guardarCambios,
                child: const Text("Guardar Cambios"),
              ),
              const SizedBox(height: 20),
              widget.medicamento.imagen != null &&
                      widget.medicamento.imagen!.isNotEmpty
                  ? Image.file(
                      File(widget.medicamento.imagen!),
                      height: 200,
                    )
                  : const SizedBox(),
            ],
          ),
        ),
      ),
    );
  }
}

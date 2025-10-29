import 'dart:io';
import 'package:flutter/material.dart';
import 'package:medhub_new2/models/medicamento.dart';

class MedicamentoCard extends StatelessWidget {
  final Medicamento medicamento;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const MedicamentoCard({
    super.key,
    required this.medicamento,
    required this.onTap,
    required this.onDelete,
  });

  ImageProvider getImagen() {
    if (medicamento.imagen != null && medicamento.imagen!.startsWith('http')) {
      return NetworkImage(medicamento.imagen!);
    } else if (medicamento.imagen != null && medicamento.imagen!.isNotEmpty) {
      return FileImage(File(medicamento.imagen!));
    } else {
      return const AssetImage('assets/default.png');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Image(
          image: getImagen(),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
        title: Text(medicamento.nombre),
        subtitle: Text("${medicamento.marca} - \$${medicamento.precio.toStringAsFixed(2)}"),
        onTap: onTap,
        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
      ),
    );
  }
}

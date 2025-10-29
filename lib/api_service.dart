// lib/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:medhub_new2/models/medicamento.dart';

class ApiService {
  final String baseUrl;

  ApiService({required this.baseUrl});

  // Obtener lista de medicamentos
  Future<List<Medicamento>> obtenerMedicamentos() async {
    final response = await http.get(Uri.parse('$baseUrl/medicamentos'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Medicamento.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar medicamentos');
    }
  }

  // Crear un nuevo medicamento
  Future<Medicamento> crearMedicamento(Medicamento med) async {
    final response = await http.post(
      Uri.parse('$baseUrl/medicamentos'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(med.toJson()),
    );

    if (response.statusCode == 201) {
      return Medicamento.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al crear medicamento');
    }
  }

  // Actualizar medicamento existente
  Future<Medicamento> actualizarMedicamento(String id, Medicamento med) async {
    final response = await http.put(
      Uri.parse('$baseUrl/medicamentos/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(med.toJson()),
    );

    if (response.statusCode == 200) {
      return Medicamento.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al actualizar medicamento');
    }
  }

  // Eliminar medicamento
  Future<void> eliminarMedicamento(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/medicamentos/$id'));

    if (response.statusCode != 204) {
      throw Exception('Error al eliminar medicamento');
    }
  }
}

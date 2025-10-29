class Medicamento {
  String id; // Para la API REST
  String nombre;
  double precio;
  String marca;
  String descripcion;
  String imagen; // Ruta local o URL

  Medicamento({
    this.id = '',
    required this.nombre,
    required this.precio,
    required this.marca,
    required this.descripcion,
    required this.imagen,
  });

  factory Medicamento.fromJson(Map<String, dynamic> json) {
    return Medicamento(
      id: json['id'] ?? '',
      nombre: json['nombre'],
      precio: (json['precio'] as num).toDouble(),
      marca: json['marca'],
      descripcion: json['descripcion'],
      imagen: json['imagen'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'marca': marca,
      'descripcion': descripcion,
      'imagen': imagen,
    };
  }
}

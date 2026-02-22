class Trabajador {
  String id;
  String nombre;
  String profesion;
  double calificacion;
  String imagenUrl;
  final String descripcion;
  Trabajador({
    required this.id,
    required this.nombre,
    required this.profesion,
    required this.calificacion,
    required this.imagenUrl,
    required this.descripcion,
  });

  factory Trabajador.fromMap(Map<String, dynamic> data, String documentId) {
    return Trabajador(
      id: documentId,
      nombre: data['nombre'] ?? '',
      profesion: data['profesion'] ?? '',
      calificacion: (data['calificacion'] as num?)?.toDouble() ?? 0.0,
      imagenUrl: data['imagenUrl'] ?? '',
      descripcion: data['descripcion'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'profesion': profesion,
      'calificacion': calificacion,
      'imagenUrl': imagenUrl,
      'descripcion': descripcion,
    };
  }
}

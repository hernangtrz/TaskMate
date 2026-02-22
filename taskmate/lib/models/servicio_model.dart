class Servicio {
  String id;
  String titulo;
  String descripcion;
  String ubicacion;
  String categoria;
  double precio;
  DateTime hora;
  String estado; // Nuevo campo
  double? calificacion; // Nuevo campo opcional
  String? userId; // Nuevo campo para almacenar el UID del cliente
  String? trabajadorId; // Nuevo campo para almacenar el UID del trabajador

  Servicio({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.ubicacion,
    required this.categoria,
    required this.precio,
    required this.hora,
    this.estado = "pendiente", // Por defecto no está completado
    this.calificacion, // Calificación es opcional
    required this.userId,
    this.trabajadorId, // Este campo es opcional al principio
  });

  factory Servicio.fromMap(Map<String, dynamic> data, String documentId) {
    return Servicio(
      id: documentId,
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      ubicacion: data['ubicacion'] ?? '',
      categoria: data['categoria'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      hora: DateTime.parse(data['hora']),
      estado: data['estado'] ?? '',
      calificacion: (data['calificacion'] as num?)?.toDouble(),
      userId: data['userId'] ?? '',
      trabajadorId: data['trabajadorId'] ?? '', // Se incluye el trabajadorId
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'ubicacion': ubicacion,
      'categoria': categoria,
      'precio': precio,
      'hora': hora.toIso8601String(),
      'estado': estado,
      'calificacion': calificacion,
      'userId': userId,
      'trabajadorId': trabajadorId, // Guardar el ID del trabajador
    };
  }

  Servicio copyWith({
    String? titulo,
    String? descripcion,
    String? ubicacion,
    String? categoria,
    double? precio,
    DateTime? hora,
    String? estado,
    double? calificacion,
    String? userId,
    String? trabajadorId,
  }) {
    return Servicio(
      id: id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      ubicacion: ubicacion ?? this.ubicacion,
      categoria: categoria ?? this.categoria,
      precio: precio ?? this.precio,
      hora: hora ?? this.hora,
      estado: estado ?? this.estado,
      calificacion: calificacion ?? this.calificacion,
      userId: userId ?? this.userId,
      trabajadorId: trabajadorId ?? this.trabajadorId,
    );
  }
}

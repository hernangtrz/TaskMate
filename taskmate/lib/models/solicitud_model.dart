class Solicitud {
  final String id; // ID de la solicitud
  final String servicioId; // ID del servicio relacionado
  final String? trabajadorId; // ID del trabajador que hace la solicitud
  final String? publicadorId; // ID de la persona que publicó el servicio
  final String
      estado; // Estado de la solicitud (pendiente, aceptada, rechazada)
  final String? mensaje; // Mensaje opcional

  Solicitud({
    required this.id,
    required this.servicioId,
    required this.trabajadorId,
    required this.publicadorId, // Se agrega el ID del publicador
    required this.estado,
    this.mensaje,
  });

  // Método para crear una copia de la solicitud
  Solicitud copyWith({
    String? id,
    String? servicioId,
    String? trabajadorId,
    String? publicadorId, // Agregar el campo publicadorId
    String? estado,
    String? mensaje,
  }) {
    return Solicitud(
      id: id ?? this.id,
      servicioId: servicioId ?? this.servicioId,
      trabajadorId: trabajadorId ?? this.trabajadorId,
      publicadorId:
          publicadorId ?? this.publicadorId, // Agregar el campo publicadorId
      estado: estado ?? this.estado,
      mensaje: mensaje ?? this.mensaje,
    );
  }

  // Método para convertir a mapa
  Map<String, dynamic> toMap() {
    return {
      'servicioId': servicioId,
      'trabajadorId': trabajadorId,
      'publicadorId': publicadorId, // Agregar el campo publicadorId
      'estado': estado,
      'mensaje': mensaje,
    };
  }

  // Método para crear desde mapa
  factory Solicitud.fromMap(String id, Map<String, dynamic> map) {
    return Solicitud(
      id: id,
      servicioId: map['servicioId'],
      trabajadorId: map['trabajadorId'],
      publicadorId: map['publicadorId'], // Agregar el campo publicadorId
      estado: map['estado'],
      mensaje: map['mensaje'],
    );
  }
}

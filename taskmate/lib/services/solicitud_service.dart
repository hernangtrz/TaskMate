import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskmate/models/solicitud_model.dart';

class SolicitudService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Método para cargar solicitudes
  Future<List<Solicitud>> cargarSolicitudes() async {
    final snapshot = await _firestore.collection('solicitudes').get();
    return snapshot.docs
        .map((doc) => Solicitud.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<Solicitud?> obtenerSolicitudPorServicioId(String servicioId) async {
    final querySnapshot = await _firestore
        .collection('solicitudes')
        .where('servicioId', isEqualTo: servicioId)
        .limit(1) // Limitar a una sola solicitud
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return Solicitud.fromMap(
          querySnapshot.docs.first.id, querySnapshot.docs.first.data());
    }
    return null; // Retorna null si no se encuentra la solicitud
  }

  // Método para crear una nueva solicitud
  Future<String> crearSolicitud(Solicitud solicitud) async {
    final docRef =
        await _firestore.collection('solicitudes').add(solicitud.toMap());
    return docRef.id; // Retorna el ID de la nueva solicitud
  }

  // Método para aceptar una solicitud
  Future<void> aceptarSolicitud(String id) async {
    try {
      // Intentar obtener la solicitud
      DocumentSnapshot snapshot =
          await _firestore.collection('solicitudes').doc(id).get();
      if (!snapshot.exists) {
        throw Exception('Solicitud no encontrada');
      }

      // Actualizar el estado
      await _firestore.collection('solicitudes').doc(id);
      print("Solicitud aceptada: $id");
    } catch (e) {
      print("Error al aceptar la solicitud: $e");
    }
  }

  // Método para rechazar una solicitud (eliminación)
  Future<void> rechazarSolicitud(String id) async {
    await _firestore
        .collection('solicitudes')
        .doc(id)
        .delete(); // Eliminar la solicitud
  }
}

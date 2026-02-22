import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/servicio_model.dart';
import '../services/firebase_auth_service.dart';

class ServicioService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  FirebaseAuthService fas = FirebaseAuthService();

  Future<void> agregarServicio(Servicio servicio) async {
    DocumentReference docRef =
        await _firestore.collection('servicios').add(servicio.toMap());
    await docRef.update({'id': docRef.id});
  }

  Future<String> obtenerNombreUsuarioPorId(String? userId) async {
    try {
      // Obtener el documento del usuario desde la colección 'users'
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        // Retornar el nombre si está disponible
        return userDoc['name'] ?? 'Nombre no disponible';
      } else {
        // Manejo cuando no se encuentra el documento
        return 'Usuario no encontrado';
      }
    } catch (e) {
      // Manejo de errores
      print('Error al obtener el nombre del usuario: $e');
      return 'Error al cargar el nombre';
    }
  }

  Future<List<Servicio>> obtenerServiciosPorEstado(String estado) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('servicios')
          .where('userId', isEqualTo: fas.getCurrentUserId())
          .where('estado', isEqualTo: estado)
          .get();
      return snapshot.docs.map((doc) {
        return Servicio.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener servicios: $e');
    }
  }

  Future<List<Servicio>> obtenerTodosLosServicios() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('servicios')
          .where('userId', isEqualTo: fas.getCurrentUserId())
          .get(); // Obtener todos los servicios del usuario

      return snapshot.docs.map((doc) {
        return Servicio.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener todos los servicios: $e');
    }
  }

  Future<List<Servicio>> obtenerServiciosCompletadosYCalificados() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('servicios')
          .where('userId', isEqualTo: fas.getCurrentUserId())
          .where('estado', isEqualTo: "completado")
          .get();

      return snapshot.docs.map((doc) {
        return Servicio.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      throw Exception(
          'Error al obtener servicios completados y calificados: $e');
    }
  }

  Future<Servicio?> obtenerServicioPorId(String servicioId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('servicios')
          .doc(servicioId)
          .get();

      if (doc.exists) {
        return Servicio.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      print("Error obteniendo el servicio: $e");
    }
    return null;
  }

  Future<void> actualizarServicio(Servicio servicio) {
    return _firestore
        .collection('servicios')
        .doc(servicio.id)
        .update(servicio.toMap());
  }

  Future<void> eliminarServicio(String id) {
    return _firestore.collection('servicios').doc(id).delete();
  }
}

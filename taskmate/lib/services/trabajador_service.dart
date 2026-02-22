import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskmate/models/trabajador_model.dart';

class TrabajadorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Trabajador>> obtenerTrabajadores() async {
    try {
      QuerySnapshot snapshot =
          await _firestore.collection('trabajadores').get();
      return snapshot.docs.map((doc) {
        return Trabajador.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener trabajadores: $e');
    }
  }

  Future<Trabajador?> obtenerTrabajadorPorId(String? trabajadorId) async {
    try {
      final doc =
          await _firestore.collection('trabajadores').doc(trabajadorId).get();
      if (doc.exists) {
        return Trabajador.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      print("Error obteniendo el trabajador: $e");
    }
    return null; // Retorna null si no se encuentra el trabajador
  }

  // Verificar si el usuario es un trabajador
  Future<Trabajador?> obtenerTrabajador(String userId) async {
    try {
      DocumentSnapshot snapshot =
          await _firestore.collection('trabajadores').doc(userId).get();

      if (snapshot.exists) {
        return Trabajador.fromMap(
            snapshot.data() as Map<String, dynamic>, snapshot.id);
      }
      return null; // No es trabajador
    } catch (e) {
      throw Exception('Error al obtener el trabajador: $e');
    }
  }

  // Registrar nuevo trabajador
  Future<void> registrarTrabajador(Map<String, dynamic> trabajadorData) async {
    try {
      await _firestore
          .collection('trabajadores')
          .doc(trabajadorData['id'])
          .set(trabajadorData);
    } catch (e) {
      throw Exception('Error al registrar trabajador: $e');
    }
  }

  Future<bool> verificarRegistroTrabajador(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(
              'trabajadores') // Cambia este nombre si tu colección tiene otro nombre
          .doc(userId)
          .get();
      return snapshot.exists; // Retorna true si existe un registro
    } catch (e) {
      throw Exception('Error al verificar registro: $e');
    }
  }
}

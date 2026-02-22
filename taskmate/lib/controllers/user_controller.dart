import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskmate/models/app_user.dart';
import 'package:taskmate/models/trabajador_model.dart';

class UsuarioController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener usuario por ID
  Future<AppUser> obtenerUsuarioPorId(String? userId) async {
    try {
      final usuario = await _firestore.collection('users').doc(userId).get();
      return AppUser.fromDocument(usuario);
    } catch (e) {
      print('Error al obtener el usuario: $e');
      throw Exception('No se pudo obtener el usuario');
    }
  }

  // Obtener trabajador por ID
  Future<Trabajador?> obtenerTrabajadorPorId(String? userId) async {
    try {
      final trabajadorSnapshot =
          await _firestore.collection('trabajadores').doc(userId).get();

      if (trabajadorSnapshot.exists) {
        return Trabajador.fromMap(
            trabajadorSnapshot.data() as Map<String, dynamic>,
            trabajadorSnapshot.id);
      }
      return null;
    } catch (e) {
      print('Error al obtener el trabajador: $e');
      return null;
    }
  }
}

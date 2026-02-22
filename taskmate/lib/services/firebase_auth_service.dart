import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Método para obtener el UID del usuario autenticado
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Nuevo método para obtener el usuario actual como AppUser
  Future<AppUser?> getCurrentUser() async {
    String? userId = getCurrentUserId();
    if (userId != null) {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        return AppUser.fromDocument(userDoc);
      }
    }
    return null; // Si el usuario no está autenticado o no existe en Firestore
  }

  Future<void> signUpWithEmail(String email, String password, String name,
      String ciudad, String phoneNumber, DateTime birthDate) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      AppUser user = AppUser(
        id: userCredential.user!.uid,
        name: name,
        email: email,
        phoneNumber: phoneNumber,
        ciudad: ciudad,
        birthDate: birthDate,
      );

      if (user.isLegalAge()) {
        await _firestore.collection('users').doc(user.id).set(user.toJson());
      } else {
        throw Exception('Debes ser mayor de 18 años para registrarte.');
      }
    } catch (error) {
      print(error);
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (error) {
      print("Error al iniciar sesión: $error");
      throw error; // Lanza el error para manejarlo en el AuthPage
    }
  }

  Stream<User?> getAuthStateChanges() {
    return _auth.authStateChanges();
  }
}

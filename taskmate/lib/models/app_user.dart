import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  String id;
  String name;
  String email;
  String phoneNumber;
  String ciudad;

  DateTime birthDate;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.ciudad,
    required this.birthDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'ciudad': ciudad,
      'birthDate': birthDate,
    };
  }

  factory AppUser.fromDocument(DocumentSnapshot doc) {
    return AppUser(
      id: doc.id,
      name: doc['name'],
      email: doc['email'],
      phoneNumber: doc['phoneNumber'],
      ciudad: doc['ciudad'],
      birthDate: (doc['birthDate'] as Timestamp).toDate(),
    );
  }

  bool isLegalAge() {
    final today = DateTime.now();
    final age = today.year - birthDate.year;
    return age > 18 || (age == 18 && today.month > birthDate.month);
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_auth_service.dart';
import '../models/app_user.dart'; // Asegúrate de importar tu modelo de AppUser

class PerfilPage extends StatefulWidget {
  @override
  _PerfilPageState createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final _formKey = GlobalKey<FormState>();
  String? _telefono;
  String? _ciudad;

  @override
  Widget build(BuildContext context) {
    final authService =
        Provider.of<FirebaseAuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text('Perfil'),
      ),
      body: FutureBuilder<AppUser?>(
        future: authService
            .getCurrentUser(), // Obtén el usuario actual de forma asíncrona
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child:
                    CircularProgressIndicator()); // Muestra un indicador de carga mientras se obtienen los datos
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar el perfil'));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(
                child: Text('No se pudo cargar el perfil del usuario'));
          }

          // Usuario obtenido correctamente
          final user = snapshot.data;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 16.0),

                  // Campo de teléfono
                  TextFormField(
                    initialValue: user?.phoneNumber ?? '',
                    decoration:
                        InputDecoration(labelText: 'Número de teléfono'),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, ingrese su número de teléfono';
                      }
                      final phoneRegex = RegExp(r'^\d+$');
                      if (!phoneRegex.hasMatch(value)) {
                        return 'El número de teléfono solo debe contener números';
                      }
                      if (value.length < 10) {
                        return 'El número de teléfono debe tener al menos 10 dígitos';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _telefono = value;
                    },
                  ),
                  SizedBox(height: 16.0),

                  TextFormField(
                    initialValue: user?.ciudad ?? '',
                    decoration:
                        InputDecoration(labelText: 'Ciudad de residencia'),
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, ingrese su ciudad de residencia';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _ciudad = value;
                    },
                  ),
                  SizedBox(height: 16.0),
                  // Botón para guardar
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        try {
                          // Actualiza los datos en Firebase Firestore
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user!.id) // Usa el ID del usuario
                              .update({
                            'phoneNumber': _telefono,
                            'ciudad': _ciudad,
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Perfil actualizado con éxito')),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Error al actualizar perfil')),
                          );
                        }
                      }
                    },
                    child: Text('Guardar cambios'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

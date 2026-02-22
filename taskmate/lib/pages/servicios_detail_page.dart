import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taskmate/controllers/servicio_controller.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/models/solicitud_model.dart';
import 'package:taskmate/services/servicio_service.dart';

class ServicioDetailPage extends StatefulWidget {
  final String
      servicioId; // Cambié esto a servicioId para que sea pasado como parámetro

  ServicioDetailPage({required this.servicioId, Key? key}) : super(key: key);

  @override
  _ServicioDetailPageState createState() => _ServicioDetailPageState();
}

class _ServicioDetailPageState extends State<ServicioDetailPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _mensajeController = TextEditingController();
  final ServicioController _servicioController = ServicioController();
  final ServicioService _servicioService = ServicioService();

  Future<void> aplicarServicio(BuildContext context, String servicioId) async {
    final Future<Servicio?> servicio =
        _servicioService.obtenerServicioPorId(servicioId);

    try {
      final userId = _auth.currentUser?.uid;

      if (userId != null) {
        // Verificar si el trabajador ya ha aplicado a este servicio
        final existingSolicitud = await _firestore
            .collection('solicitudes')
            .where('trabajadorId', isEqualTo: userId)
            .where('servicioId', isEqualTo: servicioId)
            .get();

        if (existingSolicitud.docs.isNotEmpty) {
          // Si ya existe una solicitud, no se permite aplicar de nuevo
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ya has aplicado a este servicio.')),
          );
          return;
        }

        // Esperar el servicio para obtener el userId
        final servicioData = await servicio; // Esperamos el servicio
        if (servicioData != null) {
          // Crear una nueva solicitud para el servicio
          final solicitud = Solicitud(
            id: _firestore
                .collection('solicitudes')
                .doc()
                .id, // Generar ID de solicitud
            servicioId: servicioId,
            trabajadorId: userId,
            estado: 'pendiente',
            mensaje: _mensajeController.text.isEmpty
                ? 'Solicitud enviada por el trabajador'
                : _mensajeController.text,
            publicadorId: servicioData.userId, // Ahora accedemos correctamente
          );

          // Guardar la solicitud en la base de datos
          await _firestore
              .collection('solicitudes')
              .doc(solicitud.id)
              .set(solicitud.toMap());

          // Mostrar mensaje de solicitud enviada
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Solicitud enviada para el servicio')),
          );

          // Volver a la lista de servicios
          Navigator.pop(context);
        } else {
          // Si no se encuentra el servicio
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Servicio no encontrado')),
          );
        }
      }
    } catch (e) {
      print('Error al aplicar al servicio: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al enviar la solicitud')),
      );
    }
  }

  Future<String> obtenerNombrePublicador(String? userId) async {
    var userDoc = await _firestore.collection('users').doc(userId).get();
    return userDoc['name'] ?? 'Usuario desconocido';
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detalles del Servicio"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<Servicio?>(
          future: _servicioService.obtenerServicioPorId(widget.servicioId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (!snapshot.hasData) {
              return Text('Servicio no encontrado');
            } else {
              final servicio = snapshot.data!;

              return FutureBuilder<String>(
                future:
                    _servicioService.obtenerNombreUsuarioPorId(servicio.userId),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (userSnapshot.hasError) {
                    return Text('Error al cargar el nombre del usuario');
                  } else if (!userSnapshot.hasData) {
                    return Text('Usuario no encontrado');
                  } else {
                    final nombreUsuario = userSnapshot.data!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Publicado por: $nombreUsuario',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text('Ubicación: ${servicio.ubicacion}'),
                        SizedBox(height: 8),
                        Text('Fecha de publicación: ${servicio.hora}'),
                        SizedBox(height: 8),
                        Text('Precio: \$${servicio.precio}'),
                        SizedBox(height: 8),
                        Text('Categoría: ${servicio.categoria}'),
                        SizedBox(height: 16),
                        Text('Descripción:'),
                        SizedBox(height: 8),
                        Text(servicio.descripcion),
                        SizedBox(height: 16),
                        Text('Mensaje para el propietario (opcional):'),
                        TextField(
                          controller: _mensajeController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Escribe tu mensaje',
                          ),
                          maxLines: 4,
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () =>
                              aplicarServicio(context, servicio.id),
                          child: Text('Aplicar'),
                        ),
                      ],
                    );
                  }
                },
              );
            }
          },
        ),
      ),
    );
  }
}

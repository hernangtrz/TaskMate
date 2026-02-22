import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taskmate/models/servicio_model.dart';

class ServiciosAceptadosPage extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ServiciosAceptadosPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Servicios Aceptados'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('servicios')
            .where('trabajadorId', isEqualTo: _auth.currentUser?.uid)
            .where('estado',
                whereIn: ['activo', 'esperando confirmación']).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No tienes servicios aceptados.'));
          }

          final servicios = snapshot.data!.docs
              .map((doc) => Servicio.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  ))
              .toList();

          return ListView.builder(
            itemCount: servicios.length,
            itemBuilder: (context, index) {
              final servicio = servicios[index];
              final isConfirmationPending =
                  servicio.estado == 'esperando confirmación';

              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  title: Text(servicio.titulo),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(servicio.descripcion),
                      SizedBox(height: 8),
                      Text('Estado: ${servicio.estado}'),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: isConfirmationPending
                        ? () {
                            _firestore
                                .collection('servicios')
                                .doc(servicio.id)
                                .update({'estado': 'completado'}).then((_) {
                              // Mostrar SnackBar al completar el servicio
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '¡El servicio "${servicio.titulo}" se realizó con éxito!'),
                                  duration: Duration(seconds: 3),
                                ),
                              );
                            }).catchError((error) {
                              // Manejar errores si la actualización falla
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Hubo un error al completar el servicio.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            });
                          }
                        : null, // Deshabilitado si el estado no es 'esperando confirmación'
                    child: Text('Confirmar'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

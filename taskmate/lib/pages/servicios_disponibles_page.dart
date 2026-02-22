import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/pages/resgistro_trabajador_page.dart';
import 'package:taskmate/pages/servicios_detail_page.dart';
import 'package:taskmate/controllers/trabajador_controller.dart';
import 'package:taskmate/widgets/menu_lateral_trabajador.dart';

class ServiciosDisponiblesPage extends StatelessWidget {
  final TrabajadorController trabajadorController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ServiciosDisponiblesPage({Key? key, required this.trabajadorController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: trabajadorController.verificarRegistro(_auth.currentUser!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!trabajadorController.esTrabajador) {
          // Si no es trabajador, redirigir al registro de trabajador
          return RegistroTrabajadorPage(
              trabajadorController: trabajadorController);
        }

        // Si es trabajador, mostrar la lista de servicios disponibles
        return Scaffold(
          appBar: AppBar(
            title: Text('Servicios Disponibles'),
          ),
          drawer: TrabajadorDrawer(),
          body: StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('servicios')
                .where('estado', isEqualTo: 'pendiente')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('No hay servicios disponibles.'));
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
                  return Card(
                    margin: EdgeInsets.all(10),
                    child: ListTile(
                      title: Text(servicio.titulo),
                      subtitle: Text(servicio.descripcion),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ServicioDetailPage(
                              servicioId: servicio.id,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

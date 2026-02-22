// lib/widgets/trabajador_drawer.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:taskmate/controllers/trabajador_controller.dart';
import 'package:taskmate/pages/ServiciosAceptadosPage%20.dart';
import 'package:taskmate/pages/home_page.dart';
import 'package:taskmate/pages/auth_page.dart';
import 'package:taskmate/pages/servicios_disponibles_page.dart';
import '../controllers/user_controller.dart';
import '../models/app_user.dart';

class TrabajadorDrawer extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TrabajadorController trabajadorController = TrabajadorController();
  final UsuarioController usuarioController = UsuarioController();

  TrabajadorDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          FutureBuilder(
            future:
                usuarioController.obtenerUsuarioPorId(_auth.currentUser?.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return DrawerHeader(
                  decoration: BoxDecoration(color: Colors.orange),
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return DrawerHeader(
                  decoration: BoxDecoration(color: Colors.orange),
                  child: Center(
                    child: Text(
                      'Error al cargar el usuario',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                );
              }

              final usuario = snapshot.data as AppUser;
              return DrawerHeader(
                decoration: BoxDecoration(color: Colors.orange),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${usuario.name}',
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.work),
            title: Text('Servicios Disponibles'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => ServiciosDisponiblesPage(
                          trabajadorController: trabajadorController,
                        )),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.assignment_turned_in),
            title: Text('Servicios Aceptados'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ServiciosAceptadosPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Regresar a Modo Usuario'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Cerrar Sesión'),
            onTap: () async {
              await _auth.signOut().then((_) {
                debugPrint("Usuario desconectado");
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => AuthPage()),
                );
              }).catchError((error) {
                debugPrint("Error al cerrar sesión: $error");
              });
            },
          ),
        ],
      ),
    );
  }
}

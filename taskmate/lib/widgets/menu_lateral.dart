// custom_drawer.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:taskmate/pages/auth_page.dart';
import 'package:taskmate/pages/home_page.dart';
import 'package:taskmate/pages/servicios_disponibles_page.dart';
import 'package:taskmate/pages/servicios_page.dart';
import 'package:taskmate/pages/historial_servicios_page.dart';
import 'package:taskmate/pages/configuracion_page.dart';
import '../controllers/trabajador_controller.dart';
import '../controllers/user_controller.dart';
import '../models/app_user.dart';

class CustomDrawer extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TrabajadorController trabajadorController = TrabajadorController();
  final UsuarioController usuarioController = UsuarioController();

  CustomDrawer({Key? key}) : super(key: key);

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
            leading: Icon(Icons.person),
            title: Text('Contratar persona'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.add),
            title: Text('Mis servicios'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ServiciosPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.history),
            title: Text('Historial de servicios'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => HistorialServiciosPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text('Configuración'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ConfiguracionPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.work),
            title: Text('Modo Trabajador'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiciosDisponiblesPage(
                    trabajadorController: trabajadorController,
                  ),
                ),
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

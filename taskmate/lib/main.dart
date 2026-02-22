import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/controllers/solicitud_controller.dart';
import 'package:taskmate/controllers/trabajador_controller.dart';
import 'controllers/servicio_controller.dart';
import 'pages/home_page.dart';
import 'pages/auth_page.dart';
import 'services/firebase_auth_service.dart';
import 'firebase_options.dart';
import 'theme_changer.dart'; // Importa ThemeChanger

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(TaskMateApp());
}

class TaskMateApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirebaseAuthService>(
          create: (_) => FirebaseAuthService(),
        ),

        ChangeNotifierProvider(create: (_) => TrabajadorController()),
        ChangeNotifierProvider(create: (_) => ServicioController()),
        ChangeNotifierProvider(create: (_) => SolicitudController()),

        ChangeNotifierProvider(
            create: (_) =>
                ThemeChanger(ThemeData.light())), // Agrega el ThemeChanger aquí
      ],
      child: Consumer<ThemeChanger>(
        builder: (context, themeChanger, _) {
          return MaterialApp(
            title: 'TaskMate',
            theme: themeChanger
                .theme, // Usa el tema proporcionado por ThemeChanger
            home: AuthChecker(),
          );
        },
      ),
    );
  }
}

class AuthChecker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Obtener la instancia del servicio de autenticación desde el provider
    final authService = Provider.of<FirebaseAuthService>(context);

    return StreamBuilder<User?>(
      stream: authService
          .getAuthStateChanges(), // Asegúrate de que este método devuelve un Stream<User?>
      builder: (context, snapshot) {
        // Muestra un indicador de carga mientras se verifica el estado
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        // Manejo de errores
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        // Si hay datos, significa que el usuario está autenticado
        if (snapshot.hasData) {
          return HomePage(); // Página principal si está autenticado
        }

        // Si no hay datos, el usuario no está autenticado
        return AuthPage(); // Página de autenticación si no está autenticado
      },
    );
  }
}

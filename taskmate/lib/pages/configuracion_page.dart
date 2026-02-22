import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Si usas provider para autenticación
import 'package:taskmate/pages/perfil_page.dart';
import 'package:taskmate/theme_changer.dart';
import 'package:taskmate/widgets/menu_lateral.dart';

class ConfiguracionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeChanger =
        Provider.of<ThemeChanger>(context); // Obtén el ThemeChanger
    return Scaffold(
      appBar: AppBar(
        title: Text('Configuración'),
      ),
      drawer: CustomDrawer(),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          // Sección de perfil
          ListTile(
            title: Text('Perfil'),
            trailing: Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PerfilPage()),
              );
            },
          ),

          Divider(),

          // Sección de notificaciones
          ListTile(
            leading: Icon(Icons.notifications),
            title: Text('Notificaciones'),
            subtitle: Text('Ajustar preferencias de notificaciones'),
            onTap: () {
              // Navegar a la configuración de notificaciones
              Navigator.of(context).pushNamed('/notificaciones');
            },
          ),
          Divider(),

          // Sección de tema (modo claro/oscuro)
          SwitchListTile(
            title: Text('Modo Oscuro'),
            value: themeChanger.theme ==
                ThemeData.dark(), // Si está en modo oscuro
            onChanged: (value) {
              if (value) {
                themeChanger
                    .setTheme(ThemeData.dark()); // Cambia al tema oscuro
              } else {
                themeChanger
                    .setTheme(ThemeData.light()); // Cambia al tema claro
              }
            },
          ),

          Divider(),

          // Sección de idioma
          ListTile(
            leading: Icon(Icons.language),
            title: Text('Idioma'),
            subtitle: Text('Cambiar el idioma de la aplicación'),
            onTap: () {
              // Navegar a la configuración de idioma
              Navigator.of(context).pushNamed('/idioma');
            },
          ),
          Divider(),
        ],
      ),
    );
  }
}

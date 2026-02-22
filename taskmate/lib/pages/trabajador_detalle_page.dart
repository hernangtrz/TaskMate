import 'package:flutter/material.dart';
import '../models/trabajador_model.dart';

class TrabajadorDetallePage extends StatelessWidget {
  final Trabajador trabajador;

  TrabajadorDetallePage({required this.trabajador});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(trabajador.nombre),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
                  trabajador.imagenUrl), // Cambié de AssetImage a NetworkImage
            ),
            SizedBox(height: 16),
            Text(
              trabajador.nombre,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              trabajador.profesion,
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            SizedBox(height: 16),
            Text(
              'Descripción:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(trabajador.descripcion),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Aquí podrías implementar la opción de contacto, como abrir un enlace o un formulario.
                _contactarTrabajador(context);
              },
              child: Text('Contactar'),
            ),
          ],
        ),
      ),
    );
  }

  void _contactarTrabajador(BuildContext context) {
    // Implementa aquí la lógica para contactar al trabajador, como abrir un correo o una llamada.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text('Opción para contactar al trabajador no implementada.')),
    );
  }
}

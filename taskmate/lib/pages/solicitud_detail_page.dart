import 'package:flutter/material.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/models/solicitud_model.dart';
import 'package:taskmate/models/trabajador_model.dart';
import 'package:taskmate/controllers/solicitud_controller.dart';
import 'package:provider/provider.dart';

class SolicitudDetailPage extends StatelessWidget {
  final Solicitud solicitud;
  final Servicio servicio;

  SolicitudDetailPage({
    required this.solicitud,
    required this.servicio,
  });

  @override
  Widget build(BuildContext context) {
    final solicitudController = Provider.of<SolicitudController>(context);

    // Obtener el trabajador a partir del ID de la solicitud
    return FutureBuilder<Trabajador?>(
      future:
          solicitudController.obtenerTrabajadorPorId(solicitud.trabajadorId),
      builder: (context, trabajadorSnapshot) {
        final trabajador = trabajadorSnapshot.data;

        if (trabajador == null) {
          return Center(child: Text('Trabajador no encontrado.'));
        }

        return Scaffold(
          appBar: AppBar(title: Text('Detalles de la Solicitud')),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Servicio: ${servicio.titulo}',
                    style: TextStyle(fontSize: 20)),
                SizedBox(height: 10),
                Text('Descripción: ${servicio.descripcion}'),
                SizedBox(height: 10),
                Text('Estado: ${solicitud.estado}'),
                SizedBox(height: 10),
                Text('Trabajador: ${trabajador.nombre}'),
                SizedBox(height: 10),
                Text('Mensaje: ${solicitud.mensaje}'),
                SizedBox(height: 10),
                Text('Calificación: ${trabajador.calificacion}'),
                SizedBox(height: 10),
                trabajador.imagenUrl != null
                    ? Image.network(trabajador.imagenUrl)
                    : SizedBox.shrink(),
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/controllers/servicio_controller.dart';
import 'package:taskmate/controllers/solicitud_controller.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/models/solicitud_model.dart';
import 'package:taskmate/models/trabajador_model.dart';
import 'package:taskmate/pages/solicitud_detail_page.dart';
import 'package:taskmate/services/firebase_auth_service.dart';

class SolicitudList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final solicitudController = Provider.of<SolicitudController>(context);
    FirebaseAuthService fas = FirebaseAuthService();
    // Aquí obtienes el usuario logueado (suponiendo que lo tienes en Firebase o algún otro sistema de autenticación)
    final usuarioId = fas
        .getCurrentUserId(); // Obtén el ID del usuario logueado (por ejemplo desde Firebase)

    return FutureBuilder<List<Solicitud>>(
      future: solicitudController.cargarSolicitudesPorPublicanteId(usuarioId),
      builder: (context, snapshot) {
        final solicitudes = snapshot.data ?? [];

        if (solicitudes.isEmpty) {
          return Center(child: Text('No hay solicitudes.'));
        }

        return ListView.builder(
          itemCount: solicitudes.length,
          itemBuilder: (context, index) {
            final solicitud = solicitudes[index];

            return FutureBuilder<Servicio?>(
              future: solicitudController
                  .obtenerServicioPorId(solicitud.servicioId),
              builder: (context, servicioSnapshot) {
                final servicio = servicioSnapshot.data;

                if (servicio == null) {
                  return ListTile(title: Text('Solicitud no encontrada'));
                }

                return FutureBuilder<Trabajador?>(
                  future: solicitudController
                      .obtenerTrabajadorPorId(solicitud.trabajadorId),
                  builder: (context, trabajadorSnapshot) {
                    final trabajador = trabajadorSnapshot.data;

                    String trabajadorNombre =
                        trabajador?.nombre ?? 'Desconocido';
                    double calificacion = trabajador?.calificacion ?? 0.0;

                    return ListTile(
                      title: Text(servicio.titulo),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(servicio.descripcion),
                          Text('Trabajador: $trabajadorNombre'),
                          Text('Calificación: $calificacion'),
                        ],
                      ),
                      onTap: () {
                        if (trabajador != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => SolicitudDetailPage(
                                solicitud: solicitud,
                                servicio: servicio,
                              ),
                            ),
                          );
                        }
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.check),
                            onPressed: () {
                              solicitudController.aceptarSolicitud(
                                solicitud.id,
                                Provider.of<ServicioController>(context,
                                    listen: false),
                              );
                              solicitudController
                                  .rechazarSolicitud(solicitud.id);
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: () {
                              solicitudController
                                  .rechazarSolicitud(solicitud.id);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

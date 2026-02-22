import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/controllers/servicio_controller.dart';
import 'package:taskmate/controllers/solicitud_controller.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/models/solicitud_model.dart';
import 'package:taskmate/models/trabajador_model.dart';
import 'package:taskmate/widgets/formulario_servicio.dart'; // Asegúrate de importar tu formulario

class ServicioList extends StatelessWidget {
  final String estado;

  const ServicioList({Key? key, required this.estado}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final servicioController = Provider.of<ServicioController>(context);
    final serviciosFiltrados = servicioController.servicios
        .where((servicio) => servicio.estado == estado)
        .toList();

    return serviciosFiltrados.isEmpty
        ? Center(child: Text('No hay servicios $estado.'))
        : ListView.builder(
            itemCount: serviciosFiltrados.length,
            itemBuilder: (context, index) {
              final servicio = serviciosFiltrados[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  title: Text(servicio.titulo),
                  subtitle: Text(servicio.descripcion),
                  onTap: () => _mostrarDetallesServicio(context, servicio),
                ),
              );
            },
          );
  }

  void _mostrarFormulario(BuildContext context, Servicio servicio) {
    showDialog(
      context: context,
      builder: (context) {
        return FormularioServicio(
            servicio: servicio); // Asegúrate de tener el formulario configurado
      },
    );
  }

  void _eliminarServicio(BuildContext context, Servicio servicio) {
    final servicioController =
        Provider.of<ServicioController>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Eliminar Servicio'),
          content: Text('¿Estás seguro de que deseas eliminar este servicio?'),
          actions: [
            TextButton(
              onPressed: () {
                servicioController.eliminarServicio(servicio
                    .id); // Asegúrate de tener el método eliminarServicio
                Navigator.of(context).pop(); // Cerrar el diálogo
              },
              child: Text('Eliminar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  void _mostrarDetallesServicio(BuildContext context, Servicio servicio) {
    final servicioController =
        Provider.of<ServicioController>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Detalles del Servicio'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Título: ${servicio.titulo}'),
                Text('Descripción: ${servicio.descripcion}'),
                Text('Ubicación: ${servicio.ubicacion}'),
                Text('Precio: \$${servicio.precio}'),
                Text('Estado: ${servicio.estado}'),
              ],
            ),
          ),
          actions: [
            if (servicio.estado == 'activo')
              TextButton(
                onPressed: () {
                  servicioController.actualizarEstadoServicio(
                      servicio.id, 'cancelado');
                  Navigator.of(context).pop(); // Cerrar el diálogo

                  // Mostrar mensaje con SnackBar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('El servicio ha sido cancelado.'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
                child: Text('Cancelar Servicio'),
              ),
            if (servicio.estado == 'activo')
              TextButton(
                onPressed: () {
                  servicioController.actualizarEstadoServicio(
                      servicio.id, 'esperando confirmación');
                  Navigator.of(context).pop(); // Cerrar el diálogo

                  // Mostrar mensaje con SnackBar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Pendiente a la confirmacion del servicio.'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
                child: Text('Confirmar Servicio'),
              ),
          ],
        );
      },
    );
  }
}

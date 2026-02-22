import 'package:flutter/material.dart';
import 'package:taskmate/widgets/menu_lateral.dart';
import '../models/servicio_model.dart';
import '../controllers/servicio_controller.dart';

class HistorialServiciosPage extends StatefulWidget {
  @override
  _HistorialServiciosPageState createState() => _HistorialServiciosPageState();
}

class _HistorialServiciosPageState extends State<HistorialServiciosPage> {
  final ServicioController _servicioController = ServicioController();
  List<Servicio> historialServicios = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    cargarHistorial();
  }

  Future<void> cargarHistorial() async {
    try {
      final servicios = await _servicioController.cargarHistorialServicios();
      setState(() {
        historialServicios = servicios;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error al cargar el historial: $e');
    }
  }

  Future<void> calificarServicio(Servicio servicio) async {
    final calificacionController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Calificar Trabajador'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Ingresa tu calificación (1 a 5 estrellas):'),
              TextField(
                controller: calificacionController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(hintText: 'Calificación'),
                maxLength: 1,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final calificacion =
                    double.tryParse(calificacionController.text);
                if (calificacion != null &&
                    calificacion >= 1 &&
                    calificacion <= 5) {
                  await _servicioController.calificarTrabajador(
                      servicio.id, calificacion);
                  Navigator.of(context).pop();
                  cargarHistorial(); // Recargar la lista para mostrar la calificación actualizada
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Por favor, ingresa una calificación válida entre 1 y 5.')),
                  );
                }
              },
              child: Text('Calificar'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Historial de Servicios'),
      ),
      drawer: CustomDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView.builder(
                itemCount: historialServicios.length,
                itemBuilder: (context, index) {
                  final servicio = historialServicios[index];
                  return Card(
                    elevation: 4.0,
                    margin: EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            servicio.titulo,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Precio: \$${servicio.precio.toStringAsFixed(0)}',
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Fecha: ${servicio.hora?.toLocal().toString().split(' ')[0] ?? DateTime.now().toLocal().toString().split(' ')[0]}',
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Calificación:',
                                style: TextStyle(fontSize: 16),
                              ),
                              SizedBox(width: 8),
                              Row(
                                children: List.generate(5, (starIndex) {
                                  return Icon(
                                    starIndex < (servicio.calificacion ?? 0)
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.yellow[700],
                                    size: 20,
                                  );
                                }),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          if (servicio.calificacion ==
                              null) // Solo mostrar botón si no hay calificación
                            ElevatedButton(
                              onPressed: () => calificarServicio(servicio),
                              child: Text('Calificar servicio'),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

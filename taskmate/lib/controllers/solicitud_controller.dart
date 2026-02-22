import 'package:flutter/material.dart';
import 'package:taskmate/controllers/servicio_controller.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/models/solicitud_model.dart';
import 'package:taskmate/models/trabajador_model.dart';
import 'package:taskmate/services/servicio_service.dart';
import 'package:taskmate/services/solicitud_service.dart';
import 'package:taskmate/services/trabajador_service.dart';

class SolicitudController extends ChangeNotifier {
  final SolicitudService _solicitudService = SolicitudService();
  List<Solicitud> _solicitudes = [];
  final ServicioService servicioService = ServicioService();
  List<Solicitud> get solicitudes => _solicitudes;
  final TrabajadorService trabajadorService = TrabajadorService();

  // Método para cargar solicitudes
  Future<List<Solicitud>> cargarSolicitudes() async {
    _solicitudes = await _solicitudService.cargarSolicitudes();
    notifyListeners();
    return _solicitudes; // Devuelve la lista de solicitudes
  }

  Future<Servicio?> obtenerServicioPorId(String servicioId) async {
    return await servicioService.obtenerServicioPorId(servicioId);
  }

  // Método para crear una nueva solicitud
  Future<void> crearSolicitud(Solicitud solicitud) async {
    final solicitudId = await _solicitudService.crearSolicitud(solicitud);
    _solicitudes
        .add(solicitud.copyWith(id: solicitudId)); // Actualizar lista local
    notifyListeners();
  }

  Future<Solicitud?> obtenerSolicitudPorServicioId(String servicioId) async {
    return await _solicitudService.obtenerSolicitudPorServicioId(servicioId);
  }

  // Método para aceptar una solicitud
  Future<void> aceptarSolicitud(
      String id, ServicioController servicioController) async {
    // Aceptamos la solicitud

    // Obtenemos la solicitud por su id
    final solicitud =
        _solicitudes.firstWhere((solicitud) => solicitud.id == id);

    // Obtenemos el servicio relacionado con la solicitud
    final servicio = await obtenerServicioPorId(solicitud.servicioId);
    if (servicio != null) {
      // Actualizamos el estado del servicio a 'activo' y el trabajadorId
      final servicioActualizado = servicio.copyWith(
        estado: 'activo',
        trabajadorId: solicitud.trabajadorId, // Establecemos el trabajadorId
      );
      // Actualizamos el servicio con los nuevos datos
      await servicioService.actualizarServicio(servicioActualizado);
    }

    // Actualizamos la solicitud a 'aceptada'
    final index = _solicitudes.indexWhere((solicitud) => solicitud.id == id);
    if (index != -1) {
      _solicitudes[index] = _solicitudes[index].copyWith(estado: 'aceptada');
      notifyListeners();
    }

    // Recargamos los servicios para reflejar el cambio
    await servicioController.cargarServicios();
  }

  Future<Trabajador?> obtenerTrabajadorPorId(String? trabajadorId) async {
    return await trabajadorService.obtenerTrabajadorPorId(trabajadorId);
  }

  // Método para rechazar una solicitud (eliminación)
  Future<void> rechazarSolicitud(String id) async {
    await _solicitudService.rechazarSolicitud(id);
    // Eliminar de la lista local
    _solicitudes.removeWhere((solicitud) => solicitud.id == id);
    notifyListeners();
  }

  // Método para filtrar solicitudes por el ID del publicador
  List<Solicitud> filtrarSolicitudesPorPublicador(String publicadorId) {
    return _solicitudes
        .where((solicitud) => solicitud.publicadorId == publicadorId)
        .toList();
  }

  // Función para filtrar las solicitudes por el ID del usuario que publicó el servicio
  Future<List<Solicitud>> cargarSolicitudesPorPublicanteId(
      String? publicanteId) async {
    _solicitudes = await _solicitudService.cargarSolicitudes();
    // Filtramos las solicitudes que corresponden al servicio del publicante
    _solicitudes = _solicitudes
        .where((solicitud) => solicitud.publicadorId == publicanteId)
        .toList();
    notifyListeners();
    return _solicitudes;
  }
}

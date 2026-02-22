import 'package:flutter/material.dart';
import 'package:taskmate/controllers/user_controller.dart';
import 'package:taskmate/models/app_user.dart';
import '../models/servicio_model.dart';
import '../services/servicio_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServicioController with ChangeNotifier {
  final ServicioService _servicioService = ServicioService();
  final UsuarioController _usuarioController =
      UsuarioController(); // Suponiendo que tienes un servicio de Usuario
  List<Servicio> _servicios = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Servicio> get servicios => _servicios;
  void actualizarEstadoServicio(String servicioId, String nuevoEstado) async {
    try {
      // Actualizar en Firestore
      await FirebaseFirestore.instance
          .collection('servicios')
          .doc(servicioId)
          .update({'estado': nuevoEstado});

      // Actualizar el estado localmente
      final servicioIndex =
          _servicios.indexWhere((servicio) => servicio.id == servicioId);
      if (servicioIndex != -1) {
        _servicios[servicioIndex].estado = nuevoEstado;
      }

      notifyListeners(); // Notificar a los listeners para actualizar la UI
    } catch (e) {
      print('Error al actualizar el estado del servicio: $e');
    }
  }

  // Función para obtener un usuario por su userId desde un servicio
  Future<AppUser?> obtenerUsuarioPorId(String? userId) async {
    try {
      // Aquí, el servicio debería buscar un usuario basado en el userId
      return await _usuarioController.obtenerUsuarioPorId(userId);
    } catch (e) {
      print('Error al obtener el usuario: $e');
      return null;
    }
  }

  Future<void> cargarServiciosPorEstado(String estado) async {
    _servicios = await _servicioService.obtenerServiciosPorEstado(estado);
    notifyListeners();
  }

  Future<void> cargarServicios() async {
    _servicios = await _servicioService.obtenerTodosLosServicios();
    notifyListeners();
  }

  Future<void> agregarServicio(Servicio servicio) async {
    await _servicioService.agregarServicio(servicio);
    await cargarServicios(); // Cargar pendientes después de agregar
  }

  Future<void> actualizarServicio(Servicio servicio) async {
    await _servicioService.actualizarServicio(servicio);
    await cargarServiciosPorEstado(
        servicio.estado); // Cargar por estado después de actualizar
  }

  Future<List<Servicio>> cargarHistorialServicios() async {
    try {
      return await _servicioService.obtenerServiciosCompletadosYCalificados();
    } catch (e) {
      throw Exception('Error al cargar el historial de servicios: $e');
    }
  }

  Future<void> eliminarServicio(String id) async {
    await _servicioService.eliminarServicio(id);
    await cargarServicios(); // Recargar la lista después de eliminar
  }

  Future<void> calificarTrabajador(
      String servicioId, double calificacion) async {
    try {
      // Obtener el servicio correspondiente
      DocumentSnapshot servicioDoc =
          await _firestore.collection('servicios').doc(servicioId).get();

      if (servicioDoc.exists) {
        // Actualizar el campo de calificación en el documento del servicio
        await _firestore.collection('servicios').doc(servicioId).update({
          'calificacion': calificacion,
        });

        // También se puede actualizar la calificación del trabajador
        String trabajadorId = servicioDoc['trabajadorId'];
        DocumentSnapshot trabajadorDoc =
            await _firestore.collection('trabajadores').doc(trabajadorId).get();

        if (trabajadorDoc.exists) {
          double nuevaCalificacion = ((trabajadorDoc['calificacion'] ?? 0.0) +
              calificacion); // Promedio de calificaciones
          await _firestore.collection('trabajadores').doc(trabajadorId).update({
            'calificacion': nuevaCalificacion,
          });
        }
      }
    } catch (e) {
      print('Error al calificar al trabajador: $e');
    }
  }
}

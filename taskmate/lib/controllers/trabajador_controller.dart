import 'package:flutter/material.dart';
import 'package:taskmate/models/trabajador_model.dart';
import 'package:taskmate/services/trabajador_service.dart';

class TrabajadorController with ChangeNotifier {
  List<Trabajador> _trabajadores = [];
  bool _cargando = false;
  bool _esTrabajador = false;
  bool get esTrabajador => _esTrabajador;

  final TrabajadorService trabajadorService = TrabajadorService();

  List<Trabajador> get trabajadores => _trabajadores;
  bool get cargando => _cargando;

  Future<void> cargarTrabajadores() async {
    _cargando = true;
    notifyListeners();

    try {
      _trabajadores = await trabajadorService.obtenerTrabajadores();
    } catch (e) {
      print('Error al cargar trabajadores: $e');
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  List<Trabajador> trabajadoresFiltrados(String categoria) {
    if (categoria == 'Todas') {
      return _trabajadores;
    }
    return _trabajadores
        .where((trabajador) => trabajador.profesion == categoria)
        .toList();
  }

  Future<Trabajador?> verificarSiEsTrabajador(String userId) async {
    return await trabajadorService.obtenerTrabajador(userId);
  }

  Future<void> registrarTrabajador(Map<String, dynamic> trabajadorData) async {
    await trabajadorService.registrarTrabajador(trabajadorData);
    _esTrabajador = true;
    notifyListeners();
  }

  Future<void> verificarRegistro(String? userId) async {
    _esTrabajador =
        await trabajadorService.verificarRegistroTrabajador(userId!);
    notifyListeners();
  }
}

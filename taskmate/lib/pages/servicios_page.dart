import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/controllers/servicio_controller.dart';
import 'package:taskmate/controllers/solicitud_controller.dart';
import 'package:taskmate/widgets/menu_lateral.dart';
import 'package:taskmate/widgets/servicio_list.dart';
import 'package:taskmate/widgets/solicitud_list.dart';
import 'package:taskmate/widgets/formulario_servicio.dart';
import 'package:taskmate/models/servicio_model.dart';

class ServiciosPage extends StatefulWidget {
  @override
  _ServiciosPageState createState() => _ServiciosPageState();
}

class _ServiciosPageState extends State<ServiciosPage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Provider.of<ServicioController>(context, listen: false).cargarServicios();
    Provider.of<SolicitudController>(context, listen: false)
        .cargarSolicitudes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _mostrarFormulario(Servicio? servicio) {
    showDialog(
      context: context,
      builder: (context) {
        return FormularioServicio(servicio: servicio);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Servicios y Solicitudes'),
        bottom: _selectedIndex == 0
            ? TabBar(controller: _tabController, tabs: [
                Tab(text: 'Pendientes'),
                Tab(text: 'Activos'),
                Tab(text: 'Cancelados'),
              ])
            : null,
      ),
      drawer: CustomDrawer(),
      body: _selectedIndex == 0
          ? TabBarView(controller: _tabController, children: [
              ServicioList(estado: 'pendiente'),
              ServicioList(estado: 'activo'),
              ServicioList(estado: 'cancelado'),
            ])
          : SolicitudList(),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: 'Servicios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Solicitudes',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() {
          _selectedIndex = index;
          if (index == 0) _tabController.index = 0;
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(
            null), // Mostrar el formulario para agregar un nuevo servicio
        child: Icon(Icons.add),
      ),
    );
  }
}

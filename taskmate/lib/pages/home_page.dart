import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/controllers/trabajador_controller.dart';
import 'package:taskmate/widgets/menu_lateral.dart';
import 'trabajador_detalle_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Categoría seleccionada (por defecto es "Todas").
  String categoriaSeleccionada = 'Todas';

  // Lista de categorías disponibles.
  final List<String> categorias = [
    'Todas',
    'Limpieza',
    'Plomería',
    'Jardinería',
  ];

  @override
  void initState() {
    super.initState();
    // Cargar los trabajadores al iniciar la página
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TrabajadorController>(context, listen: false)
          .cargarTrabajadores();
    });
  }

  @override
  Widget build(BuildContext context) {
    final trabajadorController = Provider.of<TrabajadorController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Trabajadores'),
      ),
      drawer: CustomDrawer(), // Usar el nuevo widget para el menú lateral
      body: Column(
        children: [
          // Dropdown para seleccionar la categoría
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButton<String>(
              value: categoriaSeleccionada,
              onChanged: (String? nuevaCategoria) {
                setState(() {
                  categoriaSeleccionada = nuevaCategoria!;
                });
              },
              items: categorias.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
          // Lista de trabajadores
          Expanded(
            child: trabajadorController.cargando
                ? Center(child: CircularProgressIndicator())
                : trabajadorController.trabajadores.isEmpty
                    ? Center(child: Text('No se encontraron trabajadores.'))
                    : ListView.builder(
                        itemCount: trabajadorController
                            .trabajadoresFiltrados(categoriaSeleccionada)
                            .length,
                        itemBuilder: (context, index) {
                          final trabajador =
                              trabajadorController.trabajadoresFiltrados(
                                  categoriaSeleccionada)[index];
                          return Card(
                            margin: EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 16.0),
                            child: ListTile(
                              leading: CircleAvatar(
                                radius: 30,
                                backgroundImage: NetworkImage(
                                  trabajador
                                      .imagenUrl, // URL de la imagen en Firebase Storage
                                ),
                              ),
                              title: Text(
                                trabajador.nombre,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(trabajador.profesion),
                              trailing: Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TrabajadorDetallePage(
                                        trabajador: trabajador),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

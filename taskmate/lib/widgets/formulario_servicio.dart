import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/controllers/servicio_controller.dart';
import 'package:taskmate/models/servicio_model.dart';
import 'package:taskmate/services/firebase_auth_service.dart';

class FormularioServicio extends StatefulWidget {
  final Servicio? servicio;

  FormularioServicio({this.servicio});

  @override
  _FormularioServicioState createState() => _FormularioServicioState();
}

class _FormularioServicioState extends State<FormularioServicio> {
  late TextEditingController tituloController;
  late TextEditingController descripcionController;
  late TextEditingController ubicacionController;
  late TextEditingController precioController;

  String? selectedCategory;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final FirebaseAuthService fas = FirebaseAuthService();

  @override
  void initState() {
    super.initState();
    tituloController = TextEditingController(text: widget.servicio?.titulo);
    descripcionController =
        TextEditingController(text: widget.servicio?.descripcion);
    ubicacionController =
        TextEditingController(text: widget.servicio?.ubicacion);
    precioController =
        TextEditingController(text: widget.servicio?.precio?.toString());

    selectedCategory = widget.servicio?.categoria;
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  void _guardarServicio() {
    if (tituloController.text.isEmpty ||
        descripcionController.text.isEmpty ||
        ubicacionController.text.isEmpty ||
        precioController.text.isEmpty ||
        selectedCategory == null ||
        selectedDate == null ||
        selectedTime == null) {
      _mostrarError('Por favor, complete todos los campos.');
      return;
    }

    double? precio;
    try {
      precio = double.parse(precioController.text);
    } catch (e) {
      _mostrarError('El precio debe ser un número válido.');
      return;
    }

    if (selectedDate!.isBefore(DateTime.now())) {
      _mostrarError('La fecha no puede ser anterior a hoy.');
      return;
    }

    final nuevoServicio = Servicio(
      id: widget.servicio?.id ?? '', // Generar ID si es nuevo
      titulo: tituloController.text,
      descripcion: descripcionController.text,
      ubicacion: ubicacionController.text,
      categoria: selectedCategory!,
      precio: precio,
      hora: DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        selectedTime!.hour,
        selectedTime!.minute,
      ),
      userId: fas.getCurrentUserId(),
    );

    if (widget.servicio == null) {
      // Agregar nuevo servicio
      Provider.of<ServicioController>(context, listen: false)
          .agregarServicio(nuevoServicio);
    } else {
      // Actualizar servicio existente
      final actualizadoServicio = widget.servicio!.copyWith(
        titulo: tituloController.text,
        descripcion: descripcionController.text,
        ubicacion: ubicacionController.text,
        categoria: selectedCategory!,
        precio: precio,
        hora: DateTime(
          selectedDate!.year,
          selectedDate!.month,
          selectedDate!.day,
          selectedTime!.hour,
          selectedTime!.minute,
        ),
      );
      Provider.of<ServicioController>(context, listen: false)
          .actualizarServicio(actualizadoServicio);
    }

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    tituloController.dispose();
    descripcionController.dispose();
    ubicacionController.dispose();
    precioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.servicio == null ? 'Agregar Servicio' : 'Editar Servicio'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: tituloController,
              decoration: InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: descripcionController,
              decoration: InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
            ),
            TextField(
              controller: ubicacionController,
              decoration: InputDecoration(labelText: 'Ubicación'),
            ),
            TextField(
              controller: precioController,
              decoration: InputDecoration(labelText: 'Precio'),
              keyboardType: TextInputType.number,
            ),
            // Selector de fecha
            TextButton(
              onPressed: () async {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2101),
                );
                if (pickedDate != null && pickedDate != selectedDate) {
                  setState(() {
                    selectedDate = pickedDate;
                  });
                }
              },
              child: Text(
                selectedDate == null
                    ? 'Seleccionar Fecha'
                    : 'Fecha: ${selectedDate!.toLocal()}'.split(' ')[0],
              ),
            ),
            // Selector de hora
            TextButton(
              onPressed: () async {
                final TimeOfDay? pickedTime = await showTimePicker(
                  context: context,
                  initialTime: selectedTime ?? TimeOfDay.now(),
                );
                if (pickedTime != null && pickedTime != selectedTime) {
                  setState(() {
                    selectedTime = pickedTime;
                  });
                }
              },
              child: Text(
                selectedTime == null
                    ? 'Seleccionar Hora'
                    : 'Hora: ${selectedTime!.hour}:${selectedTime!.minute.toString().padLeft(2, '0')}',
              ),
            ),
            // Selector de categoría
            DropdownButton<String>(
              value: selectedCategory,
              hint: Text('Seleccionar Categoría'),
              onChanged: (String? newValue) {
                setState(() {
                  selectedCategory = newValue;
                });
              },
              items: <String>[
                'Limpieza',
                'Jardinería',
                'Mudanza',
                'Reparaciones'
              ].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardarServicio,
          child: Text('Guardar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancelar'),
        ),
      ],
    );
  }
}

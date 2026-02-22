import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart'; // Para detectar plataforma
import '../controllers/trabajador_controller.dart';
import '../services/firebase_auth_service.dart';
import 'home_page.dart';

class RegistroTrabajadorPage extends StatefulWidget {
  final TrabajadorController trabajadorController;

  RegistroTrabajadorPage({required this.trabajadorController});

  @override
  _RegistroTrabajadorPageState createState() => _RegistroTrabajadorPageState();
}

class _RegistroTrabajadorPageState extends State<RegistroTrabajadorPage> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController profesionController = TextEditingController();
  final TextEditingController descripcionController = TextEditingController();
  String profesionSeleccionada = 'Jardinero';

  XFile? _imageFile; // Usar XFile en lugar de File
  String? _imageUrl; // URL para mostrar imagen cargada

  FirebaseAuthService fas = FirebaseAuthService();
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
        _imageUrl = pickedFile.path; // Para mostrar en Web
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
        _imageUrl = pickedFile.path;
      });
    }
  }

  Future<String> _uploadImage(XFile image) async {
    try {
      String fileName = path.basename(image.path);
      Reference storageRef =
          FirebaseStorage.instance.ref().child('trabajadores/$fileName');

      // Lee los datos de la imagen
      Uint8List imageData = await image.readAsBytes();

      // Sube los datos al storage
      UploadTask uploadTask = storageRef.putData(imageData);
      TaskSnapshot taskSnapshot = await uploadTask;

      // Obtiene la URL del archivo subido
      String downloadUrl = await taskSnapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Error al subir la imagen: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro como Trabajador'),
      ),
      drawer: _buildDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          child: ListView(
            children: [
              TextFormField(
                controller: nombreController,
                decoration: InputDecoration(labelText: 'Nombre completo'),
              ),
              SizedBox(height: 16),

              // Dropdown para selección de profesión
              DropdownButtonFormField<String>(
                value: profesionSeleccionada,
                onChanged: (value) {
                  setState(() {
                    profesionSeleccionada = value ?? ''; // Evita valores nulos
                    if (value == 'Otro') {
                      mostrarInputOtraProfesion = true;
                    } else {
                      mostrarInputOtraProfesion = false;
                    }
                  });
                },
                items: [
                  DropdownMenuItem(
                      child: Text("Jardinero"), value: "Jardinero"),
                  DropdownMenuItem(child: Text("Limpieza"), value: "Limpieza"),
                  DropdownMenuItem(child: Text("Plomería"), value: "Plomería"),
                  DropdownMenuItem(child: Text("Otro"), value: "Otro"),
                ],
                decoration: InputDecoration(labelText: 'Profesión u oficio'),
              ),

              SizedBox(height: 16),
              if (mostrarInputOtraProfesion)
                TextFormField(
                  controller: otraProfesionController,
                  decoration:
                      InputDecoration(labelText: 'Escriba su profesión'),
                ),
              SizedBox(height: 16),
              TextFormField(
                controller: descripcionController,
                decoration: InputDecoration(labelText: 'Descripción'),
                maxLines: 4,
              ),
              SizedBox(height: 16),
              _imageFile == null
                  ? Text("No hay imagen seleccionada")
                  : Image.network(_imageUrl ?? '', height: 150),
              SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: _pickImageFromGallery,
                    child: Text("Seleccionar imagen de galería"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _pickImage,
                    child: Text("Tomar foto"),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  try {
                    String imageUrl = '';

                    // Subir la imagen si está seleccionada
                    if (_imageFile != null) {
                      imageUrl = await _uploadImage(_imageFile!);
                      setState(() {
                        _imageUrl = imageUrl; // Actualiza la URL
                      });
                    }

                    // Determinar la profesión seleccionada
                    String profesionFinal = profesionSeleccionada;
                    if (profesionSeleccionada == 'Otro') {
                      profesionFinal = otraProfesionController.text;
                    }

                    // Registrar al trabajador en Firebase
                    await widget.trabajadorController.registrarTrabajador({
                      'id': fas.getCurrentUserId(),
                      'nombre': nombreController.text,
                      'profesion': profesionFinal,
                      'descripcion': descripcionController.text,
                      'calificacion': 0.0,
                      'imagenUrl': imageUrl,
                    });

                    // Mostrar un mensaje de éxito
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('¡Registro completado!')),
                    );

                    // Limpiar los campos y el estado
                    _clearFields();
                  } catch (e) {
                    // Manejar errores
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: Text('Registrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

// Variables para manejar la selección de profesión y el campo de "Otro"
  bool mostrarInputOtraProfesion = false;
  TextEditingController otraProfesionController = TextEditingController();

// Método para limpiar los campos y el estado
  void _clearFields() {
    setState(() {
      nombreController.clear();
      profesionSeleccionada = 'Jardinero'; // Valor predeterminado válido
      otraProfesionController.clear();
      descripcionController.clear();
      _imageFile = null;
      _imageUrl = null;
    });
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.orange),
            child: Text(
              'Menú Trabajador',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Regresar a Modo Usuario'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

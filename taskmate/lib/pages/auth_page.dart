import 'package:flutter/material.dart';
import 'package:taskmate/pages/home_page.dart';
import '../services/firebase_auth_service.dart';

class AuthPage extends StatefulWidget {
  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _authService = FirebaseAuthService();
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  String _email = '';
  String _password = '';
  String _name = '';
  String _ciudad = '';
  String _phoneNumber = '';
  DateTime? _birthDate;
  bool _isLoading = false;

  // Función para enviar los datos del formulario
  void _trySubmit() async {
    final isValid = _formKey.currentState?.validate();
    if (!isValid!) return;

    _formKey.currentState?.save();

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isLogin) {
        await _authService.signInWithEmail(_email, _password);
        debugPrint("Usuario conectado correctamente."); // Mensaje de éxito
        // Navega a la HomePage después de iniciar sesión
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      } else {
        // Registro
        if (_birthDate == null) {
          _showErrorDialog('Por favor selecciona una fecha de nacimiento.');
          return;
        }
        await _authService.signUpWithEmail(
          _email,
          _password,
          _name,
          _ciudad,
          _phoneNumber,
          _birthDate!,
        );
        debugPrint("Usuario registrado correctamente."); // Mensaje de éxito
        // Navega a la HomePage después de iniciar sesión
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      }
    } catch (error) {
      // Muestra un diálogo de error si algo falla
      _showErrorDialog(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Widget para mostrar el campo de fecha de nacimiento
  Widget _buildBirthDateField() {
    return TextFormField(
      key: ValueKey('birthDate'),
      decoration: InputDecoration(
        labelText: 'Fecha de nacimiento',
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      readOnly: true,
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (date != null) {
          setState(() {
            _birthDate = date;
          });
        }
      },
      validator: (value) {
        if (_birthDate == null) {
          return 'Selecciona una fecha de nacimiento';
        }
        // Verifica si el usuario es mayor de edad
        if (DateTime.now().year - _birthDate!.year < 18) {
          return 'Debes ser mayor de edad para registrarte';
        }
        return null;
      },
    );
  }

  // Método para mostrar diálogos de error
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _clearFields() {
    setState(() {
      _email = '';
      _password = '';
      _name = '';
      _phoneNumber = '';
      _birthDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[900], // Fondo oscuro
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // Logo y Título
                  Image.asset('assets/logo.png', height: 100),
                  Text(
                    'Taskmate',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20),

                  // Título dinámico
                  Text(
                    _isLogin ? 'Iniciar sesión' : 'Crear nueva cuenta',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  SizedBox(height: 20),

                  // Campos de texto
                  if (!_isLogin)
                    TextFormField(
                      key: ValueKey('name'),
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onSaved: (value) {
                        _name = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu nombre';
                        }
                        return null;
                      },
                    ),

                  if (!_isLogin) SizedBox(height: 10),

                  if (!_isLogin)
                    TextFormField(
                      key: ValueKey('phoneNumber'),
                      decoration: InputDecoration(
                        labelText: 'Teléfono',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onSaved: (value) {
                        _phoneNumber = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu número de teléfono';
                        }
                        return null;
                      },
                    ),

                  if (!_isLogin) SizedBox(height: 10),

                  // Campos de texto
                  if (!_isLogin)
                    TextFormField(
                      key: ValueKey('ciudad'),
                      decoration: InputDecoration(
                        labelText: 'Ciudad',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onSaved: (value) {
                        _ciudad = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu ciudad de residencia';
                        }
                        return null;
                      },
                    ),

                  if (!_isLogin) SizedBox(height: 10),

                  if (!_isLogin) _buildBirthDateField(),

                  SizedBox(height: 10),

                  TextFormField(
                    key: ValueKey('email'),
                    decoration: InputDecoration(
                      labelText: 'Correo',
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onSaved: (value) {
                      _email = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu correo';
                      }
                      if (!RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                          .hasMatch(value)) {
                        return 'Ingresa un correo válido';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 10),

                  TextFormField(
                    key: ValueKey('password'),
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    obscureText: true,
                    onSaved: (value) {
                      _password = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu contraseña';
                      }
                      if (value.length < 6) {
                        return 'La contraseña debe tener al menos 6 caracteres';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 20),

                  // Botón de acción
                  if (_isLoading)
                    CircularProgressIndicator()
                  else
                    ElevatedButton(
                      onPressed: _trySubmit,
                      child: Text(_isLogin ? 'Iniciar Sesión' : 'Registrarme'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor:
                            Colors.white, // Cambiar el color del texto a blanco
                        padding:
                            EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                        textStyle: TextStyle(fontSize: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),

                  SizedBox(height: 10),

                  // Alternar entre Login y Registro
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                        _clearFields(); // Limpia los campos al cambiar de modo
                      });
                    },
                    child: Text(
                      _isLogin
                          ? '¿No tienes una cuenta? Regístrate'
                          : '¿Ya tienes una cuenta? Inicia Sesión',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

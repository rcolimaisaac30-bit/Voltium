import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/db_manager.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _edadController = TextEditingController();
  final _carreraController = TextEditingController();
  final _grupoController = TextEditingController();
  String _sexoSeleccionado = 'M';

  @override
  void dispose() {
    _idController.dispose();
    _edadController.dispose();
    _carreraController.dispose();
    _grupoController.dispose();
    super.dispose();
  }

  Future<void> _guardarPerfil() async {
    if (_formKey.currentState!.validate()) {
      print('✅ Formulario validado');
      final userId = _idController.text.trim();
      final edad = _edadController.text.trim();
      final carrera = _carreraController.text.trim();
      final grupo = _grupoController.text.trim();

      print('📝 Datos: ID=$userId, Edad=$edad, Sexo=$_sexoSeleccionado, Carrera=$carrera, Grupo=$grupo');

      try {
        // Registrar en Supabase
        final db = DatabaseManager();
        print('🔄 Intentando registrar en Supabase...');
        final registrado = await db.registrarUsuario(
          userId,
          edad,
          _sexoSeleccionado,
          carrera,
          grupo,
        );

        print('✅ Resultado de registro: $registrado');

        if (registrado != null) {
          // Guardar perfil localmente
          final perfil = {
            'id': userId,
            'edad': edad,
            'sexo': _sexoSeleccionado,
            'carrera': carrera,
            'grupo': grupo,
          };

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_profile', jsonEncode(perfil));
          print('💾 Perfil guardado localmente');

          // Navegar al menú principal
          if (mounted) {
            print('🚀 Navegando al menú principal...');
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => MainScreen(perfil: perfil),
              ),
            );
          }
        } else {
          print('❌ Error: registrado es null');
          // Mostrar error
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al registrar el usuario en la base de datos.'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 1),
              ),
            );
          }
        }
      } catch (e) {
        print('❌ ERROR CAPTURADO: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      }
    } else {
      print('❌ Formulario NO validado');
    }
  }

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      color: Color(0xFF222222),
      fontWeight: FontWeight.bold,
      fontSize: 22,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF88B98A),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  blurRadius: 18,
                  color: Colors.black.withOpacity(0.1),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Crear Perfil',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Campo ID
                  TextFormField(
                    controller: _idController,
                    decoration: InputDecoration(
                      labelText: 'ID',
                      labelStyle: const TextStyle(color: Color(0xFF222222)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                    ),
                    style: textStyle,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu ID';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Campo Edad
                  TextFormField(
                    controller: _edadController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Edad',
                      labelStyle: const TextStyle(color: Color(0xFF222222)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                    ),
                    style: textStyle,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu edad';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Ingresa una edad válida';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Dropdown Sexo
                  DropdownButtonFormField<String>(
                    initialValue: _sexoSeleccionado,
                    decoration: InputDecoration(
                      labelText: 'Sexo',
                      labelStyle: const TextStyle(color: Color(0xFF222222)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                    ),
                    style: textStyle,
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('M')),
                      DropdownMenuItem(value: 'F', child: Text('F')),
                      DropdownMenuItem(value: 'Otro', child: Text('Otro')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _sexoSeleccionado = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 15),

                  // Campo Carrera
                  TextFormField(
                    controller: _carreraController,
                    decoration: InputDecoration(
                      labelText: 'Carrera',
                      labelStyle: const TextStyle(color: Color(0xFF222222)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                    ),
                    style: textStyle,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu carrera';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Campo Grupo
                  TextFormField(
                    controller: _grupoController,
                    decoration: InputDecoration(
                      labelText: 'Grupo',
                      labelStyle: const TextStyle(color: Color(0xFF222222)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF222222),
                          width: 3,
                        ),
                      ),
                    ),
                    style: textStyle,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu grupo';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 25),

                  // Botón Guardar Perfil
                  ElevatedButton(
                    onPressed: _guardarPerfil,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF222222),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Guardar Perfil',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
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

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'services/db_manager.dart';
import 'services/session_manager.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar DatabaseManager
  DatabaseManager();
  
  // Incrementar sesión si hay un perfil guardado
  final prefs = await SharedPreferences.getInstance();
  final perfilStr = prefs.getString('user_profile');
  
  if (perfilStr != null) {
    try {
      final perfil = jsonDecode(perfilStr);
      if (perfil['id'] != null) {
        final sesionManager = SesionManager(perfil['id']);
        await sesionManager.incrementarSesion();
      }
    } catch (e) {
      print('Error al incrementar sesión: $e');
    }
  }
  
  runApp(const VoltiumApp());
}

class VoltiumApp extends StatelessWidget {
  const VoltiumApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VOLTIUM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF88B98A), // Verde del fondo
        scaffoldBackgroundColor: const Color(0xFF88B98A),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkProfile();
  }

  Future<void> _checkProfile() async {
    // Esperar un momento para mostrar el logo
    await Future.delayed(const Duration(milliseconds: 500));
    
    final prefs = await SharedPreferences.getInstance();
    final perfilStr = prefs.getString('user_profile');
    
    if (!mounted) return;
    
    if (perfilStr != null) {
      // Si existe perfil, ir al menú principal
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => MainScreen(perfil: jsonDecode(perfilStr)),
        ),
      );
    } else {
      // Si no existe perfil, mostrar formulario de registro
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF88B98A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/Voltium_LOGO2.png',
              width: 300,
              height: 300,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

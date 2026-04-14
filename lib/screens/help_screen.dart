import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Función para mostrar la ventana de ayuda emergente
void mostrarAyuda(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.2), // Fondo overlay transparente
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: AyudaDialog(),
      );
    },
  );
}

class AyudaDialog extends StatefulWidget {
  @override
  _AyudaDialogState createState() => _AyudaDialogState();
}

class _AyudaDialogState extends State<AyudaDialog> {
  bool _mostrandoMenu = true;

  void _mostrarCodigoColores() {
    setState(() {
      _mostrandoMenu = false;
    });
  }

  void _abrirExplicacion() async {
    final url = Uri.parse('https://www.youtube.com/shorts/nbPFl_Icn78');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _mostrarMenuAyuda() {
    setState(() {
      _mostrandoMenu = true;
    });
  }

  void _cerrarAyuda() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 380,
      height: 420,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color(0xFF29c589), // Verde sólido
        borderRadius: BorderRadius.circular(30),
      ),
      child: _mostrandoMenu ? _buildMenuAyuda() : _buildCodigoColores(),
    );
  }

  Widget _buildMenuAyuda() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '¿Qué tipo de ayuda necesita?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        
        // Botón Código de Colores
        ElevatedButton(
          onPressed: _mostrarCodigoColores,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF29c589),
            foregroundColor: Colors.white,
            minimumSize: const Size(200, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Código de Colores',
            style: TextStyle(fontSize: 16),
          ),
        ),
        const SizedBox(height: 20),

        // Botón Video Explicativo
        ElevatedButton(
          onPressed: _abrirExplicacion,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF29c589),
            foregroundColor: Colors.white,
            minimumSize: const Size(200, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Video Explicativo',
            style: TextStyle(fontSize: 16),
          ),
        ),
        const SizedBox(height: 20),

        // Botón Cerrar Ayuda
        ElevatedButton(
          onPressed: _cerrarAyuda,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF29c589),
            foregroundColor: Colors.white,
            minimumSize: const Size(200, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Cerrar Ayuda',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildCodigoColores() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Imagen de la resistencia
        Expanded(
          child: Image.asset(
            'assets/images/Resistencia.png',
            width: 320,
            height: 320,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 20),
        
        // Botón Regresar
        ElevatedButton(
          onPressed: _mostrarMenuAyuda,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF29c589),
            foregroundColor: Colors.white,
            minimumSize: const Size(150, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Regresar',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}

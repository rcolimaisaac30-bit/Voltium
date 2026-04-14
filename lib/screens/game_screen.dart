import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../services/session_manager.dart';

// Clase para representar una ficha de dominó
class FichaDomino {
  final int id;
  int valor1;
  int valor2;
  bool mostrarColores; // true = mostrar colores, false = mostrar números

  FichaDomino({
    required this.id,
    required this.valor1,
    required this.valor2,
    this.mostrarColores = false,
  });

  void rotar() {
    final temp = valor1;
    valor1 = valor2;
    valor2 = temp;
  }

  bool puedeJugarseEn(int valorRequerido) {
    return valor1 == valorRequerido || valor2 == valorRequerido;
  }
}

class GameScreen extends StatefulWidget {
  final Map<String, dynamic> perfil;

  const GameScreen({Key? key, required this.perfil}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SesionManager _sesionManager;
  late Timer _timer;
  int _tiempoTranscurrido = 0;
  int _movimientos = 0;
  bool _juegoTerminado = false;
  String _estadoJuego = '';
  bool _turnoJugador = true;
  
  // Fichas del juego
  List<FichaDomino> _fichasJugador = [];
  List<FichaDomino> _fichasComputadora = [];
  List<FichaDomino> _pozo = [];
  List<FichaDomino> _tablero = [];
  
  // Modo de juego: true = jugador usa colores, false = jugador usa números
  bool _jugadorUsaColores = false;
  
  // Mapa de colores de resistencias
  final Map<int, MapEntry<Color, String>> COLORES_DOMINO = {
    0: const MapEntry(Colors.black, 'Negro'),
    1: const MapEntry(Color(0xFF8B4513), 'Marrón'),
    2: const MapEntry(Colors.red, 'Rojo'),
    3: const MapEntry(Colors.orange, 'Naranja'),
    4: const MapEntry(Colors.yellow, 'Amarillo'),
    5: const MapEntry(Colors.green, 'Verde'),
    6: const MapEntry(Colors.blue, 'Azul'),
    7: const MapEntry(Color(0xFF9C27B0), 'Púrpura'),
    8: const MapEntry(Colors.grey, 'Gris'),
    9: const MapEntry(Colors.white, 'Blanco'),
  };

  @override
  void initState() {
    super.initState();
    _sesionManager = SesionManager(widget.perfil['id']);
    _iniciarJuego();
    
    // Mostrar diálogo de inicio después de que el widget esté construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mostrarDialogoInicio();
    });
  }
  
  void _mostrarDialogoInicio() {
    if (!mounted) return;
    
    final fichaInicial = _tablero.isNotEmpty ? _tablero.first : null;
    if (fichaInicial == null) return;
    
  final modoJuego = _jugadorUsaColores 
    ? 'Tus fichas mostrarán COLORES de resistencias.\nLas fichas del centro mostrarán NÚMEROS.' 
    : 'Tus fichas mostrarán NÚMEROS.\nLas fichas del centro mostrarán COLORES de resistencias.';
    
    final inicioMensaje = _turnoJugador
        ? '¡Empiezas tú con la ficha [${fichaInicial.valor1}-${fichaInicial.valor2}]!'
        : 'La computadora empieza con [${fichaInicial.valor1}-${fichaInicial.valor2}]';
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Dominó de código de colores', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(modoJuego, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Text(inicioMensaje, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // Crear las 55 fichas del dominó cubano (0-9)
  List<FichaDomino> _crearTodasLasFichas() {
    List<FichaDomino> fichas = [];
    int id = 1;
    for (int i = 0; i <= 9; i++) {
      for (int j = i; j <= 9; j++) {
        fichas.add(FichaDomino(id: id++, valor1: i, valor2: j));
      }
    }
    return fichas;
  }

  void _iniciarJuego() {
    _tiempoTranscurrido = 0;
    _movimientos = 0;
    _juegoTerminado = false;
    _estadoJuego = '';
    _tablero.clear();
    
    // Decidir aleatoriamente si el jugador usa colores o números
    _jugadorUsaColores = Random().nextBool();
    
    // Crear y mezclar todas las fichas
    List<FichaDomino> todasLasFichas = _crearTodasLasFichas();
    todasLasFichas.shuffle();
    
    // Repartir 7 fichas a cada jugador
    _fichasJugador = todasLasFichas.sublist(0, 7);
    _fichasComputadora = todasLasFichas.sublist(7, 14);
    _pozo = todasLasFichas.sublist(14);
    
    // Configurar el modo de visualización según el jugador
    // Si jugador usa colores, entonces muestra colores; si usa números, muestra números
    for (var ficha in _fichasJugador) {
      ficha.mostrarColores = _jugadorUsaColores;
    }
    // La computadora usa el modo opuesto al jugador
    for (var ficha in _fichasComputadora) {
      ficha.mostrarColores = !_jugadorUsaColores;
    }
    
    // Determinar quién tiene la ficha más alta para empezar
    final mejorJugador = _fichasJugador.reduce((a, b) => 
      _valorFicha(a) > _valorFicha(b) ? a : b);
    final mejorComputadora = _fichasComputadora.reduce((a, b) => 
      _valorFicha(a) > _valorFicha(b) ? a : b);
    
    if (_valorFicha(mejorJugador) >= _valorFicha(mejorComputadora)) {
      _turnoJugador = true;
      _tablero.add(mejorJugador);
      _fichasJugador.remove(mejorJugador);
      // El mensaje se mostrará en el build con un indicador visual
    } else {
      _turnoJugador = false;
      _tablero.add(mejorComputadora);
      _fichasComputadora.remove(mejorComputadora);
      // El mensaje se mostrará en el build con un indicador visual
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _turnoComputadora();
      });
    }
    
    // Iniciar temporizador
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_juegoTerminado && mounted) {
        setState(() {
          _tiempoTranscurrido++;
        });
      }
    });
    
    setState(() {});
  }

  int _valorFicha(FichaDomino ficha) {
    // Priorizar dobles, luego suma de valores
    if (ficha.valor1 == ficha.valor2) {
      return 1000 + ficha.valor1;
    }
    return ficha.valor1 + ficha.valor2;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _terminarJuego(bool ganado) async {
    if (_juegoTerminado) return;
    
    setState(() {
      _juegoTerminado = true;
      _estadoJuego = ganado ? 'GANO' : 'PERDIO';
    });
    
    _timer.cancel();
    
    // Formatear tiempo
    final horas = _tiempoTranscurrido ~/ 3600;
    final minutos = (_tiempoTranscurrido % 3600) ~/ 60;
    final segundos = _tiempoTranscurrido % 60;
    final tiempoStr = '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}:${segundos.toString().padLeft(2, '0')}';
    
    // Registrar partida
    await _sesionManager.incrementarTiempo(_tiempoTranscurrido);
    await _sesionManager.incrementarPartidas();
    
    // Obtener número de partida
    final datos = await _sesionManager.obtenerDatos();
    final numeroPartida = datos['partidas'] ?? 1;
    
    await _sesionManager.registrarPartidaIndividual(
      numeroPartida,
      tiempoStr,
      _estadoJuego,
      _movimientos,
    );
    
    // Mostrar diálogo de resultado
    _mostrarDialogoResultado(ganado);
  }

  void _mostrarDialogoResultado(bool ganado) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(ganado ? '🎉 ¡Ganaste!' : '😢 Perdiste'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tiempo: ${_formatearTiempo(_tiempoTranscurrido)}'),
              Text('Movimientos: $_movimientos'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _iniciarJuego();
                });
              },
              child: const Text('Jugar de Nuevo'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Volver al menú
              },
              child: const Text('Menú Principal'),
            ),
          ],
        );
      },
    );
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  String _formatearTiempo(int segundos) {
    final minutos = segundos ~/ 60;
    final segs = segundos % 60;
    return '${minutos.toString().padLeft(2, '0')}:${segs.toString().padLeft(2, '0')}';
  }

  // Turno de la computadora
  void _turnoComputadora() async {
    if (_juegoTerminado || _turnoJugador) return;
    
    await Future.delayed(const Duration(milliseconds: 1000));
    
    if (!mounted) return;
    
    final valorArriba = _tablero.first.valor1;
    final valorAbajo = _tablero.last.valor2;
    
    // Buscar una ficha jugable
    FichaDomino? fichaJugable;
    bool jugarArriba = false;
    
    for (var ficha in _fichasComputadora) {
      if (ficha.puedeJugarseEn(valorArriba)) {
        fichaJugable = ficha;
        jugarArriba = true;
        break;
      } else if (ficha.puedeJugarseEn(valorAbajo)) {
        fichaJugable = ficha;
        jugarArriba = false;
        break;
      }
    }
    
    // Si no tiene ficha, tomar del pozo
    if (fichaJugable == null && _pozo.isNotEmpty) {
      fichaJugable = _pozo.removeAt(0);
      fichaJugable.mostrarColores = !_jugadorUsaColores; // Usar el modo opuesto al jugador
      _fichasComputadora.add(fichaJugable);
      _mostrarMensaje('La computadora tomó del pozo. Quedan ${_pozo.length} fichas.');
      setState(() {});
      Future.delayed(const Duration(seconds: 1), () => _turnoComputadora());
      return;
    }
    
    if (fichaJugable == null) {
      // No puede jugar, pasa turno
      _mostrarMensaje('La computadora no puede jugar. Es tu turno.');
      setState(() {
        _turnoJugador = true;
      });
      return;
    }
    
    // Jugar la ficha
    _fichasComputadora.remove(fichaJugable);
    
    if (jugarArriba) {
      if (fichaJugable.valor2 != valorArriba) {
        fichaJugable.rotar();
      }
      _tablero.insert(0, fichaJugable);
    } else {
      if (fichaJugable.valor1 != valorAbajo) {
        fichaJugable.rotar();
      }
      _tablero.add(fichaJugable);
    }
    
    setState(() {});
    
    // Verificar si la computadora ganó
    if (_fichasComputadora.isEmpty) {
      _terminarJuego(false);
      return;
    }
    
    _mostrarMensaje('La computadora jugó una ficha. Es tu turno.');
    setState(() {
      _turnoJugador = true;
    });
  }

  // Intentar jugar una ficha del jugador
  void _intentarJugarFicha(FichaDomino ficha, bool arriba) {
    if (!_turnoJugador || _juegoTerminado) return;
    
    final valorRequerido = arriba ? _tablero.first.valor1 : _tablero.last.valor2;
    
    if (!ficha.puedeJugarseEn(valorRequerido)) {
      _mostrarMensaje('Esta ficha no se puede jugar aquí.');
      return;
    }
    
    // Orientar la ficha correctamente
    if (arriba) {
      if (ficha.valor2 != valorRequerido) {
        ficha.rotar();
      }
      _tablero.insert(0, ficha);
    } else {
      if (ficha.valor1 != valorRequerido) {
        ficha.rotar();
      }
      _tablero.add(ficha);
    }
    
    _fichasJugador.remove(ficha);
    _movimientos++;
    
    setState(() {});
    
    // Verificar si el jugador ganó
    if (_fichasJugador.isEmpty) {
      _terminarJuego(true);
      return;
    }
    
    // Turno de la computadora
    setState(() {
      _turnoJugador = false;
    });
    Future.delayed(const Duration(seconds: 1), () => _turnoComputadora());
  }

  // Tomar ficha del pozo
  void _tomarDelPozo() {
    if (!_turnoJugador || _pozo.isEmpty || _juegoTerminado) return;
    
    final ficha = _pozo.removeAt(0);
    ficha.mostrarColores = _jugadorUsaColores; // Asignar el modo del jugador
    _fichasJugador.add(ficha);
    _movimientos++;
    
    _mostrarMensaje('Tomaste una ficha del pozo. Quedan ${_pozo.length}');
    setState(() {});
  }

  // Pasar turno
  void _pasarTurno() {
    if (!_turnoJugador || _juegoTerminado) return;
    
    _mostrarMensaje('Pasaste el turno.');
    _movimientos++;
    setState(() {
      _turnoJugador = false;
    });
    Future.delayed(const Duration(seconds: 1), () => _turnoComputadora());
  }

  // Mostrar el tablero completo con efecto serpiente
  void _mostrarTableroCompleto() {
    if (_tablero.isEmpty) {
      _mostrarMensaje('El tablero está vacío.');
      return;
    }
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFF1B4D3E),
          child: Container(
            padding: const EdgeInsets.all(16),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.95,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Tablero Completo',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_tablero.length} fichas jugadas',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const Divider(color: Colors.white54),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: _construirTableroSerpiente(),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF29c589),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'Cerrar',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Construir el tablero en forma de serpiente manteniendo conexiones
  Widget _construirTableroSerpiente() {
    if (_tablero.isEmpty) return const SizedBox.shrink();

  const int fichasPorFila = 7;
  const double ladoFicha = 18.0; // un poco más pequeñas en "Ver tablero"
    
    List<Widget> filas = [];
    int indice = 0;
    int numeroFila = 0;

    while (indice < _tablero.length) {
      bool esFilaIzqDer = (numeroFila % 2 == 0);
      List<Widget> fichasDeEstaFila = [];
      int fichasEnEstaFila = min(fichasPorFila, _tablero.length - indice);
      
      for (int posEnFila = 0; posEnFila < fichasEnEstaFila; posEnFila++) {
        FichaDomino ficha = _tablero[indice];
        bool esUltimaDelJuego = (indice == _tablero.length - 1);
        bool esUltimaDeFila = (posEnFila == fichasEnEstaFila - 1);
        
        // Solo la última ficha de cada fila (si hay siguiente fila) se dibuja vertical para girar.
        bool esVertical = esUltimaDeFila && !esUltimaDelJuego;
        
        // Determinar cómo mostrar los valores según la dirección de la fila
        int valorIzq, valorDer;
        
        if (esFilaIzqDer) {
          // Fila de izquierda a derecha: mostrar normal
          valorIzq = ficha.valor1;
          valorDer = ficha.valor2;
        } else {
          // Fila de derecha a izquierda: invertir valores para mantener continuidad visual
          valorIzq = ficha.valor2;
          valorDer = ficha.valor1;
        }
        
        final bool girar180 = ((indice + 1) % 7 == 0);
        fichasDeEstaFila.add(
          _construirFichaDominoTablero(
            esVertical,
            ladoFicha,
            indice,
            valorIzq,
            valorDer,
            esFilaIzqDer,
            girar180,
          ),
        );
        
        indice++;
      }
      
      // Si es fila de derecha a izquierda, invertir el orden de los widgets
      if (!esFilaIzqDer) {
        fichasDeEstaFila = fichasDeEstaFila.reversed.toList();
      }
      
      filas.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: fichasDeEstaFila,
          ),
        ),
      );
      
      numeroFila++;
    }
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: filas,
    );
  }

  // Construir ficha para el tablero con valores específicos
  Widget _construirFichaDominoTablero(bool esVertical, double lado, int indice, int valorIzq, int valorDer, bool esFilaIzqDer, bool girar180) {
    final colorIzq = COLORES_DOMINO[valorIzq]!.key;
    final colorDer = COLORES_DOMINO[valorDer]!.key;
    bool mostrarNumeros = _jugadorUsaColores;

    Widget mitad(int valor, Color color) {
      return Container(
        width: lado,
        height: lado,
        decoration: BoxDecoration(
          color: mostrarNumeros ? Colors.white : color,
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: Center(
          child: mostrarNumeros
              ? Text(
                  valor.toString(),
                  style: TextStyle(
                    fontSize: lado * 0.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                )
              : null,
        ),
      );
    }

    Widget contenido;
    if (esVertical) {
      // En fila Izq->Der (girando hacia abajo): arriba va el lado derecho (valorDer).
      // En fila Der->Izq (girando hacia arriba): arriba va el lado izquierdo (valorIzq).
      int arribaValorBase = esFilaIzqDer ? valorDer : valorIzq;
      Color arribaColorBase = esFilaIzqDer ? colorDer : colorIzq;
      int abajoValorBase = esFilaIzqDer ? valorIzq : valorDer;
      Color abajoColorBase = esFilaIzqDer ? colorIzq : colorDer;

      // Si hay que girar 180°, intercambiar arriba/abajo
      final int arribaValor = girar180 ? abajoValorBase : arribaValorBase;
      final Color arribaColor = girar180 ? abajoColorBase : arribaColorBase;
      final int abajoValor = girar180 ? arribaValorBase : abajoValorBase;
      final Color abajoColor = girar180 ? arribaColorBase : abajoColorBase;

      contenido = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mitad(arribaValor, arribaColor),
          Container(height: 1, color: Colors.black),
          mitad(abajoValor, abajoColor),
        ],
      );
    } else {
      // Horizontal; si se requiere 180°, intercambiar izquierda/derecha
      final int izqValor = girar180 ? valorDer : valorIzq;
      final Color izqColor = girar180 ? colorDer : colorIzq;
      final int derValor = girar180 ? valorIzq : valorDer;
      final Color derColor = girar180 ? colorIzq : colorDer;

      contenido = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mitad(izqValor, izqColor),
          Container(width: 1, color: Colors.black),
          mitad(derValor, derColor),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.all(1.0),
      padding: const EdgeInsets.all(0.8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(2.5),
        border: Border.all(
          color: Colors.black87,
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 1.2,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: Stack(
        children: [
          contenido,
          // Número de secuencia pequeño
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                '${indice + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Construir las fichas del tablero central con límite de visualización
  List<Widget> _construirFichasTableroConLimite() {
    if (_tablero.isEmpty) return [];
    
    // Si hay 7 o menos fichas, mostrar todas
    if (_tablero.length <= 7) {
      return _tablero.map((ficha) => 
        _construirFicha(ficha, esJugador: true, enTablero: true)
      ).toList();
    }
    
    // Si hay más de 7, mostrar 3 del inicio, indicador, y 3 del final
    List<Widget> fichasVisibles = [];
    
    // Primeras 3 fichas
    for (int i = 0; i < 3; i++) {
      fichasVisibles.add(
        _construirFicha(_tablero[i], esJugador: true, enTablero: true)
      );
    }
    
    // Indicador de fichas ocultas
    fichasVisibles.add(
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white54, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '• • •',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_tablero.length - 6} fichas',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
    
    // Últimas 3 fichas
    for (int i = _tablero.length - 3; i < _tablero.length; i++) {
      fichasVisibles.add(
        _construirFicha(_tablero[i], esJugador: true, enTablero: true)
      );
    }
    
    return fichasVisibles;
  }

  Widget _construirFicha(
    FichaDomino ficha, {
    bool esJugador = true,
    bool enTablero = false,
    bool forzarVertical = false,
    double lado = 40,
  }) {
    final color1 = COLORES_DOMINO[ficha.valor1]!.key;
    final color2 = COLORES_DOMINO[ficha.valor2]!.key;

    // Las fichas del tablero muestran el modo opuesto al del usuario
    // (si el usuario usa colores -> tablero en números; si usa números -> tablero en colores)
    // Las fichas del jugador muestran según su modo (_jugadorUsaColores)
    // Las fichas de la computadora (cuando esJugador=false y no enTablero) no se ven
    bool mostrarNumeros;
    if (enTablero) {
      mostrarNumeros = _jugadorUsaColores; // opuesto al usuario
    } else if (esJugador) {
      mostrarNumeros = !_jugadorUsaColores; // Si usa colores, no muestra números
    } else {
      mostrarNumeros = _jugadorUsaColores; // La computadora usa lo opuesto
    }

    final bool esDoble = ficha.valor1 == ficha.valor2;
    final bool dibujarVertical = forzarVertical || esDoble;

    Widget mitad(int valor, Color color) {
      return Container(
        width: lado,
        height: lado,
        decoration: BoxDecoration(
          color: mostrarNumeros ? Colors.white : color,
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: Center(
          child: mostrarNumeros
              ? Text(
                  valor.toString(),
                  style: TextStyle(
                    fontSize: lado * 0.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                )
              : null,
        ),
      );
    }

    final Widget contenido = dibujarVertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              mitad(ficha.valor1, color1),
              const SizedBox(height: 1),
              mitad(ficha.valor2, color2),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mitad(ficha.valor1, color1),
              const SizedBox(width: 1),
              mitad(ficha.valor2, color2),
            ],
          );

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: esJugador ? Colors.black : const Color(0xFF8B4513),
          width: 2,
        ),
      ),
      child: contenido,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B4D3E),
      appBar: AppBar(
        title: const Text('VOLTIUM - Dominó'),
        backgroundColor: const Color(0xFF29c589),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatearTiempo(_tiempoTranscurrido),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra superior con movimientos, fichas y botón finalizar
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black87,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Movimientos: $_movimientos',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(width: 12),
                Text(
                  'Fichas: ${_fichasJugador.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Finalizar Juego'),
                        content: const Text('¿Deseas abandonar la partida?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _terminarJuego(false);
                            },
                            child: const Text('Finalizar'),
                          ),
                        ],
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('Finalizar'),
                ),
              ],
            ),
          ),
          // Fichas de la computadora
          Container(
            height: 100,
            color: const Color(0xFF2A5A4A),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'PC: ',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                ..._fichasComputadora.map((f) => Container(
                  width: 48,
                  height: 88,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFF8B4513), width: 2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                )),
              ],
            ),
          ),
          
          // Indicador de turno y botones
          Container(
            padding: const EdgeInsets.all(8),
            color: _turnoJugador ? Colors.green : Colors.red,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _turnoJugador ? 'TU TURNO' : 'TURNO PC',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _tomarDelPozo,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text('Pozo (${_pozo.length})'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                ElevatedButton(
                  onPressed: _pasarTurno,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Pasar'),
                ),
                ElevatedButton.icon(
                  onPressed: _mostrarTableroCompleto,
                  icon: const Icon(Icons.grid_view, size: 18),
                  label: const Text('Ver Tablero'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF29c589),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          
          // Tablero central con zonas de drop a izquierda y derecha
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Zona de drop izquierda (inicio del tablero)
                    DragTarget<FichaDomino>(
                      onWillAcceptWithDetails: (data) => _turnoJugador && !_juegoTerminado,
                      onAcceptWithDetails: (details) => _intentarJugarFicha(details.data, true),
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          width: 60,
                          height: 100,
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: candidateData.isNotEmpty ? Colors.greenAccent : Colors.grey,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black26,
                          ),
                          // Flecha apuntando hacia el centro
                          child: const Icon(Icons.arrow_forward, color: Colors.white60),
                        );
                      },
                    ),

                    // Fichas del tablero (zona central)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _construirFichasTableroConLimite(),
                    ),

                    // Zona de drop derecha (final del tablero)
                    DragTarget<FichaDomino>(
                      onWillAcceptWithDetails: (data) => _turnoJugador && !_juegoTerminado,
                      onAcceptWithDetails: (details) => _intentarJugarFicha(details.data, false),
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          width: 60,
                          height: 100,
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: candidateData.isNotEmpty ? Colors.greenAccent : Colors.grey,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black26,
                          ),
                          // Flecha apuntando hacia el centro
                          child: const Icon(Icons.arrow_back, color: Colors.white60),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Fichas del jugador
          Container(
            height: 140,
            color: const Color(0xFF2A5A4A),
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _fichasJugador.map((ficha) {
                  return Draggable<FichaDomino>(
                    data: ficha,
                    feedback: Material(
                      color: Colors.transparent,
                      child: _construirFicha(ficha, forzarVertical: true),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: _construirFicha(ficha, forzarVertical: true),
                    ),
                    child: GestureDetector(
                      onDoubleTap: () {
                        setState(() {
                          ficha.rotar();
                        });
                      },
                      child: _construirFicha(ficha, forzarVertical: true),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          // Barra inferior negra vacía
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black87,
          ),
        ],
      ),
    );
  }
}

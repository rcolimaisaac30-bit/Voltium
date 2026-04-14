import 'db_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SesionManager {
  final String userId;
  final DatabaseManager db;
  SharedPreferences? _prefs;

  SesionManager(this.userId) : db = DatabaseManager() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    await crearRegistroUsuario();
  }

  // Crear registro de sesión si no existe
  Future<void> crearRegistroUsuario() async {
    final filtro = {'user_id': 'eq.$userId'};
    final sesionesExistentes = await db.select('sesion', filtro);

    if (sesionesExistentes == null || sesionesExistentes.isEmpty) {
      await db.registrarSesion(userId, 0, '00:00:00', 0);
    }
  }

  // Incrementar sesión cuando el usuario abre la app
  Future<void> incrementarSesion() async {
    final filtro = {'user_id': 'eq.$userId'};
    final sesionesActuales = await db.select('sesion', filtro);

    if (sesionesActuales != null && sesionesActuales.isNotEmpty) {
      await db.actualizarSesion(userId, 1, '00:00:00', 0);
    } else {
      await db.registrarSesion(userId, 1, '00:00:00', 0);
    }
  }

  // Incrementar tiempo de juego
  Future<void> incrementarTiempo(int segundos) async {
    final filtro = {'user_id': 'eq.$userId'};
    final sesionesActuales = await db.select('sesion', filtro);

    int h = segundos ~/ 3600;
    int m = (segundos % 3600) ~/ 60;
    int s = segundos % 60;
    String tiempoStr = '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    if (sesionesActuales != null && sesionesActuales.isNotEmpty) {
      await db.actualizarSesion(userId, 0, tiempoStr, 0);
    } else {
      await db.registrarSesion(userId, 0, tiempoStr, 0);
    }
  }

  // Incrementar partidas jugadas
  Future<void> incrementarPartidas() async {
    final filtro = {'user_id': 'eq.$userId'};
    final sesionesActuales = await db.select('sesion', filtro);

    if (sesionesActuales != null && sesionesActuales.isNotEmpty) {
      await db.actualizarSesion(userId, 0, '00:00:00', 1);
    } else {
      await db.registrarSesion(userId, 0, '00:00:00', 1);
    }
  }

  // Obtener datos de sesión
  Future<Map<String, dynamic>> obtenerDatos() async {
    return await db.obtenerDatosSesion(userId);
  }

  // Registrar partida individual
  Future<void> registrarPartidaIndividual(
    int numeroPartida, 
    String tiempo, 
    String estado, 
    int movimientos
  ) async {
    print('📊 DEBUG sesion_manager: Recibido $movimientos movimientos para partida $numeroPartida');
    await db.registrarPartida(userId, numeroPartida, tiempo, estado, movimientos);
  }

  // Guardar datos localmente para la sesión actual
  Future<void> guardarPerfilLocal(Map<String, dynamic> perfil) async {
    await _prefs?.setString('user_profile', perfil.toString());
  }

  // Cargar perfil local
  Future<String?> cargarPerfilLocal() async {
    return _prefs?.getString('user_profile');
  }
}

import 'package:http/http.dart' as http;
import 'dart:convert';

// Configuración de Supabase - MISMAS CREDENCIALES DEL CÓDIGO PYTHON
const String SUPABASE_URL = "https://esvonxxkcujuaaxifjsw.supabase.co";
const String SUPABASE_API_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVzdm9ueHhrY3VqdWFheGlmanN3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTExMjgwNjgsImV4cCI6MjA2NjcwNDA2OH0.VTvzI7S1qs8kUjk4AYiTl0iSL1EQ3YT9AJF3swT8gT0";

class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();

  factory DatabaseManager() {
    return _instance;
  }

  DatabaseManager._internal();

  Map<String, String> get _headers => {
    'apikey': SUPABASE_API_KEY,
    'Authorization': 'Bearer $SUPABASE_API_KEY',
    'Content-Type': 'application/json',
    'Prefer': 'return=representation',
  };

  // INSERT - Equivalente a insert() en Python
  Future<dynamic> insert(String table, Map<String, dynamic> data) async {
    try {
      final url = Uri.parse('$SUPABASE_URL/rest/v1/$table');
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode(data),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        print('Error Supabase INSERT: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error INSERT: $e');
      return null;
    }
  }

  // SELECT - Equivalente a select() en Python
  Future<List<dynamic>?> select(String table, Map<String, String>? filters) async {
    try {
      var url = Uri.parse('$SUPABASE_URL/rest/v1/$table');
      
      if (filters != null) {
        url = url.replace(queryParameters: {'select': '*', ...filters});
      } else {
        url = url.replace(queryParameters: {'select': '*'});
      }

      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        print('Error Supabase SELECT: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error SELECT: $e');
      return null;
    }
  }

  // UPDATE - Equivalente a update() en Python
  Future<dynamic> update(String table, Map<String, String> filters, Map<String, dynamic> data) async {
    try {
      final url = Uri.parse('$SUPABASE_URL/rest/v1/$table').replace(queryParameters: filters);
      final response = await http.patch(
        url,
        headers: _headers,
        body: jsonEncode(data),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          return jsonDecode(response.body);
        } catch (_) {
          return true;
        }
      } else {
        print('Error Supabase UPDATE: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error UPDATE: $e');
      return null;
    }
  }

  // REGISTRAR USUARIO - Equivalente a registrar_usuario() en Python
  Future<String?> registrarUsuario(String userId, String edad, String sexo, String carrera, String grupo) async {
    final data = {
      'user_id': userId,
      'edad': edad,
      'sexo': sexo,
      'carrera': carrera,
      'grupo': grupo,
    };

    final result = await insert('USERS', data);
    
    if (result != null && result is List && result.isNotEmpty) {
      return result[0]['user_id']?.toString();
    } else if (result != null && result is Map && result.containsKey('user_id')) {
      return result['user_id']?.toString();
    }
    
    return userId; // Retornar el userId que se envió
  }

  // REGISTRAR SESIÓN - Equivalente a registrar_sesion() en Python
  Future<dynamic> registrarSesion(String userId, int sesiones, String tiempo, int partidas) async {
    final data = {
      'user_id': userId,
      'sesiones': sesiones,
      'tiempo': tiempo,
      'partidas': partidas,
    };

    return await insert('sesion', data);
  }

  // ACTUALIZAR SESIÓN - Equivalente a actualizar_sesion() en Python
  Future<dynamic> actualizarSesion(String userId, int sesiones, String tiempo, int partidas) async {
    // Buscar la sesión actual
    final filtro = {'user_id': 'eq.$userId'};
    final sesionesActuales = await select('sesion', filtro);

    if (sesionesActuales != null && sesionesActuales.isNotEmpty) {
      final sesion = sesionesActuales[0];
      
      // Sumar los valores
      final nuevasSesiones = (sesion['sesiones'] ?? 0) + sesiones;
      final nuevasPartidas = (sesion['partidas'] ?? 0) + partidas;
      
      // Sumar tiempo en formato hh:mm:ss
      final tiempoActual = sesion['tiempo'] ?? '00:00:00';
      final nuevoTiempo = _sumarTiempos(tiempoActual, tiempo);
      
      // Actualizar la fila
      final updateFiltro = {'user_id': 'eq.$userId'};
      final data = {
        'sesiones': nuevasSesiones,
        'tiempo': nuevoTiempo,
        'partidas': nuevasPartidas,
      };

      return await update('sesion', updateFiltro, data);
    } else {
      print('No existe sesion para user_id $userId');
      return null;
    }
  }

  // REGISTRAR PARTIDA - Equivalente a registrar_partida() en Python
  Future<dynamic> registrarPartida(
    String userId, 
    int numeroPartida, 
    String tiempo, 
    String estado, 
    int movimientos
  ) async {
    final data = {
      'user_id': userId,
      'numero_partida': numeroPartida,
      'tiempo': tiempo,
      'estado': estado,
      'movimientos': movimientos,
    };

    print('🗄️ DEBUG db_manager: Enviando a Supabase - Movimientos: $movimientos');
    return await insert('partida', data);
  }

  // SUMAR TIEMPOS - Función auxiliar
  String _sumarTiempos(String tiempo1, String tiempo2) {
    List<int> parsearTiempo(String tiempo) {
      final partes = tiempo.split(':');
      return [
        int.parse(partes[0]),
        int.parse(partes[1]),
        int.parse(partes[2]),
      ];
    }

    final t1 = parsearTiempo(tiempo1);
    final t2 = parsearTiempo(tiempo2);

    int totalSegundos = (t1[0] * 3600 + t1[1] * 60 + t1[2]) + 
                       (t2[0] * 3600 + t2[1] * 60 + t2[2]);

    int horas = totalSegundos ~/ 3600;
    int minutos = (totalSegundos % 3600) ~/ 60;
    int segundos = totalSegundos % 60;

    return '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}:${segundos.toString().padLeft(2, '0')}';
  }

  // OBTENER DATOS DE SESIÓN
  Future<Map<String, dynamic>> obtenerDatosSesion(String userId) async {
    final filtro = {'user_id': 'eq.$userId'};
    final sesiones = await select('sesion', filtro);

    if (sesiones != null && sesiones.isNotEmpty) {
      final datos = sesiones[0];
      return {
        'sesiones': datos['sesiones'] ?? 0,
        'tiempo': datos['tiempo'] ?? '00:00:00',
        'partidas': datos['partidas'] ?? 0,
      };
    }

    return {
      'sesiones': 0,
      'tiempo': '00:00:00',
      'partidas': 0,
    };
  }

  // VERIFICAR SI EXISTE USUARIO
  Future<bool> hasUser(String userId) async {
    final filtro = {'user_id': 'eq.$userId'};
    final usuarios = await select('USERS', filtro);
    return usuarios != null && usuarios.isNotEmpty;
  }

  // OBTENER USUARIO ACTUAL
  Future<Map<String, dynamic>?> getUsuario(String userId) async {
    final filtro = {'user_id': 'eq.$userId'};
    final usuarios = await select('USERS', filtro);
    
    if (usuarios != null && usuarios.isNotEmpty) {
      return usuarios[0];
    }
    
    return null;
  }
}

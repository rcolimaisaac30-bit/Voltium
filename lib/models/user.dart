class PerfilUsuario {
  final String userId;
  final String edad;
  final String sexo;
  final String carrera;
  final String grupo;

  PerfilUsuario({
    required this.userId,
    required this.edad,
    required this.sexo,
    required this.carrera,
    required this.grupo,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'edad': edad,
      'sexo': sexo,
      'carrera': carrera,
      'grupo': grupo,
    };
  }

  factory PerfilUsuario.fromJson(Map<String, dynamic> json) {
    return PerfilUsuario(
      userId: json['user_id'] as String,
      edad: json['edad'] as String,
      sexo: json['sexo'] as String,
      carrera: json['carrera'] as String,
      grupo: json['grupo'] as String,
    );
  }

  @override
  String toString() {
    return 'PerfilUsuario{userId: $userId, edad: $edad, sexo: $sexo, carrera: $carrera, grupo: $grupo}';
  }
}

class Sesion {
  final String userId;
  int sesiones;
  String tiempo;
  int partidas;

  Sesion({
    required this.userId,
    required this.sesiones,
    required this.tiempo,
    required this.partidas,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'sesiones': sesiones,
      'tiempo': tiempo,
      'partidas': partidas,
    };
  }

  factory Sesion.fromJson(Map<String, dynamic> json) {
    return Sesion(
      userId: json['user_id'] as String,
      sesiones: json['sesiones'] as int,
      tiempo: json['tiempo'] as String,
      partidas: json['partidas'] as int,
    );
  }
}

class Partida {
  final String userId;
  final int numeroPartida;
  final String tiempo;
  final String estado; // 'Ganada' o 'Perdida'
  final int movimientos;

  Partida({
    required this.userId,
    required this.numeroPartida,
    required this.tiempo,
    required this.estado,
    required this.movimientos,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'numero_partida': numeroPartida,
      'tiempo': tiempo,
      'estado': estado,
      'movimientos': movimientos,
    };
  }

  factory Partida.fromJson(Map<String, dynamic> json) {
    return Partida(
      userId: json['user_id'] as String,
      numeroPartida: json['numero_partida'] as int,
      tiempo: json['tiempo'] as String,
      estado: json['estado'] as String,
      movimientos: json['movimientos'] as int,
    );
  }
}

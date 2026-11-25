enum ModoRespuesta { texto, voz }

/// Lo que el usuario elige en "Configurar sección".
class ConfigEntrevista {
  final String username;
  final String categoria;
  final int cantidad;
  final int segundos; // tiempo por pregunta
  final ModoRespuesta modo;

  const ConfigEntrevista({
    required this.username,
    required this.categoria,
    required this.cantidad,
    required this.segundos,
    required this.modo,
  });
}

class RespuestaSesion {
  final String pregunta;
  final String respuesta;
  final double puntaje; // 0.0 a 1.0

  const RespuestaSesion({
    required this.pregunta,
    required this.respuesta,
    required this.puntaje,
  });

  int get porcentaje => (puntaje * 100).round();

  Map<String, dynamic> toJson() => {
        'pregunta': pregunta,
        'respuesta': respuesta,
        'puntaje': puntaje,
      };

  factory RespuestaSesion.fromJson(Map<String, dynamic> json) =>
      RespuestaSesion(
        pregunta: json['pregunta'] as String,
        respuesta: json['respuesta'] as String,
        puntaje: (json['puntaje'] as num).toDouble(),
      );
}

class Sesion {
  final String id;
  final String username;
  final String categoria;
  final DateTime fecha;
  final int segundosPorPregunta;
  final ModoRespuesta modo;
  final List<RespuestaSesion> respuestas;

  const Sesion({
    required this.id,
    required this.username,
    required this.categoria,
    required this.fecha,
    required this.segundosPorPregunta,
    required this.modo,
    required this.respuestas,
  });

  /// Promedio de los puntajes de cada respuesta (0.0 a 1.0).
  double get puntaje {
    if (respuestas.isEmpty) return 0;
    final suma = respuestas.fold<double>(0, (a, r) => a + r.puntaje);
    return suma / respuestas.length;
  }

  int get porcentaje => (puntaje * 100).round();

  String get fechaCorta {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year} '
        '${dos(fecha.hour)}:${dos(fecha.minute)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'categoria': categoria,
        'fecha': fecha.toIso8601String(),
        'segundosPorPregunta': segundosPorPregunta,
        'modo': modo.name,
        'respuestas': respuestas.map((r) => r.toJson()).toList(),
      };

  factory Sesion.fromJson(Map<String, dynamic> json) => Sesion(
        id: json['id'] as String,
        username: json['username'] as String,
        categoria: json['categoria'] as String,
        fecha: DateTime.parse(json['fecha'] as String),
        segundosPorPregunta: json['segundosPorPregunta'] as int,
        modo: ModoRespuesta.values.byName(json['modo'] as String),
        respuestas: (json['respuestas'] as List<dynamic>)
            .map((e) => RespuestaSesion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

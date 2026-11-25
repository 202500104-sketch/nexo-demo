class Pregunta {
  final String texto;
  final List<String> palabrasClave;

  const Pregunta({required this.texto, required this.palabrasClave});

  // JSON -> objeto
  factory Pregunta.fromJson(Map<String, dynamic> json) => Pregunta(
        texto: json['pregunta'] as String,
        palabrasClave: (json['palabras'] as List<dynamic>).cast<String>(),
      );

  /// Puntaje de 0.0 a 1.0: la fracción de palabras clave que aparecen en la
  /// respuesta. Es una heurística sencilla, no una evaluación con IA.
  double evaluar(String respuesta) {
    if (palabrasClave.isEmpty || respuesta.trim().isEmpty) return 0;
    final normalizada = _normalizar(respuesta);
    final aciertos = palabrasClave
        .where((p) => normalizada.contains(_normalizar(p)))
        .length;
    return aciertos / palabrasClave.length;
  }

  // Minúsculas y sin acentos, para comparar "protocolo" con "Protocolo", etc.
  static String _normalizar(String s) {
    const con = 'áéíóúüñ';
    const sin = 'aeiouun';
    var r = s.toLowerCase();
    for (var i = 0; i < con.length; i++) {
      r = r.replaceAll(con[i], sin[i]);
    }
    return r;
  }
}

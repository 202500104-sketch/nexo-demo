import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'pregunta.dart';

/// Lee assets/data/preguntas.json (categoría -> lista de preguntas).
class BancoPreguntas {
  static Map<String, List<Pregunta>>? _cache;

  static Future<Map<String, List<Pregunta>>> _cargar() async {
    if (_cache != null) return _cache!;

    final texto = await rootBundle.loadString('assets/data/preguntas.json');
    final mapa = jsonDecode(texto) as Map<String, dynamic>;

    _cache = mapa.map(
      (categoria, lista) => MapEntry(
        categoria,
        (lista as List<dynamic>)
            .map((e) => Pregunta.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    return _cache!;
  }

  static Future<List<String>> categorias() async {
    return (await _cargar()).keys.toList();
  }

  /// Elige [cantidad] preguntas al azar de la categoría.
  static Future<List<Pregunta>> elegir(String categoria, int cantidad) async {
    final todas = List<Pregunta>.of((await _cargar())[categoria] ?? const []);
    todas.shuffle();
    return todas.take(cantidad).toList();
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'sesion.dart';

/// Guarda las sesiones en sesiones.json, igual que UserRepository con users.json.
class SesionRepository {
  Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/sesiones.json');
    if (!await f.exists()) await f.writeAsString('[]');
    return f;
  }

  Future<List<Sesion>> _leer() async {
    final f = await _archivo();
    final lista = jsonDecode(await f.readAsString()) as List<dynamic>;
    return lista.map((e) => Sesion.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _guardar(List<Sesion> sesiones) async {
    final f = await _archivo();
    await f.writeAsString(jsonEncode(sesiones.map((s) => s.toJson()).toList()));
  }

  // CREATE
  Future<void> crear(Sesion sesion) async {
    final todas = await _leer();
    todas.add(sesion);
    await _guardar(todas);
  }

  // READ: sesiones de un usuario, de la más reciente a la más antigua
  Future<List<Sesion>> obtenerDeUsuario(String username) async {
    final mias = (await _leer()).where((s) => s.username == username).toList();
    mias.sort((a, b) => b.fecha.compareTo(a.fecha));
    return mias;
  }

  // DELETE
  Future<void> eliminar(String id) async {
    final todas = await _leer();
    todas.removeWhere((s) => s.id == id);
    await _guardar(todas);
  }
}

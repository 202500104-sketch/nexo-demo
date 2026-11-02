import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'user.dart';

class UserRepository {
  Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/users.json');
    if (!await f.exists()) await f.writeAsString('[]');
    return f;
  }

  Future<List<User>> _leer() async {
    final f = await _archivo();
    final lista = jsonDecode(await f.readAsString()) as List<dynamic>;
    return lista.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _guardar(List<User> users) async {
    final f = await _archivo();
    await f.writeAsString(jsonEncode(users.map((e) => e.toJson()).toList()));
  }

  // AQUI EMPIEZA EL CRUD
  //CREATE
  Future<void> crear(User user) async {
    final users = await _leer();
    if (users.any((u) => u.username == user.username)) {
      throw Exception('El usuario ya existe');
    }
    users.add(user);
    await _guardar(users);
  }

  //READ A TODOS
  Future<List<User>> obtenerTodos() => _leer();

  //READ A UNO
  Future<User?> obtenerPorUsername(String username) async {
    final users = await _leer();
    for (final u in users) {
      if (u.username == username) return u;
    }
    return null;
  }

  //UPDATE
  Future<bool> actualizar(User user) async {
    final users = await _leer();
    final i = users.indexWhere((u) => u.username == user.username);
    if (i == -1) return false;
    users[i] = user;
    await _guardar(users);
    return true;
  }

  //DELETE
  Future<bool> eliminar(String username) async {
    if (username == 'admin') {
      throw Exception('No se puede eliminar el usuario admin');
    }
    final users = await _leer();
    final antes = users.length;
    users.removeWhere((u) => u.username == username);
    if (users.length == antes) return false;
    await _guardar(users);
    return true;
  }
}
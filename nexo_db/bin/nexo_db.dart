import 'package:nexo_db/nexo_db.dart' as nexo_db;
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

const String createUsuariosTable = '''
CREATE TABLE IF NOT EXISTS usuarios (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  usuario TEXT NOT NULL UNIQUE,
  contrasena TEXT NOT NULL,
  salt TEXT NOT NULL,
  rango TEXT NOT NULL DEFAULT 'usuario'
    CHECK (rango IN ('usuario', 'admin'))
);
''';

void main(List<String> arguments) {
  print('Hello world: ${nexo_db.calculate()}!');
  print(createUsuariosTable);
}


String generarSalt() {
  final r = Random.secure();
  return base64Url.encode(List.generate(16, (_) => r.nextInt(256)));
}

String hashear(String contrasena, String salt) =>
    sha256.convert(utf8.encode(salt + contrasena)).toString();

class UsuarioDao {
  final Database db;
  UsuarioDao(this.db);

  void registrar(String usuario, String contrasena, {String rango = 'usuario'}) {
    final salt = generarSalt();
    db.execute(
      'INSERT INTO usuarios (usuario, contrasena, salt, rango) VALUES (?, ?, ?, ?)',
      [usuario, hashear(contrasena, salt), salt, rango],
    );
  }

  String? login(String usuario, String contrasena) {
    final res = db.select('SELECT * FROM usuarios WHERE usuario = ?', [usuario]);
    if (res.isEmpty) return null;

    final u = res.first;
    final hash = hashear(contrasena, u['salt']);
    return hash == u['contrasena'] ? u['rango'] as String : null;
  }

  bool esAdmin(String usuario) {
    final res = db.select(
      'SELECT 1 FROM usuarios WHERE usuario = ? AND rango = ?',
      [usuario, 'admin'],
    );
    return res.isNotEmpty;
  }
}



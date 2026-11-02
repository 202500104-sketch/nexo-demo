import 'package:bcrypt/bcrypt.dart';
import 'package:sqflite/sqflite.dart';

const String createUsuariosTable = '''
CREATE TABLE IF NOT EXISTS usuarios (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  usuario TEXT NOT NULL UNIQUE,
  contrasena TEXT NOT NULL,
  rango TEXT NOT NULL DEFAULT 'usuario'
    CHECK (rango IN ('usuario', 'admin'))
);
''';

class UsuarioDao {
  final Database db;
  UsuarioDao(this.db);

  Future<void> registrar(String usuario, String password,
      {String rango = 'usuario'}) async {
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    await db.insert('usuarios', {
      'usuario': usuario,
      'contrasena': hash,
      'rango': rango,
    });
  }

  Future<String?> login(String usuario, String password) async {
    final res = await db.query('usuarios',
        where: 'usuario = ?', whereArgs: [usuario]);
    if (res.isEmpty) return null;

    final u = res.first;
    final ok = BCrypt.checkpw(password, u['contrasena'] as String);
    return ok ? u['rango'] as String : null;
  }

  Future<bool> esAdmin(String usuario) async {
    final res = await db.query('usuarios',
        where: 'usuario = ? AND rango = ?', whereArgs: [usuario, 'admin']);
    return res.isNotEmpty;
  }
}
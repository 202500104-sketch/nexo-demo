import 'package:material_ui/material_ui.dart';
import 'package:bcrypt/bcrypt.dart';
import 'model/user.dart';
import 'model/user_repository.dart';

class UsersPage extends StatefulWidget {
  final UserRepository repo;
  const UsersPage({super.key, required this.repo});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late Future<List<User>> _users;

  @override
  void initState() {
    super.initState();
    _users = widget.repo.obtenerTodos();
  }

  void _recargar() {
  setState(() {
    _users = widget.repo.obtenerTodos();
  });
}

  void _mostrarError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  // DELETE
  Future<void> _eliminar(String username) async {
    try {
      await widget.repo.eliminar(username);
      _recargar();
    } catch (e) {
      _mostrarError(e);
    }
  }

  // UPDATE
  Future<void> _cambiarRango(User u) async {
    final nuevo = u.rango == 'admin' ? 'usuario' : 'admin';
    try {
      await widget.repo.actualizar(User(
        username: u.username,
        passwordHash: u.passwordHash,
        rango: nuevo,
      ));
      _recargar();
    } catch (e) {
      _mostrarError(e);
    }
  }

  // CREATE
  Future<void> _dialogoCrear() async {
    final usuarioCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final guardar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nuevo usuario'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usuarioCtrl,
              decoration: const InputDecoration(labelText: 'Usuario'),
            ),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (guardar != true) return;
    final nombre = usuarioCtrl.text.trim();
    if (nombre.isEmpty || passCtrl.text.isEmpty) return;

    try {
      await widget.repo.crear(User(
        username: nombre,
        passwordHash: BCrypt.hashpw(passCtrl.text, BCrypt.gensalt()),
      ));
      _recargar();
    } catch (e) {
      _mostrarError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      floatingActionButton: FloatingActionButton(
        onPressed: _dialogoCrear,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<User>>(
        future: _users,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snap.data!;
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (_, i) => ListTile(
              title: Text(users[i].username),
              subtitle: Text(users[i].rango),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.swap_horiz),
                    tooltip: 'Cambiar rango',
                    onPressed: () => _cambiarRango(users[i]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: 'Eliminar',
                    onPressed: () => _eliminar(users[i].username),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
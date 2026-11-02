import 'package:flutter/material.dart';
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
    setState(() => _users = widget.repo.obtenerTodos());
  }

  Future<void> _eliminar(String username) async {
  try {
    await widget.repo.eliminar(username);
    _recargar();
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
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
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _eliminar(users[i].username),
              ),
            ),
          );
        },
      ),
    );
  }
}
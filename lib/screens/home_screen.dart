import 'package:material_ui/material_ui.dart';
import 'package:nexo_application/model/sesion.dart';
import 'package:nexo_application/model/sesion_repository.dart';
import 'package:nexo_application/screens/resumen_screen.dart';
import 'package:nexo_application/screens/select_categoria_screen.dart';
import 'package:nexo_application/ui/tema_pantallas.dart';
import 'package:nexo_application/model/user_repository.dart';
import 'package:nexo_application/users_page.dart';


class HomeScreen extends StatefulWidget {
  final String username;
  final bool esAdmin;
  final UserRepository usuarios; 
  final void Function(BuildContext context) onCerrarSesion;

  const HomeScreen({
    super.key,
    required this.username,
    required this.esAdmin,
    required this.usuarios,
    required this.onCerrarSesion,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SesionRepository _repo = SesionRepository();
  List<Sesion>? _lista; // null = cargando

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final lista = await _repo.obtenerDeUsuario(widget.username);
    if (!mounted) return;
    setState(() {
      _lista = lista;
    });
  }

  Future<void> _nuevaEntrevista() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectCategoriaScreen(username: widget.username),
      ),
    );
    // al volver (después de guardar una sesión) se recarga la lista
    if (!mounted) return;
    _cargar();
  }

  void _abrir(Sesion s) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResumenScreen(sesion: s, guardar: false),
      ),
    );
  }

  void _eliminar(Sesion s) {
    // se quita de la lista local de inmediato (lo exige Dismissible)
    setState(() {
      _lista = _lista?.where((x) => x.id != s.id).toList();
    });
    _repo.eliminar(s.id);
  }

  Widget _contenido() {
    final lista = _lista;

    if (lista == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (lista.isEmpty) {
      return const Center(
        child: Text(
          'Aún no tienes sesiones.\nPulsa «Nueva Entrevista» para empezar.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96), // espacio para el botón
      itemCount: lista.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final s = lista[i];
        return Dismissible(
          key: ValueKey(s.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red.shade400,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => _eliminar(s),
          child: ColoredBox(
            color: Colors.white,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.categoria, style: const TextStyle(fontSize: 14)),
              subtitle: Text(
                '${s.fechaCorta} · ${s.porcentaje}%',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              trailing: const Icon(Icons.arrow_right),
              onTap: () => _abrir(s),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PantallaTema(
      child: Scaffold(
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _nuevaEntrevista,
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          label: const Text('Nueva Entrevista'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tus sesiones',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Status de tus entrevistas previas',
                            style: TextStyle(fontSize: 14, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    if (widget.esAdmin)
                      IconButton(
                        icon: const Icon(Icons.people_outline),
                        tooltip: 'Gestionar usuarios',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UsersPage(repo: widget.usuarios),
                          ),
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Icons.logout),
                      tooltip: 'Cerrar sesión',
                      onPressed: () => widget.onCerrarSesion(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(child: _contenido()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

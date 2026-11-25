import 'package:material_ui/material_ui.dart';
import 'package:nexo_application/model/banco_preguntas.dart';
import 'package:nexo_application/model/sesion.dart';
import 'package:nexo_application/screens/pregunta_screen.dart';
import 'package:nexo_application/ui/campo_seleccion.dart';
import 'package:nexo_application/ui/tema_pantallas.dart';

/// "Configurar sección": cuántas preguntas, cuánto tiempo y cómo responder.
class ConfigSeccionScreen extends StatefulWidget {
  final String username;
  final String categoria;

  const ConfigSeccionScreen({
    super.key,
    required this.username,
    required this.categoria,
  });

  @override
  State<ConfigSeccionScreen> createState() => _ConfigSeccionScreenState();
}

class _ConfigSeccionScreenState extends State<ConfigSeccionScreen> {
  static const List<int> _cantidades = [3, 5];
  static const List<int> _tiempos = [30, 60, 90, 120]; // segundos

  int _cantidad = 3;
  int _segundos = 60;
  ModoRespuesta _modo = ModoRespuesta.texto;
  bool _cargando = false;

  String _etiquetaTiempo(int s) {
    if (s < 60) return '$s segundos';
    final min = s ~/ 60;
    final resto = s % 60;
    if (resto == 0) return '$min minuto${min == 1 ? '' : 's'}';
    return '$min min $resto s';
  }

  String _etiquetaModo(ModoRespuesta m) =>
      m == ModoRespuesta.texto ? 'Texto (teclado)' : 'Voz (micrófono)';

  Future<void> _continuar() async {
    setState(() {
      _cargando = true;
    });

    final preguntas = await BancoPreguntas.elegir(widget.categoria, _cantidad);

    if (!mounted) return;
    setState(() {
      _cargando = false;
    });

    if (preguntas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Esa categoría no tiene preguntas')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreguntaScreen(
          config: ConfigEntrevista(
            username: widget.username,
            categoria: widget.categoria,
            cantidad: preguntas.length,
            segundos: _segundos,
            modo: _modo,
          ),
          preguntas: preguntas,
        ),
      ),
    );
  }

  Widget _etiqueta(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(texto, style: const TextStyle(fontSize: 14)),
      );

  @override
  Widget build(BuildContext context) {
    return PantallaTema(
      oscuro: true,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                const Text(
                  'Configurar sección',
                  style: TextStyle(
                    fontFamily: 'RobotoSlab',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.categoria,
                  style: const TextStyle(fontSize: 13, color: Colors.white60),
                ),
                const SizedBox(height: 32),
                _etiqueta('¿Cuántas preguntas?'),
                CampoSeleccion<int>(
                  value: _cantidad,
                  opciones: _cantidades,
                  etiqueta: (n) => '$n preguntas',
                  onChanged: (n) {
                    setState(() {
                      _cantidad = n;
                    });
                  },
                ),
                const SizedBox(height: 24),
                _etiqueta('¿Cuánto tiempo por pregunta?'),
                CampoSeleccion<int>(
                  value: _segundos,
                  opciones: _tiempos,
                  etiqueta: _etiquetaTiempo,
                  onChanged: (s) {
                    setState(() {
                      _segundos = s;
                    });
                  },
                ),
                const SizedBox(height: 24),
                _etiqueta('Modo de respuesta'),
                CampoSeleccion<ModoRespuesta>(
                  value: _modo,
                  opciones: ModoRespuesta.values,
                  etiqueta: _etiquetaModo,
                  onChanged: (m) {
                    setState(() {
                      _modo = m;
                    });
                  },
                ),
                const Spacer(),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(foregroundColor: Colors.white70),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Atrás'),
                    ),
                    const Spacer(),
                    FilledButton(
                      style: estiloBotonOscuro,
                      onPressed: _cargando ? null : _continuar,
                      child: _cargando
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continuar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

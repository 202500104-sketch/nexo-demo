import 'package:material_ui/material_ui.dart';
import 'package:nexo_application/model/sesion.dart';
import 'package:nexo_application/model/sesion_repository.dart';
import 'package:nexo_application/ui/tema_pantallas.dart';

/// "Resumen": puntaje total y una tarjeta desplegable por pregunta.
/// [guardar] = true cuando viene de terminar una entrevista (se guarda al
/// pulsar el botón); false cuando se abre una sesión ya guardada desde Home.
class ResumenScreen extends StatefulWidget {
  final Sesion sesion;
  final bool guardar;

  const ResumenScreen({super.key, required this.sesion, required this.guardar});

  @override
  State<ResumenScreen> createState() => _ResumenScreenState();
}

class _ResumenScreenState extends State<ResumenScreen> {
  bool _guardando = false;

  Future<void> _volver() async {
    if (!widget.guardar) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await SesionRepository().crear(widget.sesion);
      if (!mounted) return;
      // vuelve a Home (la primera ruta), que recarga su lista
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sesion;

    return PantallaTema(
      oscuro: true,
      child: PopScope(
        // al terminar una entrevista solo se sale con el botón verde
        canPop: !widget.guardar,
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Tarjeta de puntaje
                  Card(
                    color: Colors.white,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Puntaje',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${s.porcentaje}%',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: s.puntaje,
                            minHeight: 6,
                            color: kMorado,
                            backgroundColor: kMoradoSuave,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${s.categoria} · ${s.fechaCorta}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Una tarjeta por pregunta
                  Expanded(
                    child: ListView.separated(
                      itemCount: s.respuestas.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) =>
                          _TarjetaRespuesta(numero: i + 1, r: s.respuestas[i]),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: kVerdeFigma,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      onPressed: _guardando ? null : _volver,
                      child: _guardando
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.guardar
                                  ? 'Guardar y volver al inicio'
                                  : 'Volver al inicio',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TarjetaRespuesta extends StatelessWidget {
  final int numero;
  final RespuestaSesion r;

  const _TarjetaRespuesta({required this.numero, required this.r});

  @override
  Widget build(BuildContext context) {
    final respuesta = r.respuesta.isEmpty ? 'Sin respuesta' : r.respuesta;

    return Card(
      color: kTarjetaRosa,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: Colors.black54,
        collapsedIconColor: Colors.black54,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: CircleAvatar(
          backgroundColor: kVerdeAvatar,
          foregroundColor: Colors.black87,
          child: Text('$numero'),
        ),
        title: Text(
          r.pregunta,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          respuesta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        children: [
          const Text(
            'Tu respuesta',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(respuesta, style: const TextStyle(color: Colors.black87)),
          const SizedBox(height: 8),
          Text(
            'Palabras clave acertadas: ${r.porcentaje}%',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

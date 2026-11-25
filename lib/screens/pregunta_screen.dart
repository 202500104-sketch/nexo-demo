import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:nexo_application/model/pregunta.dart';
import 'package:nexo_application/model/sesion.dart';
import 'package:nexo_application/screens/resumen_screen.dart';
import 'package:nexo_application/ui/tema_pantallas.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Pantallas de pregunta (teclado, micrófono y espacio de respuesta).
/// Una sola pantalla recorre todas las preguntas, con su temporizador.
class PreguntaScreen extends StatefulWidget {
  final ConfigEntrevista config;
  final List<Pregunta> preguntas;

  const PreguntaScreen({
    super.key,
    required this.config,
    required this.preguntas,
  });

  @override
  State<PreguntaScreen> createState() => _PreguntaScreenState();
}

class _PreguntaScreenState extends State<PreguntaScreen> {
  final TextEditingController _controller = TextEditingController();
  late final List<String> _respuestas =
      List.filled(widget.preguntas.length, '');
  int _indice = 0;

  // Temporizador de cada pregunta
  Timer? _timer;
  late final int _totalMs = widget.config.segundos * 1000;
  late int _restanteMs = _totalMs;

  // Reconocimiento de voz
  final SpeechToText _stt = SpeechToText();
  bool _sttListo = false;
  bool _escuchando = false;
  String _base = ''; // texto que ya había antes de empezar a dictar

  @override
  void initState() {
    super.initState();
    _iniciarTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_sttListo) _stt.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- tiempo
  void _iniciarTimer({bool reiniciar = true}) {
    _timer?.cancel();
    if (reiniciar) _restanteMs = _totalMs;

    _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_restanteMs <= 100) {
        t.cancel();
        _avisar('Se acabó el tiempo');
        _guardarYContinuar();
        return;
      }
      setState(() {
        _restanteMs -= 100;
      });
    });
  }

  void _avisar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  // ------------------------------------------------------------ navegación
  void _irA(int nuevo) {
    setState(() {
      _indice = nuevo;
      _controller.text = _respuestas[nuevo];
    });
    _iniciarTimer();
  }

  void _guardarYContinuar() {
    _respuestas[_indice] = _controller.text.trim();
    _detenerMic();

    if (_indice < widget.preguntas.length - 1) {
      _irA(_indice + 1);
    } else {
      _terminar();
    }
  }

  void _atras() {
    if (_indice == 0) {
      _timer?.cancel();
      Navigator.pop(context);
      return;
    }
    _respuestas[_indice] = _controller.text.trim();
    _detenerMic();
    _irA(_indice - 1);
  }

  void _terminar() {
    _timer?.cancel();

    final respuestas = <RespuestaSesion>[
      for (var i = 0; i < widget.preguntas.length; i++)
        RespuestaSesion(
          pregunta: widget.preguntas[i].texto,
          respuesta: _respuestas[i],
          puntaje: widget.preguntas[i].evaluar(_respuestas[i]),
        ),
    ];

    final ahora = DateTime.now();
    final sesion = Sesion(
      id: ahora.millisecondsSinceEpoch.toString(),
      username: widget.config.username,
      categoria: widget.config.categoria,
      fecha: ahora,
      segundosPorPregunta: widget.config.segundos,
      modo: widget.config.modo,
      respuestas: respuestas,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResumenScreen(sesion: sesion, guardar: true),
      ),
    );
  }

  Future<void> _confirmarSalir() async {
    _timer?.cancel(); // pausa mientras el diálogo está abierto

    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Salir de la entrevista?'),
        content: const Text('Perderás el progreso de esta sesión.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (salir == true) {
      Navigator.pop(context);
    } else {
      _iniciarTimer(reiniciar: false); // reanuda donde se quedó
    }
  }

  // ------------------------------------------------------------------ voz
  Future<void> _alternarMic() async {
    if (_escuchando) {
      await _stt.stop();
      if (!mounted) return;
      setState(() {
        _escuchando = false;
      });
      return;
    }

    try {
      if (!_sttListo) {
        _sttListo = await _stt.initialize(
          onStatus: (estado) {
            if ((estado == 'done' || estado == 'notListening') && mounted) {
              setState(() {
                _escuchando = false;
              });
            }
          },
          onError: (_) {
            if (mounted) {
              setState(() {
                _escuchando = false;
              });
            }
          },
        );
      }

      if (!_sttListo) {
        _avisar('El reconocimiento de voz no está disponible');
        return;
      }

      final idioma = await _stt.systemLocale(); // idioma del dispositivo
      if (!mounted) return;

      _base = _controller.text.trim();
      setState(() {
        _escuchando = true;
      });

      await _stt.listen(
        listenOptions: SpeechListenOptions(localeId: idioma?.localeId),
        onResult: (r) {
          if (!mounted) return;
          setState(() {
            _controller.text = _base.isEmpty
                ? r.recognizedWords
                : '$_base ${r.recognizedWords}';
          });
        },
      );
    } catch (_) {
      _avisar('No se pudo usar el micrófono en este dispositivo');
      if (!mounted) return;
      setState(() {
        _escuchando = false;
      });
    }
  }

  void _detenerMic() {
    if (_escuchando) {
      _stt.stop();
      _escuchando = false;
    }
  }

  void _borrar() {
    _detenerMic();
    setState(() {
      _controller.clear();
      _base = '';
    });
  }

  // ------------------------------------------------------------------- UI
  OutlineInputBorder _borde() => OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Colors.black87, width: 1.5),
      );

  @override
  Widget build(BuildContext context) {
    final total = widget.preguntas.length;
    final pregunta = widget.preguntas[_indice];
    final esVoz = widget.config.modo == ModoRespuesta.voz;
    final esUltima = _indice == total - 1;
    final segundos = (_restanteMs / 1000).ceil();

    return PantallaTema(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmarSalir();
        },
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _BarraProgreso(total: total, actual: _indice),
                          const SizedBox(height: 8),
                          Text(
                            'Pregunta ${_indice + 1} de $total',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Recuadro gris con la pregunta
                          Container(
                            constraints: const BoxConstraints(minHeight: 100),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: kGrisCaja,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: Text(
                                pregunta.texto,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Reloj + barra de tiempo
                          Row(
                            children: [
                              const Icon(Icons.timer_outlined, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: _totalMs == 0
                                      ? 0
                                      : _restanteMs / _totalMs,
                                  minHeight: 4,
                                  color: segundos <= 10 ? Colors.red : kMorado,
                                  backgroundColor: kMoradoSuave,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('${segundos}s'),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Espacio de respuesta (teclado o dictado)
                          TextField(
                            controller: _controller,
                            minLines: 5,
                            maxLines: null,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: esVoz
                                  ? 'Pulsa el micrófono y responde en voz alta…'
                                  : 'Escribe tu respuesta…',
                              border: _borde(),
                              enabledBorder: _borde(),
                              focusedBorder: _borde(),
                            ),
                          ),

                          if (esVoz) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.tonal(
                                onPressed: _borrar,
                                child: const Text('Borrar'),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Center(
                              child: IconButton.filled(
                                onPressed: _alternarMic,
                                tooltip: _escuchando ? 'Detener' : 'Hablar',
                                iconSize: 40,
                                style: IconButton.styleFrom(
                                  backgroundColor: kVerdeFigma,
                                  foregroundColor: Colors.white,
                                  fixedSize: const Size(84, 84),
                                ),
                                icon: Icon(_escuchando ? Icons.stop : Icons.mic),
                              ),
                            ),
                            if (_escuchando)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Center(child: Text('Escuchando…')),
                              ),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Atrás / Guardar y continuar
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: _atras,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black87,
                        ),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Atrás'),
                      ),
                      const Spacer(),
                      FilledButton(
                        style: estiloBotonOscuro,
                        onPressed: _guardarYContinuar,
                        child: Text(
                          esUltima ? 'Guardar y terminar' : 'Guardar y continuar',
                        ),
                      ),
                    ],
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

/// Barra segmentada: verde = hecha, morado = actual, lila = pendiente.
class _BarraProgreso extends StatelessWidget {
  final int total;
  final int actual;

  const _BarraProgreso({required this.total, required this.actual});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i < actual
                    ? kVerdeSegmento
                    : i == actual
                        ? kMorado
                        : kMoradoSuave,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nexo_application/model/banco_preguntas.dart';
import 'package:nexo_application/screens/config_seccion_screen.dart';
import 'package:nexo_application/ui/campo_seleccion.dart';
import 'package:nexo_application/ui/tema_pantallas.dart';

/// "Select categoría": un título, una lista desplegable y "Continuar".
class SelectCategoriaScreen extends StatefulWidget {
  final String username;

  const SelectCategoriaScreen({super.key, required this.username});

  @override
  State<SelectCategoriaScreen> createState() => _SelectCategoriaScreenState();
}

class _SelectCategoriaScreenState extends State<SelectCategoriaScreen> {
  List<String>? _categorias;
  String? _categoria;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final categorias = await BancoPreguntas.categorias();
      if (!mounted) return;
      setState(() {
        _categorias = categorias;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar el banco de preguntas';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categorias = _categorias;

    return PantallaTema(
      oscuro: true,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Selecciona una categoría',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'RobotoSlab',
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (_error != null)
                          Text(_error!)
                        else if (categorias == null)
                          const CircularProgressIndicator()
                        else
                          CampoSeleccion<String>(
                            value: _categoria,
                            hint: 'Elige una categoría',
                            opciones: categorias,
                            etiqueta: (c) => c,
                            onChanged: (c) {
                              setState(() {
                                _categoria = c;
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    style: estiloBotonOscuro,
                    onPressed: _categoria == null
                        ? null
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ConfigSeccionScreen(
                                  username: widget.username,
                                  categoria: _categoria!,
                                ),
                              ),
                            ),
                    child: const Text('Continuar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

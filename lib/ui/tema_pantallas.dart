import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Paleta tomada de las capturas de Figma
// ---------------------------------------------------------------------------
const Color kVerdeFigma = Color(0xFF4AA524); // splash, micrófono, botón final
const Color kVerdeSegmento = Color(0xFF6DBE74); // segmento de progreso completado
const Color kVerdeAvatar = Color(0xFFCDEFC6); // avatar de las tarjetas de resumen
const Color kMorado = Color(0xFF6750A4); // segmento actual / barras
const Color kMoradoSuave = Color(0xFFE6DEFF); // segmento pendiente / fondo de barras
const Color kFondoOscuro = Color(0xFF2F2F2F); // categoría, configuración, resumen
const Color kTarjetaRosa = Color(0xFFFFF7FF); // tarjetas de respuestas
const Color kGrisCaja = Color(0xFFB0B0B0); // recuadro de la pregunta

// Tema claro (Home y preguntas) y oscuro (categoría, configuración, resumen).
// Son independientes del tema global de MyApp, que se queda para el login.
final ThemeData temaClaro = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kVerdeFigma,
    brightness: Brightness.light,
  ),
);

final ThemeData temaOscuro = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: kFondoOscuro,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kVerdeFigma,
    brightness: Brightness.dark,
  ),
);

// Botón negro con esquinas poco redondeadas, como en las capturas
final ButtonStyle estiloBotonOscuro = FilledButton.styleFrom(
  backgroundColor: Colors.black,
  foregroundColor: Colors.white,
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
);

/// Envuelve una pantalla con el tema claro u oscuro de las capturas.
class PantallaTema extends StatelessWidget {
  final bool oscuro;
  final Widget child;

  const PantallaTema({super.key, required this.child, this.oscuro = false});

  @override
  Widget build(BuildContext context) {
    return Theme(data: oscuro ? temaOscuro : temaClaro, child: child);
  }
}

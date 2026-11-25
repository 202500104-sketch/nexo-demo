import 'package:material_ui/material_ui.dart';

/// Lista desplegable blanca con esquinas redondeadas, como en Figma.
class CampoSeleccion<T> extends StatelessWidget {
  final T? value;
  final String? hint;
  final List<T> opciones;
  final String Function(T) etiqueta;
  final ValueChanged<T> onChanged;

  const CampoSeleccion({
    super.key,
    required this.value,
    required this.opciones,
    required this.etiqueta,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          hint: hint == null
              ? null
              : Text(hint!, style: const TextStyle(color: Colors.black54)),
          dropdownColor: Colors.white,
          iconEnabledColor: Colors.black87,
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          items: [
            for (final o in opciones)
              DropdownMenuItem<T>(value: o, child: Text(etiqueta(o))),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class ContadorGiratorio extends StatefulWidget {
  const ContadorGiratorio({super.key});

  @override
  State<ContadorGiratorio> createState() => _ContadorGiratorioState();
}

class _ContadorGiratorioState extends State<ContadorGiratorio> {
  int _contador = 0;

  void _sumar() {
    setState(() {
      _contador++;
    });
  }

  void _restar() {
    setState(() {
      _contador--;
    });
  }

  void _reiniciar() {
    setState(() {
      _contador = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedRotation(
          turns: _contador / 8,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          child: Image.asset(
            'assets/img/cagada.gif',
            width: 150,
            height: 150,
            errorBuilder: (context, error, stack) =>
                Icon(Icons.image_not_supported_outlined, size: 150, color: color),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Giros: $_contador',
          style: TextStyle(color: color, fontSize: 24),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.rotate_left, color: color),
              tooltip: 'pa la izquierda',
              onPressed: _restar,
            ),
            IconButton(
              icon: Icon(Icons.refresh, color: color),
              tooltip: 'Reiniciar',
              onPressed: _reiniciar,
            ),
            IconButton(
              icon: Icon(Icons.rotate_right, color: color),
              tooltip: 'pa la derecha',
              onPressed: _sumar,
            ),
          ],
        ),
      ],
    );
  }
}
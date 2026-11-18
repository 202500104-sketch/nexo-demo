import 'package:flutter/material.dart';

class FiguraGiratoria extends StatefulWidget {
  const FiguraGiratoria({super.key});

  @override
  State<FiguraGiratoria> createState() => _FiguraGiratoriaState();
}

class _FiguraGiratoriaState extends State<FiguraGiratoria> {
  double _vueltas = 0;
  int _eventos = 0; 


  void _girar(double vueltas) {
    setState(() {
      _vueltas += vueltas;
      _eventos++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _girar(1 / 8), 
          onDoubleTap: () => _girar(-1 / 4), 
          onLongPress: () => _girar(1), 
          onHorizontalDragUpdate: (d) => _girar(d.delta.dx / 400), 
          child: AnimatedRotation(
            turns: _vueltas,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: SizedBox(
              width: 180,
              height: 100,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  
                  ClipOval(
                    child: Container(width: 180, height: 100, color: color),
                  ),
                  
                  Positioned(
                    right: 20,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Eventos: $_eventos',
          style: TextStyle(color: color, fontSize: 20),
        ),
      ],
    );
  }
}
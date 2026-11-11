import 'package:flutter/material.dart';

class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Container(
      color: Colors.black,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Atrás
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: color),
                tooltip: 'Atrás',
                onPressed: () => Navigator.maybePop(context),
              ),
              // Inicio
              IconButton(
                icon: Icon(Icons.circle_outlined, color: color),
                tooltip: 'Inicio',
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
              ),
              IconButton(
                icon: Icon(Icons.crop_square, color: color),
                tooltip: 'Ventanas',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
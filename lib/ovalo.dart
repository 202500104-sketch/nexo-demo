import 'package:flutter/material.dart';

class Ovalo extends StatelessWidget {
  const Ovalo({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: 180,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(child: Container(width: 180, height: 100, color: color)),
          
          // punto de referencia :o)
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
    );
  }
}
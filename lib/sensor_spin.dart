import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'ovalo.dart';

class SensorSpin extends StatefulWidget {
  const SensorSpin({super.key});

  @override
  State<SensorSpin> createState() => _SensorSpinState();
}

class _SensorSpinState extends State<SensorSpin> {
  double _angulo = 0;
  DateTime? _ultimo;
  String? _aviso;
  StreamSubscription<GyroscopeEvent>? _sub;

  @override
  void initState() {
    super.initState();
    try {
      _sub = gyroscopeEventStream(
        samplingPeriod: const Duration(milliseconds: 30),
      ).listen(
        (e) {
          // velocidad angular (rad/s) x tiempo real transcurrido
          final ahora = DateTime.now();
          final dt = _ultimo == null
              ? 0.0
              : ahora.difference(_ultimo!).inMicroseconds / 1e6;
          _ultimo = ahora;

          setState(() {
            _angulo += e.z * dt; // eje Z: rotación plana
          });
        },
        onError: (_) {
          if (!mounted) return;
          setState(() => _aviso = 'No hay giroscopio disponible');
        },
        cancelOnError: true,
      );
    } catch (_) {
      _aviso = 'No hay giroscopio disponible';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SensorSpin')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // arrastrar sirve para probar en Windows, sin giroscopio
            GestureDetector(
              onHorizontalDragUpdate: (d) {
                setState(() {
                  _angulo += d.delta.dx / 100;
                });
              },
              child: Transform.rotate(angle: _angulo, child: const Ovalo()),
            ),
            if (_aviso != null) ...[
              const SizedBox(height: 16),
              Text(_aviso!),
            ],
          ],
        ),
      ),
    );
  }
}
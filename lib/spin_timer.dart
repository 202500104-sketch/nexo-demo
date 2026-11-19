import 'dart:async';
import 'package:flutter/material.dart';
import 'ovalo.dart';

class SpinTimer extends StatefulWidget {
  const SpinTimer({super.key});

  @override
  State<SpinTimer> createState() => _SpinTimerState();
}

class _SpinTimerState extends State<SpinTimer> {
  double _angulo = 0; // radianes
  int _ticks = 0;
  bool _activo = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  void _iniciar() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() {
        _angulo += 0.1; // cada tick gira 0.1 rad
        _ticks++;
      });
    });
    _activo = true;
  }

  void _alternar() {
    if (_activo) {
      _timer?.cancel();
      setState(() => _activo = false);
    } else {
      setState(() => _iniciar());
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); // como un break..... evita seguir corriendo al salir de la pantalla
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spin + Timer')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(angle: _angulo, child: const Ovalo()),
            const SizedBox(height: 24),
            Text('Ticks: $_ticks'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _alternar,
              child: Text(_activo ? 'Detener' : 'Iniciar'),
            ),
          ],
        ),
      ),
    );
  }
}
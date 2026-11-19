import 'package:flutter/material.dart';
import 'ovalo.dart';
import 'spin_timer_service.dart';

class SpinTimer extends StatefulWidget {
  const SpinTimer({super.key});

  @override
  State<SpinTimer> createState() => _SpinTimerState();
}

class _SpinTimerState extends State<SpinTimer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => spinTimer.iniciar());
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spin + Timer')),
      body: Center(
        child: ListenableBuilder(
          listenable: spinTimer,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(angle: spinTimer.angulo, child: const Ovalo()),
              const SizedBox(height: 24),
              Text('Ticks: ${spinTimer.ticks}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed:
                    spinTimer.activo ? spinTimer.detener : spinTimer.iniciar,
                child: Text(spinTimer.activo ? 'Detener' : 'Iniciar'),
              ),
              TextButton(
                onPressed: spinTimer.reiniciar,
                child: const Text('Reiniciar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
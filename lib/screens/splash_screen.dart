import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:nexo_application/ui/tema_pantallas.dart';

/// "Pantalla de carga": fondo verde con el logo; después pasa a [siguiente].
class SplashScreen extends StatefulWidget {
  final WidgetBuilder siguiente;
  final Duration duracion;

  const SplashScreen({
    super.key,
    required this.siguiente,
    this.duracion = const Duration(seconds: 2),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duracion, () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: widget.siguiente),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kVerdeFigma,
      body: Center(
        child: Image.asset(
          'assets/img/NexoLogo.png',
          height: 160,
          errorBuilder: (context, error, stack) => const Text(
            'N',
            style: TextStyle(
              color: Colors.white,
              fontSize: 140,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

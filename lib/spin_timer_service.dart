import 'dart:async';
import 'package:flutter/foundation.dart';

class SpinTimerService extends ChangeNotifier {
  double _angulo = 0; // radianes
  int _ticks = 0;
  Timer? _timer;

  double get angulo => _angulo;
  int get ticks => _ticks;
  bool get activo => _timer?.isActive ?? false;

  void iniciar() {
    if (activo) return;
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      _angulo += 0.1;
      _ticks++;
      notifyListeners();
    });
    notifyListeners();
  }

  void detener() {
    _timer?.cancel();
    notifyListeners();
  }

  void reiniciar() {
    _angulo = 0;
    _ticks = 0;
    notifyListeners();
  }
}

final spinTimer = SpinTimerService();
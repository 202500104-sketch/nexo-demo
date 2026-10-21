import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:async';
import 'package:flutter/cupertino.dart';



Future<String> loadAsset() async {
  return await rootBundle.loadString('assets/config.json');
}

void main() {
  runApp(const MyApp());
}

class SwitchDemo extends StatefulWidget {
  const SwitchDemo({super.key});

  @override
  State<SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<SwitchDemo> {
  bool _useCupertino = false; // false = Material (predeterminado)

  @override
  Widget build(BuildContext context) {
    return _useCupertino
        ? CupertinoSwitch(
            value: _useCupertino,
            onChanged: (bool value) {
              setState(() {
                _useCupertino = value;
              });
            },
          )
        : Switch(
            value: _useCupertino,
            onChanged: (bool value) {
              setState(() {
                _useCupertino = value;
              });
            },
          );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexo Demo',
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 0, 0, 0),   // fondo
            foregroundColor:Color.fromARGB(255, 20, 183, 36)
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Color.fromARGB(255, 20, 183, 36)
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Color.fromARGB(255, 20, 183, 36),
            side: const BorderSide(color: Color.fromARGB(255, 0, 0, 0)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 0, 0, 0),
            foregroundColor: Color.fromARGB(255, 20, 183, 36)
          ),
      ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color.fromARGB(255, 20, 183, 36))
        ),
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'RobotoSlab',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 20, 183, 36),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();
  String _saludo = '';

  double _offsetX = 0.0;
  double _offsetY = 0.0;

  Timer? _timer;
  bool _autoMover = false;
  bool _haciaDerecha = true;

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _enviar() {
    final nombre = _nameController.text.trim();

    if (nombre.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.black,
            title: const Text('Error'),
            content: const Text('Introduce tu nombre'),
            shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(0), // Radio de las esquinas
            side: const BorderSide(
              color: Color.fromRGBO(4, 212, 21, 1), // Color del borde
              width: 1.0,
            ),
            ),     
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK',
                  style: TextStyle(color: Color.fromRGBO(4, 212, 21, 1)),
              ),
              ),
            ],
          );
        },
      );
      return;
    }

    setState(() {
      _saludo = 'Hola, $nombre :o)';
    });
  }

  

  void _moverImagen() {
    setState(() {
      _offsetX += 50.0;
      _offsetY += 30.0;
    });
  }

  void _toggleAutoMover() {
  if (_autoMover) {
    _timer?.cancel();
    setState(() => _autoMover = false);
    return;
  }

  setState(() => _autoMover = true);

  _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
    if (!mounted) return; 

    setState(() {
      _offsetX += _haciaDerecha ? 40 : -40;

      if (_offsetX >= 120) _haciaDerecha = false;
      if (_offsetX <= -120) _haciaDerecha = true;
    });
  });
}
 
 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SwitchDemo(),
            ), 

            const Padding(
              padding: EdgeInsets.all(42.0),
              child: Text(
                'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.',
                style: TextStyle(
                  color: Color.fromRGBO(4, 212, 21, 1),
                  fontFamily: 'RobotoSlab',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(42.0),
              child: Text(
                'HUBIERAMOS IDO A VER EL CHANFLE......',
                style: TextStyle(
                  color: Color.fromRGBO(4, 212, 21, 1),
                  fontFamily: 'RobotoSlab',
                  fontSize: 37,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(42.0),
              child: Text(
                'HUBIERAMOS IDO A VER EL CHANFLE......',
                style: TextStyle(
                  color: Color.fromRGBO(4, 212, 21, 1),
                  fontFamily: 'RobotoSlab',
                  fontSize: 37,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const Image(
              image: AssetImage('img/jugg.gif'),
              width: 500,
              height: 500,
            ),
            
            Padding(padding: const EdgeInsets.all(42.0),
              child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SecondPage()),
            );
          },
          child: const Text('=========>'),
        ),
            
            ),
            
            Padding(
              padding: const EdgeInsets.all(42.0),
              child: TextField(
                style: const TextStyle(color: Color.fromRGBO(4, 212, 21, 1)),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Escribe tu nombre',
                  labelStyle: TextStyle(color: Color.fromRGBO(4, 212, 21, 1)), // "Escribe tu nombre"
                  floatingLabelStyle:  TextStyle(color: Color.fromRGBO(4, 212, 21, 1)), // cuando la etiqueta sube al borde
                  hintText: 'Nombre',
                  hintStyle: TextStyle(color: Color.fromARGB(255, 0, 70, 17)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color.fromRGBO(4, 212, 21, 1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color:Color.fromRGBO(4, 212, 21, 1), width: 2),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(42.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Color.fromRGBO(4, 212, 21, 1),
                ),
                onPressed: _enviar,
                child: const Text('Submit'),
              ),
            ),
            if (_saludo.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_saludo),
              ),

            const Image(
              image: AssetImage('img/puto.gif'),
              width: 200,
              height: 200,
            ),
          
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _moverImagen,
                child: const Text('Mueve a mi hijo'),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _toggleAutoMover,
                child: Text(_autoMover ? 'ya parale' : 'Camina hijo'),
              ),
            ),

            AnimatedContainer(
              duration: const Duration(milliseconds: 230),
              curve: Curves.linear,
              transform: Matrix4.translationValues(_offsetX, _offsetY, 0),
              child: const Image(
                image: AssetImage('img/jugg.gif'),
                width: 200,
                height: 200,
              ),
            ),

            

            Stack(
              alignment: Alignment.center,
              children: [
                Container(width: 800, height: 150, color: const Color.fromRGBO(4, 212, 21, 8)),
                Container(width: 450, height: 100, color: const Color.fromARGB(255, 0, 0, 0)),
              ],
            ),

          ],
        ),
      ),
    );
  }
}

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: Center(
          child: Column(
            children: [
            ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),

          const Image(
              image: AssetImage('img/jugg.gif'),
              width: 650,
              height: 650,
            ),

          const Image(
              image: AssetImage('img/jugg.gif'),
              width: 650,
              height: 650,
            ),
            ],
          ),
        ),

      );
    }
  }



  


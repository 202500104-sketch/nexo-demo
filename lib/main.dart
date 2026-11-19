import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:nexo_application/users_page.dart';
import 'model/user_repository.dart';
import 'model/user.dart';
import 'register_screen.dart';
import 'spin_timer.dart';
import 'sensor_spin.dart';


const Color kVerde = Color.fromRGBO(56, 136, 62, 1);
const Color kVerdeTema = Color.fromARGB(255, 20, 183, 36);


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repo = UserRepository();
  if (await repo.obtenerPorUsername('admin') == null) {
    await repo.crear(User(
      username: 'admin',
      passwordHash: BCrypt.hashpw('soygay', BCrypt.gensalt()),
      rango: 'admin',
    ));
  }
  debugPrint('Usuarios: ${(await repo.obtenerTodos()).map((u) => u.toJson())}');

  runApp(MyApp(repo: repo));
}

class MyApp extends StatelessWidget {
  final UserRepository repo;
  const MyApp({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
        return MaterialApp(
      title: 'Nexo Demo',
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: kVerdeTema,
          ),
        ),

        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: kVerde),
          floatingLabelStyle: TextStyle(color: kVerde),
          hintStyle: TextStyle(color: Color.fromARGB(255, 0, 70, 17)),
          prefixIconColor: kVerde,
          suffixIconColor: kVerde,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: kVerde),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: kVerde, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: kVerde),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: kVerdeTema),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kVerdeTema,
            side: const BorderSide(color: Colors.black),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: kVerdeTema,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: kVerdeTema),
        ),
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'RobotoSlab',
        colorScheme: ColorScheme.fromSeed(seedColor: kVerdeTema),
      ),
      home: LoginScreen(repo: repo),
    );
  }
}

// ---------------------------------------------------------------------------
// LOGIN
// ---------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  final UserRepository repo;
  const LoginScreen({super.key, required this.repo});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _obscurePassword = true;
  bool _cargando = false;

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _ingresar() async {
    final usuario = _userController.text.trim();
    final password = _passController.text;

    if (usuario.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese usuario y/o contraseña')),
      );
      return;
    }

    setState(() => _cargando = true);

    await Future.delayed(const Duration(milliseconds: 50));

    final user = await widget.repo.obtenerPorUsername(usuario);
    final ok = user != null && BCrypt.checkpw(password, user.passwordHash);

    if (!mounted) return;
    setState(() => _cargando = false);

    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(repo: widget.repo))
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Usuario y/o contraseña incorrectos...")),
      );
    }
  }

    Widget _campo(String etiqueta, Widget campo) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(
        width: 105, // mismo ancho para que los dos campos queden alineados
        child: Text(
          '$etiqueta:',
          style: const TextStyle(
            color: kVerde,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: campo),
    ],
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/img/NexoLogo.png',
                    height: 120,
                    errorBuilder: (context, error, stack) => const Icon(
                      Icons.image_not_supported_outlined,
                      size: 120,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Nexo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),

                  //user
                  _campo(
                    'Usuario',
                    TextField(
                      controller: _userController,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(color: kVerde),
                      decoration: const InputDecoration(
                        hintText: 'Ingrese su usuario',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                //contraseña
                  _campo(
                    'Contraseña',
                    TextField(
                      controller: _passController,
                      obscureText: _obscurePassword,
                      onSubmitted: (_) => _ingresar(),
                      style: const TextStyle(color: kVerde),
                      cursorColor: kVerde,
                      decoration: InputDecoration(
                        hintText: 'Ingresa tu contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(
                                () => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  //Button ingresar
                  ElevatedButton(
                    onPressed: _cargando ? null : _ingresar,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Ingresar'),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _cargando
                        ? null
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RegisterScreen(repo: widget.repo),
                              ),
                            ),
                    child: const Text('¿No tienes cuenta? Regístrate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SWITCH DEMO
// ---------------------------------------------------------------------------
class SwitchDemo extends StatefulWidget {
  const SwitchDemo({super.key});

  @override
  State<SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<SwitchDemo> {
  bool _useCupertino = false; 

  void _cambiar(bool value) => setState(() => _useCupertino = value);

  @override
  Widget build(BuildContext context) {
    return _useCupertino
        ? CupertinoSwitch(value: _useCupertino, onChanged: _cambiar)
        : Switch(value: _useCupertino, onChanged: _cambiar);
  }
}

// ---------------------------------------------------------------------------
// HOME
// ---------------------------------------------------------------------------
class HomePage extends StatefulWidget {
  final UserRepository repo;

  const HomePage({super.key, required this.repo});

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
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(color: kVerde, width: 1.0),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK', style: TextStyle(color: kVerde)),
              ),
            ],
          );
        },
      );
      return;
    }

    setState(() => _saludo = 'Hola, $nombre :o)');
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
      if (!mounted) {
        timer.cancel();
        return;
      }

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
      appBar: AppBar(title: const Text('Nexo V2')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(decoration: BoxDecoration(color: Color.fromARGB(255, 20, 183, 36)),
            child: Text('Nexo',
              style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Perfil'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Configuracion'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('cerrar sesion'),
              onTap: (){
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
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
                  color: kVerde,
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
                  color: kVerde,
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
                  color: kVerde,
                  fontFamily: 'RobotoSlab',
                  fontSize: 37,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const Image(
              image: AssetImage('assets/img/jugg.gif'),
              width: 500,
              height: 500,
            ),

            Padding(
              padding: const EdgeInsets.all(42.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SecondPage()),
                  );
                },
                child: const Text('=========>'),
              ),
            ),

            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => UsersPage(repo: widget.repo)),
              ),
              child: const Text('Gestionar usuarios'),
            ),

            Padding(
              padding: const EdgeInsets.all(42.0),
              child: TextField(
                style: const TextStyle(color: kVerde),
                controller: _nameController,
                onSubmitted: (_) => _enviar(),
                decoration: const InputDecoration(
                  labelText: 'Escribe tu nombre',
                  labelStyle: TextStyle(color: kVerde),
                  floatingLabelStyle: TextStyle(color: kVerde),
                  hintText: 'Nombre',
                  hintStyle: TextStyle(color: Color.fromARGB(255, 0, 70, 17)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: kVerde),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: kVerde, width: 2),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(42.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: kVerde,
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
              image: AssetImage('assets/img/puto.gif'),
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
                image: AssetImage('assets/img/jugg.gif'),
                width: 200,
                height: 200,
              ),
            ),

            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SpinTimer()),
              ),
              child: const Text('Spin + Timer'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SensorSpin()),
              ),
              child: const Text('SensorSpin'),
            ),

            Stack(
              alignment: Alignment.center,
              children: [
                // Opacidad válida: 0.0 - 1.0 (antes era 8)
                Container(width: 800, height: 150, color: kVerde),
                Container(width: 450, height: 100, color: Colors.black),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SEGUNDA PÁGINA
// ---------------------------------------------------------------------------
class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Volver'),
                ),
                const Image(
                  image: AssetImage('assets/img/jugg.gif'),
                  width: 650,
                  height: 650,
                ),
                const Image(
                  image: AssetImage('assets/img/jugg.gif'),
                  width: 650,
                  height: 650,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
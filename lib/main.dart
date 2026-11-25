import 'package:material_ui/material_ui.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:nexo_application/screens/home_screen.dart';
import 'package:nexo_application/screens/splash_screen.dart';
import 'model/user_repository.dart';
import 'model/user.dart';
import 'register_screen.dart';

const Color kVerde = Color.fromRGBO(4, 212, 21, 1);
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
      title: 'Nexo',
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
      // Pantalla de carga -> login (que se conserva) -> Home
      home: SplashScreen(siguiente: (_) => LoginScreen(repo: repo)),
    );
  }
}

// ---------------------------------------------------------------------------
// LOGIN (se conserva tal cual; solo cambia a dónde navega al entrar)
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
      final repo = widget.repo;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            username: user.username,
            esAdmin: user.rango == 'admin',
            usuarios: repo,
            // volver al login limpiando toda la pila de pantallas
            onCerrarSesion: (ctx) => Navigator.pushAndRemoveUntil(
              ctx,
              MaterialPageRoute(builder: (_) => LoginScreen(repo: repo)),
              (route) => false,
            ),
          ),
        ),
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
                                builder: (_) =>
                                    RegisterScreen(repo: widget.repo),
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

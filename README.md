# Nexo (nexo_application)
<html>
  <img src="https://github.com/202500104-sketch/nexo-demo/blob/main/assets/img/NexoLogo.png?raw=true" alt="Logo" width="500" height="500" >
</html>


Nexo es una simulador de entrevistas de trabajo multiplataforma hecho con flutter.
Permite practicar entrevistas por categoría, responder preguntas por texto o voz, y revisar un resumen de la sesión (enfocado en autoevaluación).

## Qué es
Nexo ayuda a prepararse para entrevistas laborales en un entorno sin presión real:

- Eliges una categoría o puesto (Desarrollo, Atención al cliente, etc.) y configuras la sesión.
- La app presenta las preguntas una a una, con indicador de progreso ("Pregunta 3 de 10") y temporizador.
- Respondes por texto o con grabación de voz.
- Al terminar, ves un resumen con tus respuestas, puedes reproducir tus grabaciones y escribir notas o autoevaluarte.
- El historial de sesiones queda guardado para comparar tu progreso.

El puntaje se basa en métricas medibles (completitud, tiempo de respuesta) y en la autoevaluación del usuario.

[![Video demostrativo])](https://www.youtube.com/watch?v=tfjj8R28Ekw)

## Funcionalidades
- Inicio de sesión y registro de usuarios (contraseñas con hash bcrypt)
- Gestión de usuarios (CRUD)
- Flujo de práctica: sesiones, selección de categoría, configuración, preguntas de texto y de voz, resumen
- Banco de preguntas por categoría
- Grabación y reproducción de respuestas
- Historial de sesiones

## Prerequisitos
| Herramienta | Uso |
|---------|-----|
|Flutter SDK | Framework y Dart|
| Git | Clonar repositorios
| Android SDK | Compilar para Android
| Visual Studio con carga de trabajo "Desarrollo para el escritorio con C++" | Compilar para Windows
| Xcode | Compilar para iOS

##  Verifica tu entorno con:

```bash
flutter doctor
```
Instalación
1. Clonar y preparar
```bash
git clone <URL_DEL_REPOSITORIO>
cd nexo_application
flutter pub get
```
2. Ejecutar según plataforma

Windows (escritorio)

```bash
flutter run -d windows
```

Android

Activa las opciones de desarrollador y la depuración USB en tu teléfono (o crea un emulador en Android Studio).
Conecta el dispositivo y ejecuta:
```bash
flutter run -d <id_del_dispositivo>
```

Para generar un APK instalable:
```bash
flutter build apk --release
```

iOS

Con Mac: abre el proyecto, configura tu equipo de firma en Xcode y ejecuta:
```bash
flutter run -d <iPhone>.
```

Sin Mac (Windows): compila el IPA con GitHub Actions (runner de macOS) y se instala en el iPhone con iloader mediante sideloading. Con una cuenta gratuita de Apple, la app firmada caduca a los 7 días y hay que reinstalarla.

Web / otras plataformas: no están dentro del alcance actual (la grabación de audio depende de APIs del navegador que varían entre navegadores).

# Cómo funciona
### Autenticación: 
el usuario inicia sesión o se registra. Los usuarios se guardan localmente.
### Selección: 
elige categoría y configura la sesión (cantidad de preguntas, tiempo).
### Entrevista: 
se muestra una pregunta a la vez; el usuario responde por texto o voz mientras corre el temporizador.
### Resumen: 
lista de preguntas respondidas, reproducción de grabaciones, notas y autoevaluación.
### Puntaje: 
combinación de completitud de la sesión, tiempo de respuesta dentro del rango ideal y promedio de la autoevaluación.

## Stack tecnológico
Framework: Flutter  
Lenguaje: Dart  
Arquitectura: MVVM con capas Interfaz → Lógica → Datos  
Datos: almacenamiento local (usuarios en archivo JSON mediante UserRepository; sesiones y respuestas en el dispositivo). Las grabaciones se guardan como archivos y la base de datos solo guarda su ruta.  
Seguridad: hash de contraseñas con bcrypt  
CI/CD: GitHub Actions (build del IPA para iOS)  
Estructura del proyecto (referencia)  
lib/  
├── main.dart  
├── views/          # Pantallas (Interfaz)  
├── viewmodels/     # Estado y lógica de la sesión  
├── models/         # Usuario, Sesión, Respuesta, Pregunta  
└── repositories/   # Acceso a datos (UserRepository, etc.)  

Ajusta los nombres de carpetas a la estructura real del proyecto.

## Cómo desarrollar
Crea una rama por funcionalidad: git checkout -b feature/nombre.  
Mantén la separación de capas: las pantallas no acceden directamente a los datos, pasan por el ViewModel y el repositorio.  
Usa hot reload (r) durante el desarrollo y flutter analyze antes de cada commit.  
Ejecuta las pruebas con:
```bash
flutter test
```
Abre un Pull Request describiendo el cambio.

## Cómo usarla
Abre la app e inicia sesión (o crea una cuenta).  
Elige una categoría y comienza la sesión.  
Responde cada pregunta con calma, como en una entrevista real.  
Revisa tu resumen, escucha tus grabaciones y anota qué mejorar.  
Repite con frecuencia y compara tu progreso en el historial.  

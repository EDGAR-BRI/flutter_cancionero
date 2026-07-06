# flutter_cancionero

A new Flutter project.

## Backend + modo offline (offline-first)

La app consume el backend Express en `/api` y guarda cache local con Hive para poder ver **canciones** y **misas** sin conexión.

1) Levantar el backend (por defecto en `http://localhost:3000`).

2) Ejecutar Flutter indicando la URL del backend:

- Android Emulator:
	- `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000`
- iOS Simulator / desktop / web (si corre en la misma máquina):
	- `flutter run --dart-define=API_BASE_URL=http://localhost:3000`

3) Sincronización offline:

- Abrí la app con internet al menos una vez para que descargue y guarde el cache.
- Luego podés abrir la app sin conexión y seguirá mostrando lo último sincronizado.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

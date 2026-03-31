import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'ui/app_shell.dart';

void main() {
  runApp(const MiCancioneroApp());
}

class MiCancioneroApp extends StatelessWidget {
  const MiCancioneroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi Cancionero',
      theme: AppTheme.dark,
      home: const AppShell(),
    );
  }
}

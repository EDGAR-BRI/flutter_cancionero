import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_dependencies.dart';
import 'config/app_config.dart';
import 'data/local/cache_store.dart';
import 'data/repositories/misas_repository.dart';
import 'data/repositories/songs_repository.dart';
import 'providers/misas_provider.dart';
import 'providers/songs_provider.dart';
import 'theme/app_theme.dart';
import 'ui/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheStore.initHive();

  if (kDebugMode) {
    debugPrint('API_BASE_URL=${AppConfig.apiBaseUrl}');
  }

  runApp(MiCancioneroApp(dependencies: AppDependencies.production()));
}

class MiCancioneroApp extends StatelessWidget {
  const MiCancioneroApp({super.key, this.dependencies});

  final AppDependencies? dependencies;

  @override
  Widget build(BuildContext context) {
    final deps = dependencies ?? AppDependencies.production();

    return MultiProvider(
      providers: [
        Provider<SongsRepository>.value(value: deps.songsRepository),
        Provider<MisasRepository>.value(value: deps.misasRepository),
        ChangeNotifierProvider(
          create: (_) => SongsProvider(repository: deps.songsRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => MisasProvider(repository: deps.misasRepository),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mi Cancionero',
        theme: AppTheme.dark,
        home: const AppShell(),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'screens/account_screen.dart';
import 'screens/home_screen.dart';
import 'screens/misas_screen.dart';
import 'screens/songs_screen.dart';
import 'widgets/app_search_field.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        searchQuery: _searchQuery,
        onViewAllSongs: () => setState(() => _index = 2),
      ),
      const MisasScreen(),
      SongsScreen(searchQuery: _searchQuery),
      const AccountScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Text(
              'Mi Cancionero',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.accentMain,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppSearchField(
                onSubmitted: (value) {
                  setState(() => _searchQuery = value.trim());
                  if (_index != 2) {
                    setState(() => _index = 2);
                  }
                },
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Colors.white.withValues(alpha: 0.10),
          ),
        ),
      ),
      body: SafeArea(top: false, child: screens[_index]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.bgSecondary,
        indicatorColor: AppColors.accentMain.withValues(alpha: 0.15),
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Misas',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined),
            selectedIcon: Icon(Icons.music_note),
            label: 'Canciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Cuenta',
          ),
        ],
      ),
    );
  }
}

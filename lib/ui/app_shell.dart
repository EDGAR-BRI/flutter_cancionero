import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'screens/account_screen.dart';
import 'screens/home_screen.dart';
import 'screens/misas_screen.dart';
import 'screens/song_add_screen.dart';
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

  void _goTo(int index) => setState(() => _index = index);

  void _submitSearch(String value) {
    setState(() => _searchQuery = value.trim());
    if (_index != 2) {
      setState(() => _index = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isWide = width >= 768;
        final isCompact = width < 420;

        final screens = <Widget>[
          HomeScreen(searchQuery: _searchQuery, onViewAllSongs: () => _goTo(2)),
          const MisasScreen(),
          SongsScreen(
            searchQuery: _searchQuery,
            showInlineSearch: isCompact,
            onSearchSubmitted: _submitSearch,
          ),
          const AccountScreen(),
        ];

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: isCompact
                ? Text(
                    'MC',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.accentMain,
                      letterSpacing: -0.5,
                    ),
                  )
                : Row(
                    children: [
                      Text(
                        'Mi Cancionero',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.accentMain,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        fit: FlexFit.tight,
                        child: AppSearchField(onSubmitted: _submitSearch),
                      ),
                    ],
                  ),
            actions: isCompact
                ? null
                : isWide
                ? [
                    _TopNavButton(
                      label: 'Inicio',
                      selected: _index == 0,
                      onPressed: () => _goTo(0),
                    ),
                    _TopNavButton(
                      label: 'Misas',
                      selected: _index == 1,
                      onPressed: () => _goTo(1),
                    ),
                    _TopNavButton(
                      label: 'Canciones',
                      selected: _index == 2,
                      onPressed: () => _goTo(2),
                    ),
                    _TopNavButton(
                      label: 'Cuenta',
                      selected: _index == 3,
                      onPressed: () => _goTo(3),
                    ),
                    const SizedBox(width: 8),
                  ]
                : null,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          body: SafeArea(top: false, child: screens[_index]),
          floatingActionButton: _index == 2
              ? FloatingActionButton(
                  backgroundColor: AppColors.accentMain,
                  foregroundColor: Colors.white,
                  tooltip: 'Agregar canción',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SongAddScreen(),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  backgroundColor: AppColors.bgSecondary,
                  indicatorColor: AppColors.accentMain.withValues(alpha: 0.15),
                  selectedIndex: _index,
                  onDestinationSelected: _goTo,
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
      },
    );
  }
}

class _TopNavButton extends StatelessWidget {
  const _TopNavButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accentMain : AppColors.textSecondary;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

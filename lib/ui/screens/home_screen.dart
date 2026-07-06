import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';
import '../../providers/songs_provider.dart';
import '../widgets/category_chips.dart';
import '../widgets/song_grid.dart';
import '../widgets/stats_grid.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.searchQuery,
    required this.onViewAllSongs,
  });

  final String searchQuery;
  final VoidCallback onViewAllSongs;

  @override
  Widget build(BuildContext context) {
    final songsProvider = context.watch<SongsProvider>();
    final songs = songsProvider.songs
        .where(
          (s) =>
              searchQuery.isEmpty ||
              s.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
              s.artist.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList(growable: false);

    final totalSongs = songsProvider.songs.length;
    final activeSongs = songsProvider.songs
        .where((s) => s.active == null ? true : (s.active ?? false))
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Panel Principal',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.accentMain,
                ),
              ),
              const SizedBox(height: 16),
              StatsGrid(
                totalSongs: totalSongs,
                totalCategories: 0,
                activeSongs: activeSongs,
                loading: songsProvider.loading && totalSongs == 0,
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 420;
                  final title = Text(
                    'Últimas Agregadas',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: Colors.white),
                  );

                  final action = TextButton(
                    onPressed: onViewAllSongs,
                    child: Text(
                      'Ver todas →',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.accentMain,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );

                  if (narrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 4), action],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: 8),
                      action,
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              const CategoryChips(
                categories: [
                  'Explorar Todas',
                  'Entrada',
                  'Comunión',
                  'Salida',
                  'María',
                ],
              ),
              const SizedBox(height: 8),
              if (songs.isEmpty && !songsProvider.loading)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Text(
                    'Sin canciones en cache. Conectate para sincronizar.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                SongGrid(songs: songs.take(12).toList(growable: false)),
            ],
          ),
        ),
      ),
    );
  }
}

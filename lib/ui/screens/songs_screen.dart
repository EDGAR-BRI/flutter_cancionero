import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';
import '../../providers/songs_provider.dart';
import '../widgets/app_search_field.dart';
import '../widgets/category_chips.dart';
import '../widgets/song_grid.dart';

class SongsScreen extends StatelessWidget {
  const SongsScreen({
    super.key,
    required this.searchQuery,
    required this.showInlineSearch,
    required this.onSearchSubmitted,
  });

  final String searchQuery;
  final bool showInlineSearch;
  final ValueChanged<String> onSearchSubmitted;

  @override
  Widget build(BuildContext context) {
    final title = searchQuery.isEmpty
        ? 'Todas las canciones'
        : 'Resultados para: "$searchQuery"';
    final songsProvider = context.watch<SongsProvider>();
    final songs = songsProvider.songs
        .where(
          (s) =>
              searchQuery.isEmpty ||
              s.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
              s.artist.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showInlineSearch) ...[
                AppSearchField(onSubmitted: onSearchSubmitted),
                const SizedBox(height: 16),
              ],
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.accentMain,
                ),
              ),
              const SizedBox(height: 16),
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
              if (songs.isEmpty && songsProvider.loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (songs.isEmpty)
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
                    'Sin canciones disponibles. Si estás sin conexión, asegurate de haber sincronizado antes.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                SongGrid(songs: songs),
            ],
          ),
        ),
      ),
    );
  }
}
